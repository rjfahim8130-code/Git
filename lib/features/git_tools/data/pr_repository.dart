import '../../../core/github/github_api.dart';
import '../../../core/github/github_api_ext2.dart';
import '../../../core/github/models_ext.dart';

class PrRepository {
  PrRepository({required this.api});
  final GitHubApi api;
  Future<List<GhPullRequest>> list(String o, String r, {String state = 'open'}) => api.listPullRequests(o, r, state: state);
  Future<GhPullRequest> get(String o, String r, int n) => api.getPullRequest(o, r, n);
  Future<GhPullRequest> create({required String o, required String r, required String title, required String head, required String base, String? body}) =>
    api.createPullRequest(o: o, r: r, title: title, head: head, base: base, body: body);
  Future<void> merge(String o, String r, int n) => api.mergePullRequest(o, r, n);
}
