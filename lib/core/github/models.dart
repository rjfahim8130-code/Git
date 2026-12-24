import 'dart:typed_data';

class GhRepo {
  final int id;
  final String fullName;
  final String name;
  final String owner;
  final bool private;
  final String defaultBranch;
  final String? description;
  final DateTime? pushedAt;
  final DateTime? updatedAt;

  const GhRepo({
    required this.id,
    required this.fullName,
    required this.name,
    required this.owner,
    required this.private,
    required this.defaultBranch,
    this.description,
    this.pushedAt,
    this.updatedAt,
  });

  factory GhRepo.fromJson(Map<String, dynamic> j) {
    final owner = j['owner'] as Map<String, dynamic>?;
    return GhRepo(
      id: (j['id'] as num?)?.toInt() ?? 0,
      fullName: j['full_name'] as String? ?? '',
      name: j['name'] as String? ?? '',
      owner: owner?['login'] as String? ?? '',
      private: j['private'] as bool? ?? false,
      defaultBranch: j['default_branch'] as String? ?? 'main',
      description: j['description'] as String?,
      pushedAt: _parseDate(j['pushed_at']),
      updatedAt: _parseDate(j['updated_at']),
    );
  }

  static DateTime? _parseDate(Object? v) {
    if (v == null) return null;
    return DateTime.tryParse(v.toString());
  }
}

class GhBranch {
  final String name;
  final String? sha;
  final bool protected;

  const GhBranch({required this.name, this.sha, this.protected = false});

  factory GhBranch.fromJson(Map<String, dynamic> j) {
    final commit = j['commit'] as Map<String, dynamic>?;
    return GhBranch(
      name: j['name'] as String? ?? '',
      sha: commit?['sha'] as String?,
      protected: j['protected'] as bool? ?? false,
    );
  }
}

class GhTreeItem {
  final String path;
  final String type;
  final String? sha;
  final int? size;
  final String? mode;

  const GhTreeItem({
    required this.path,
    required this.type,
    this.sha,
    this.size,
    this.mode,
  });

  factory GhTreeItem.fromJson(Map<String, dynamic> j) => GhTreeItem(
        path: j['path'] as String? ?? '',
        type: j['type'] as String? ?? '',
        sha: j['sha'] as String?,
        size: (j['size'] as num?)?.toInt(),
        mode: j['mode'] as String?,
      );
}

class GhCommitSummary {
  final String sha;
  final String message;
  final String? authorName;
  final String? authorLogin;
  final String? authorAvatar;
  final DateTime? date;

  const GhCommitSummary({
    required this.sha,
    required this.message,
    this.authorName,
    this.authorLogin,
    this.authorAvatar,
    this.date,
  });

  factory GhCommitSummary.fromJson(Map<String, dynamic> j) {
    final commit = j['commit'] as Map<String, dynamic>?;
    final author = commit?['author'] as Map<String, dynamic>?;
    final ghAuthor = j['author'] as Map<String, dynamic>?;
    final msg = commit?['message'] as String? ?? '';
    return GhCommitSummary(
      sha: j['sha'] as String? ?? '',
      message: msg.split('\n').first,
      authorName: author?['name'] as String?,
      authorLogin: ghAuthor?['login'] as String?,
      authorAvatar: ghAuthor?['avatar_url'] as String?,
      date: _parseDate(author?['date']),
    );
  }

  static DateTime? _parseDate(Object? v) {
    if (v == null) return null;
    return DateTime.tryParse(v.toString());
  }
}

class PushFile {
  final String path;
  final Uint8List bytes;
  const PushFile({required this.path, required this.bytes});
}

class GhFileContent {
  final String content;
  final String sha;
  final bool isBinary;
  const GhFileContent({
    required this.content,
    required this.sha,
    this.isBinary = false,
  });
}
