import '../../../core/github/github_api.dart';
import '../../../core/github/github_api_ext2.dart';
import '../../../core/github/models_ext.dart';

class IssuesRepository {
  IssuesRepository({required this.api});
  final GitHubApi api;
  Future<List<GhIssue>> list(String o, String r, {String state = 'open'}) => api.listIssues(o, r, state: state);
  Future<GhIssue> create({required String o, required String r, required String title, String? body}) =>
    api.createIssue(o: o, r: r, title: title, body: body);
  Future<void> update(String o, String r, int n, {String? state}) => api.updateIssue(o, r, n, state: state);
}
