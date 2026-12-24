import '../../../core/github/github_api.dart';
import '../../../core/github/models.dart';

class CommitsRepository {
  CommitsRepository({required this.api});
  final GitHubApi api;
  Future<List<GhCommitSummary>> loadCommits(String o, String r, {String? sha}) =>
    api.listCommits(o, r, sha: sha);
}
