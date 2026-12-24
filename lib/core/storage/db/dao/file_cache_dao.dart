import 'package:sqflite/sqflite.dart';
import '../app_database.dart';

class FileCacheDao {
  FileCacheDao(this._db);
  final AppDatabase _db;

  Future<void> upsert({required String repoFullName, required String branch,
      required String path, required String sha, String? content, int? size,
      bool isBinary = false}) async {
    await _db.db.insert('file_cache', {
      'repo_full_name': repoFullName, 'branch': branch, 'path': path, 'sha': sha,
      'content': content, 'size': size, 'is_binary': isBinary ? 1 : 0,
      'cached_at': DateTime.now().millisecondsSinceEpoch,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<Map<String, Object?>?> get({required String repoFullName,
      required String branch, required String path}) async {
    final r = await _db.db.query('file_cache',
        where: 'repo_full_name = ? AND branch = ? AND path = ?',
        whereArgs: [repoFullName, branch, path], limit: 1);
    if (r.isEmpty) return null;
    return r.first;
  }

  Future<void> delete({required String repoFullName, required String branch,
      required String path}) async {
    await _db.db.delete('file_cache',
        where: 'repo_full_name = ? AND branch = ? AND path = ?',
        whereArgs: [repoFullName, branch, path]);
  }

  Future<void> clearRepo(String repoFullName) async {
    await _db.db.delete('file_cache', where: 'repo_full_name = ?', whereArgs: [repoFullName]);
  }
}
