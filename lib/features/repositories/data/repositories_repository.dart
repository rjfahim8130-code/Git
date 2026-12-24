import '../../../core/github/github_api.dart';
import '../../../core/github/github_api_ext.dart';
import '../../../core/github/models.dart';

class RepositoriesRepository {
  RepositoriesRepository({required this.api});
  final GitHubApi api;
  Future<List<GhRepo>> list() => api.listRepos();
  Future<GhRepo> create({required String name, String? description, bool private = true}) =>
    api.createRepo(name: name, description: description, private: private);
  Future<void> delete(String o, String r) => api.deleteRepo(o, r);
  Future<List<GhBranch>> branches(String o, String r) => api.listBranches(o, r);
}
