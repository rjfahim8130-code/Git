import '../../../core/github/github_api.dart';
import '../../../core/github/github_api_ext3.dart';
import '../../../core/github/models_actions.dart';
import '../../../core/storage/db/dao/downloads_dao.dart';
import '../../../core/storage/file_store.dart';

class ActionsRepository {
  ActionsRepository({required this.api, required this.downloadsDao});
  final GitHubApi api; final DownloadsDao downloadsDao;

  Future<List<GhWorkflowRun>> listRuns(String o, String r) => api.listWorkflowRuns(o, r);
  Future<GhWorkflowRun> getRun(String o, String r, int id) => api.getWorkflowRun(o, r, id);
  Future<List<GhWorkflowJob>> listJobs(String o, String r, int id) => api.listRunJobs(o, r, id);
  Future<List<GhArtifact>> listArtifacts(String o, String r, int id) => api.listRunArtifacts(o, r, id);

  Future<String> downloadArtifact({required String o, required String r, required int artifactId,
      required String name, required String repoFullName, int? runId}) async {
    final bytes = await api.downloadArtifactZip(o, r, artifactId);
    final file = await FileStore.saveArtifact(repoFullName: repoFullName, artifactName: name, bytes: bytes);
    await downloadsDao.add(repoFullName: repoFullName, runId: runId, artifactId: artifactId,
      artifactName: name, filePath: file.path, sizeBytes: bytes.length);
    return file.path;
  }
}
