import '../../../core/github/github_api.dart';
import '../../../core/github/models.dart';
import '../../../core/storage/db/dao/file_cache_dao.dart';
import '../../../core/storage/db/dao/tree_dao.dart';

class ExplorerRepository {
  ExplorerRepository({required this.api, required this.treeDao, required this.fileCacheDao});
  final GitHubApi api; final TreeDao treeDao; final FileCacheDao fileCacheDao;

  Future<List<GhTreeItem>> loadTree({required String owner, required String repo, required String branch, bool force = false}) async {
    final full = '$owner/$repo';
    if (!force) {
      final cached = await treeDao.list(repoFullName: full, branch: branch, type: '');
      if (cached.isNotEmpty) return cached;
    }
    final sha = await api.getBranchCommitSha(owner, repo, branch);
    final treeSha = await api.getCommitTreeSha(owner, repo, sha);
    final tree = await api.getRecursiveTree(owner, repo, treeSha);
    await treeDao.replaceTree(repoFullName: full, branch: branch, treeSha: treeSha, items: tree);
    return tree;
  }
}
