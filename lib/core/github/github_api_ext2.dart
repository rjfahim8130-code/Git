import 'github_api.dart';
import 'models_ext.dart';

extension GitHubApiExt2 on GitHubApi {
  Future<List<GhPullRequest>> listPullRequests(String o, String r, {String state = 'open', int page = 1}) async {
    final res = await dioExt.get('/repos/$o/$r/pulls', queryParameters: {'state': state, 'page': page, 'per_page': 30});
    return (res.data as List).map((e) => GhPullRequest.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<GhPullRequest> getPullRequest(String o, String r, int number) async {
    final res = await dioExt.get('/repos/$o/$r/pulls/$number');
    return GhPullRequest.fromJson(Map<String, dynamic>.from(res.data as Map));
  }

  Future<GhPullRequest> createPullRequest({required String o, required String r,
      required String title, required String head, required String base, String? body}) async {
    final res = await dioExt.post('/repos/$o/$r/pulls', data: {
      'title': title, 'head': head, 'base': base, if (body != null) 'body': body,
    });
    return GhPullRequest.fromJson(Map<String, dynamic>.from(res.data as Map));
  }

  Future<void> mergePullRequest(String o, String r, int number, {String? commitTitle}) async {
    await dioExt.put('/repos/$o/$r/pulls/$number/merge', data: {
      if (commitTitle != null) 'commit_title': commitTitle,
    });
  }

  Future<List<GhIssue>> listIssues(String o, String r, {String state = 'open', int page = 1}) async {
    final res = await dioExt.get('/repos/$o/$r/issues', queryParameters: {'state': state, 'page': page, 'per_page': 30});
    return (res.data as List)
        .map((e) => GhIssue.fromJson(Map<String, dynamic>.from(e as Map)))
        .where((i) => !i.isPullRequest).toList();
  }

  Future<GhIssue> createIssue({required String o, required String r,
      required String title, String? body, List<String>? labels}) async {
    final res = await dioExt.post('/repos/$o/$r/issues', data: {
      'title': title, if (body != null) 'body': body, if (labels != null) 'labels': labels,
    });
    return GhIssue.fromJson(Map<String, dynamic>.from(res.data as Map));
  }

  Future<void> updateIssue(String o, String r, int number, {String? state, String? title, String? body}) async {
    await dioExt.patch('/repos/$o/$r/issues/$number', data: {
      if (state != null) 'state': state, if (title != null) 'title': title, if (body != null) 'body': body,
    });
  }

  Future<List<GhTag>> listTags(String o, String r) async {
    final res = await dioExt.get('/repos/$o/$r/tags', queryParameters: {'per_page': 100});
    return (res.data as List).map((e) => GhTag.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<void> createTag({required String o, required String r, required String tag, required String sha}) async {
    await dioExt.post('/repos/$o/$r/git/refs', data: {'ref': 'refs/tags/$tag', 'sha': sha});
  }

  Future<List<GhRelease>> listReleases(String o, String r) async {
    final res = await dioExt.get('/repos/$o/$r/releases', queryParameters: {'per_page': 30});
    return (res.data as List).map((e) => GhRelease.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<GhRelease> createRelease({required String o, required String r,
      required String tagName, String? name, String? body, bool draft = false, bool prerelease = false}) async {
    final res = await dioExt.post('/repos/$o/$r/releases', data: {
      'tag_name': tagName, if (name != null) 'name': name, if (body != null) 'body': body,
      'draft': draft, 'prerelease': prerelease,
    });
    return GhRelease.fromJson(Map<String, dynamic>.from(res.data as Map));
  }

  Future<GhCompareResult> compare(String o, String r, String base, String head) async {
    final res = await dioExt.get('/repos/$o/$r/compare/$base...$head');
    return GhCompareResult.fromJson(Map<String, dynamic>.from(res.data as Map));
  }
}
