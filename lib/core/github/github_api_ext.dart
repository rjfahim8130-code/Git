import 'github_api.dart';
import 'models.dart';

extension GitHubApiExt on GitHubApi {
  Future<GhRepo> createRepo({required String name, String? description, bool private = true}) async {
    final res = await dioExt.post('/user/repos', data: {
      'name': name, if (description != null) 'description': description,
      'private': private, 'auto_init': true,
    });
    return GhRepo.fromJson(Map<String, dynamic>.from(res.data as Map));
  }

  Future<void> renameRepo(String o, String r, String newName) async {
    await dioExt.patch('/repos/$o/$r', data: {'name': newName});
  }

  Future<void> deleteRepo(String o, String r) async {
    await dioExt.delete('/repos/$o/$r');
  }

  Future<void> createBranch({required String o, required String r,
      required String branch, required String fromSha}) async {
    await dioExt.post('/repos/$o/$r/git/refs', data: {
      'ref': 'refs/heads/$branch', 'sha': fromSha,
    });
  }

  Future<void> deleteBranch(String o, String r, String branch) async {
    await dioExt.delete('/repos/$o/$r/git/refs/heads/$branch');
  }
}
