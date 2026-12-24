class GhPullRequest {
  final int number; final String title; final String state; final String? body;
  final String userLogin; final String? userAvatar; final DateTime? createdAt;
  final DateTime? updatedAt; final String? headRef; final String? baseRef;
  final bool draft; final bool merged; final int? comments; final int? commits;
  final String htmlUrl;
  const GhPullRequest({required this.number, required this.title, required this.state,
    this.body, required this.userLogin, this.userAvatar, this.createdAt, this.updatedAt,
    this.headRef, this.baseRef, this.draft = false, this.merged = false,
    this.comments, this.commits, required this.htmlUrl});
  factory GhPullRequest.fromJson(Map<String, dynamic> j) {
    final user = j['user'] as Map?; final head = j['head'] as Map?; final base = j['base'] as Map?;
    return GhPullRequest(
      number: (j['number'] as num?)?.toInt() ?? 0, title: j['title'] as String? ?? '',
      state: j['state'] as String? ?? 'open', body: j['body'] as String?,
      userLogin: user?['login'] as String? ?? '', userAvatar: user?['avatar_url'] as String?,
      createdAt: DateTime.tryParse(j['created_at']?.toString() ?? ''),
      updatedAt: DateTime.tryParse(j['updated_at']?.toString() ?? ''),
      headRef: head?['ref'] as String?, baseRef: base?['ref'] as String?,
      draft: j['draft'] as bool? ?? false, merged: j['merged'] as bool? ?? false,
      comments: (j['comments'] as num?)?.toInt(), commits: (j['commits'] as num?)?.toInt(),
      htmlUrl: j['html_url'] as String? ?? '',
    );
  }
}

class GhIssue {
  final int number; final String title; final String state; final String? body;
  final String userLogin; final String? userAvatar; final DateTime? createdAt;
  final DateTime? updatedAt; final List<String> labels; final int? comments;
  final String htmlUrl; final bool isPullRequest;
  const GhIssue({required this.number, required this.title, required this.state,
    this.body, required this.userLogin, this.userAvatar, this.createdAt, this.updatedAt,
    this.labels = const [], this.comments, required this.htmlUrl, this.isPullRequest = false});
  factory GhIssue.fromJson(Map<String, dynamic> j) {
    final user = j['user'] as Map?;
    final labels = (j['labels'] as List? ?? []).map((e) {
      if (e is Map) return e['name']?.toString() ?? ''; return e.toString();
    }).where((s) => s.isNotEmpty).toList();
    return GhIssue(
      number: (j['number'] as num?)?.toInt() ?? 0, title: j['title'] as String? ?? '',
      state: j['state'] as String? ?? 'open', body: j['body'] as String?,
      userLogin: user?['login'] as String? ?? '', userAvatar: user?['avatar_url'] as String?,
      createdAt: DateTime.tryParse(j['created_at']?.toString() ?? ''),
      updatedAt: DateTime.tryParse(j['updated_at']?.toString() ?? ''),
      labels: labels, comments: (j['comments'] as num?)?.toInt(),
      htmlUrl: j['html_url'] as String? ?? '', isPullRequest: j['pull_request'] != null,
    );
  }
}

class GhTag {
  final String name; final String? commitSha; final String? zipballUrl; final String? tarballUrl;
  const GhTag({required this.name, this.commitSha, this.zipballUrl, this.tarballUrl});
  factory GhTag.fromJson(Map<String, dynamic> j) {
    final commit = j['commit'] as Map?;
    return GhTag(name: j['name'] as String? ?? '', commitSha: commit?['sha'] as String?,
      zipballUrl: j['zipball_url'] as String?, tarballUrl: j['tarball_url'] as String?);
  }
}

class GhRelease {
  final int id; final String tagName; final String name; final String? body;
  final bool draft; final bool prerelease; final DateTime? publishedAt;
  final String? authorLogin; final String htmlUrl;
  const GhRelease({required this.id, required this.tagName, required this.name,
    this.body, this.draft = false, this.prerelease = false, this.publishedAt,
    this.authorLogin, required this.htmlUrl});
  factory GhRelease.fromJson(Map<String, dynamic> j) {
    final author = j['author'] as Map?;
    return GhRelease(
      id: (j['id'] as num?)?.toInt() ?? 0, tagName: j['tag_name'] as String? ?? '',
      name: j['name'] as String? ?? '', body: j['body'] as String?,
      draft: j['draft'] as bool? ?? false, prerelease: j['prerelease'] as bool? ?? false,
      publishedAt: DateTime.tryParse(j['published_at']?.toString() ?? ''),
      authorLogin: author?['login'] as String?, htmlUrl: j['html_url'] as String? ?? '',
    );
  }
}

class GhCompareFile {
  final String filename; final String status; final int additions; final int deletions;
  final int changes; final String? patch;
  const GhCompareFile({required this.filename, required this.status,
    this.additions = 0, this.deletions = 0, this.changes = 0, this.patch});
  factory GhCompareFile.fromJson(Map<String, dynamic> j) => GhCompareFile(
    filename: j['filename'] as String? ?? '', status: j['status'] as String? ?? '',
    additions: (j['additions'] as num?)?.toInt() ?? 0,
    deletions: (j['deletions'] as num?)?.toInt() ?? 0,
    changes: (j['changes'] as num?)?.toInt() ?? 0, patch: j['patch'] as String?,
  );
}

class GhCompareResult {
  final String status; final int aheadBy; final int behindBy; final int totalCommits;
  final List<GhCompareFile> files;
  const GhCompareResult({required this.status, this.aheadBy = 0, this.behindBy = 0,
    this.totalCommits = 0, this.files = const []});
  factory GhCompareResult.fromJson(Map<String, dynamic> j) {
    final files = (j['files'] as List? ?? []).map((e) => GhCompareFile.fromJson(Map<String, dynamic>.from(e as Map))).toList();
    return GhCompareResult(
      status: j['status'] as String? ?? '', aheadBy: (j['ahead_by'] as num?)?.toInt() ?? 0,
      behindBy: (j['behind_by'] as num?)?.toInt() ?? 0, totalCommits: (j['total_commits'] as num?)?.toInt() ?? 0,
      files: files,
    );
  }
}
