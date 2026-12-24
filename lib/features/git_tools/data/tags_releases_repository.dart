import '../../../core/github/github_api.dart';
import '../../../core/github/github_api_ext2.dart';
import '../../../core/github/models_ext.dart';

class TagsReleasesRepository {
  TagsReleasesRepository({required this.api});
  final GitHubApi api;
  Future<List<GhTag>> listTags(String o, String r) => api.listTags(o, r);
  Future<List<GhRelease>> listReleases(String o, String r) => api.listReleases(o, r);
  Future<void> createTag({required String o, required String r, required String tag, required String sha}) =>
    api.createTag(o: o, r: r, tag: tag, sha: sha);
  Future<GhRelease> createRelease({required String o, required String r, required String tagName, String? name, String? body, bool draft = false, bool prerelease = false}) =>
    api.createRelease(o: o, r: r, tagName: tagName, name: name, body: body, draft: draft, prerelease: prerelease);
}
