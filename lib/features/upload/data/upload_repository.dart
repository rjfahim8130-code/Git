import '../../../core/github/github_api.dart';
import '../../../core/github/models.dart';
import '../../../core/storage/db/dao/activity_dao.dart';
import '../../../core/storage/db/dao/tree_dao.dart';
import '../../../core/storage/db/dao/uploads_dao.dart';
import 'concurrency.dart';
import 'upload_classifier.dart';
import 'upload_models.dart';

class UploadRepository {
  UploadRepository({required this.api, required this.treeDao, required this.uploadsDao, required this.activityDao});
  final GitHubApi api; final TreeDao treeDao; final UploadsDao uploadsDao; final ActivityDao activityDao;

  Future<UploadResult> push({
    required String owner, required String repo, required String branch,
    required List<PushFile> files, required String message,
    void Function(double progress, String status)? onProgress,
  }) async {
    final sw = Stopwatch()..start();
    onProgress?.call(0.05, 'Fetching branch…');
    final commitSha = await api.getBranchCommitSha(owner, repo, branch);
    final treeSha = await api.getCommitTreeSha(owner, repo, commitSha);
    onProgress?.call(0.15, 'Loading tree…');
    final tree = await api.getRecursiveTree(owner, repo, treeSha);
    await treeDao.replaceTree(repoFullName: '$owner/$repo', branch: branch, treeSha: treeSha, items: tree);

    final remote = UploadClassifier.remoteBlobMap(tree);
    final classified = UploadClassifier.classify(local: files, remote: remote);
    final toUpload = classified.where((c) => c.status == FileChangeStatus.isNew || c.status == FileChangeStatus.modified).toList();
    if (toUpload.isEmpty) throw Exception('Nothing to push — all files unchanged');

    // Dedupe by local SHA
    final unique = <String, PushFile>{};
    for (final f in files) {
      final sha = UploadClassifier.gitBlobSha(f.bytes);
      unique.putIfAbsent(sha, () => f);
    }
    final shaToBlob = <String, String>{};
    final uniqueList = unique.entries.toList();
    onProgress?.call(0.25, 'Uploading ${uniqueList.length} blobs…');
    final blobTasks = uniqueList.map((e) {
      return () async {
        final blobSha = await api.createBlob(owner, repo, e.value.bytes);
        shaToBlob[e.key] = blobSha;
      };
    }).toList();
    await runWithConcurrency(blobTasks, concurrency: 4);

    onProgress?.call(0.7, 'Creating tree…');
    final treeEntries = <Map<String, dynamic>>[];
    for (final c in toUpload) {
      final localFile = files.firstWhere((f) => f.path == c.path);
      final contentSha = UploadClassifier.gitBlobSha(localFile.bytes);
      final blobSha = shaToBlob[contentSha]!;
      treeEntries.add({'path': c.path, 'mode': '100644', 'type': 'blob', 'sha': blobSha});
    }
    final newTreeSha = await api.createTree(o: owner, r: repo, baseTreeSha: treeSha, tree: treeEntries);
    onProgress?.call(0.85, 'Creating commit…');
    final newCommit = await api.createCommit(o: owner, r: repo, message: message, treeSha: newTreeSha, parentSha: commitSha);
    onProgress?.call(0.95, 'Updating ref…');
    await api.updateRef(o: owner, r: repo, branch: branch, commitSha: newCommit);

    await uploadsDao.add(repoFullName: '$owner/$repo', branch: branch, commitSha: newCommit,
      message: message, fileCount: toUpload.length, totalBytes: files.fold(0, (s, f) => s + f.bytes.length),
      status: 'success', durationMs: sw.elapsedMilliseconds);
    await activityDao.add(repoFullName: '$owner/$repo', type: 'push', title: 'Pushed ${toUpload.length} files', detail: newCommit);
    await treeDao.clearRepo('$owner/$repo');
    onProgress?.call(1.0, 'Done');
    return UploadResult(commitSha: newCommit, fileCount: toUpload.length);
  }
}
