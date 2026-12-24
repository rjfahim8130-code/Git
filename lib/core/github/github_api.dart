import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import '../network/dio_client.dart';
import '../network/rate_limiter.dart';
import 'endpoints.dart';
import 'errors.dart';
import 'models.dart';

class GitHubApi {
  GitHubApi(String token) : _g = GitHubDio(token: token);
  GitHubApi.withDio(this._g);

  final GitHubDio _g;
  Dio get dioExt => _g.dio;
  RateLimiter get rateLimiter => _g.rateLimiter;

  Future<Map<String, dynamic>> getUser() async {
    final r = await _g.dio.get<Map<String, dynamic>>(Ep.user);
    return Map<String, dynamic>.from(r.data ?? const {});
  }

  Future<List<GhRepo>> listRepos({int perPage = 100}) async {
    final out = <GhRepo>[];
    var page = 1;
    while (true) {
      final r = await _g.dio.get<List<dynamic>>(
        Ep.repos(),
        queryParameters: {
          'per_page': perPage,
          'page': page,
          'sort': 'updated',
          'affiliation': 'owner,collaborator,organization_member',
        },
      );
      final list = r.data ?? const [];
      if (list.isEmpty) break;
      out.addAll(list.map((e) => GhRepo.fromJson(Map<String, dynamic>.from(e as Map))));
      if (list.length < perPage) break;
      page++;
    }
    return out;
  }

  Future<List<GhBranch>> listBranches(String o, String r, {int perPage = 100}) async {
    final out = <GhBranch>[];
    var page = 1;
    while (true) {
      final res = await _g.dio.get<List<dynamic>>(
        Ep.branches(o, r),
        queryParameters: {'per_page': perPage, 'page': page},
      );
      final list = res.data ?? const [];
      if (list.isEmpty) break;
      out.addAll(list.map((e) => GhBranch.fromJson(Map<String, dynamic>.from(e as Map))));
      if (list.length < perPage) break;
      page++;
    }
    return out;
  }

  Future<String> getBranchCommitSha(String o, String r, String branch) async {
    final res = await _g.dio.get<Map<String, dynamic>>(Ep.branchRef(o, r, branch));
    final obj = res.data?['object'] as Map?;
    final sha = obj?['sha'] as String?;
    if (sha == null || sha.isEmpty) throw Exception('Branch SHA not found for $branch');
    return sha;
  }

  Future<String> getCommitTreeSha(String o, String r, String commitSha) async {
    final res = await _g.dio.get<Map<String, dynamic>>(Ep.commit(o, r, commitSha));
    final tree = res.data?['tree'] as Map?;
    final sha = tree?['sha'] as String?;
    if (sha == null || sha.isEmpty) throw Exception('Commit tree SHA not found');
    return sha;
  }

  Future<List<GhTreeItem>> getRecursiveTree(String o, String r, String treeSha) async {
    final res = await _g.dio.get<Map<String, dynamic>>(
      Ep.tree(o, r, treeSha),
      queryParameters: {'recursive': '1'},
    );
    final tree = res.data?['tree'] as List? ?? const [];
    return tree.map((e) => GhTreeItem.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<String> createBlob(String o, String r, Uint8List bytes) async {
    final res = await _g.dio.post<Map<String, dynamic>>(
      Ep.blob(o, r),
      data: {'content': base64Encode(bytes), 'encoding': 'base64'},
    );
    final sha = res.data?['sha'] as String?;
    if (sha == null || sha.isEmpty) throw Exception('Blob creation failed');
    return sha;
  }

  Future<String> createTree({
    required String o, required String r,
    required String baseTreeSha, required List<Map<String, dynamic>> tree,
  }) async {
    final res = await _g.dio.post<Map<String, dynamic>>(
      Ep.treeCreate(o, r),
      data: {'base_tree': baseTreeSha, 'tree': tree},
    );
    final sha = res.data?['sha'] as String?;
    if (sha == null || sha.isEmpty) throw Exception('Tree creation failed');
    return sha;
  }

  Future<String> createCommit({
    required String o, required String r, required String message,
    required String treeSha, required String parentSha,
  }) async {
    final res = await _g.dio.post<Map<String, dynamic>>(
      Ep.commitCreate(o, r),
      data: {'message': message, 'tree': treeSha, 'parents': [parentSha]},
    );
    final sha = res.data?['sha'] as String?;
    if (sha == null || sha.isEmpty) throw Exception('Commit creation failed');
    return sha;
  }

  Future<void> updateRef({
    required String o, required String r, required String branch,
    required String commitSha, bool force = false,
  }) async {
    await _g.dio.patch<void>(
      Ep.branchRef(o, r, branch),
      data: {'sha': commitSha, 'force': force},
    );
  }

  Future<GhFileContent?> getFileContent({
    required String o, required String r, required String path, String? ref,
  }) async {
    try {
      final res = await _g.dio.get<Map<String, dynamic>>(
        Ep.contents(o, r, path),
        queryParameters: {if (ref != null) 'ref': ref},
      );
      final data = res.data;
      if (data == null || data['type'] != 'file') return null;
      final encoding = data['encoding']?.toString();
      final raw = data['content']?.toString() ?? '';
      final sha = data['sha']?.toString() ?? '';
      if (encoding == 'base64') {
        final cleaned = raw.replaceAll('\n', '');
        final bytes = base64Decode(cleaned);
        final isBinary = bytes.contains(0);
        return GhFileContent(
          content: isBinary ? '' : utf8.decode(bytes, allowMalformed: true),
          sha: sha, isBinary: isBinary,
        );
      }
      return GhFileContent(content: raw, sha: sha);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      rethrow;
    }
  }

  Future<void> putFileContent({
    required String o, required String r, required String path,
    required String content, required String message,
    String? branch, String? sha,
  }) async {
    final body = <String, dynamic>{
      'message': message,
      'content': base64Encode(utf8.encode(content)),
      if (branch != null) 'branch': branch,
      if (sha != null && sha.isNotEmpty) 'sha': sha,
    };
    await _g.dio.put(Ep.contents(o, r, path), data: body);
  }

  Future<List<GhCommitSummary>> listCommits(
    String o,
    String r, {
    int perPage = 30,
    int page = 1,
    String? sha,
  }) async {
    final res = await _g.dio.get<List<dynamic>>(
      Ep.commits(o, r),
      queryParameters: {
        'per_page': perPage,
        'page': page,
        if (sha != null) 'sha': sha,
      },
    );
    final list = res.data ?? const [];
    return list
        .map((e) => GhCommitSummary.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<Map<String, dynamic>> getRateLimit() async {
    final res = await _g.dio.get<Map<String, dynamic>>(Ep.rateLimit);
    return Map<String, dynamic>.from(res.data ?? const {});
  }

  static String friendlyError(Object e) => GitHubErrors.friendly(e);
}
