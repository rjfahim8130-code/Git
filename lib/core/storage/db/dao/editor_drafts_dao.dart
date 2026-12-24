import 'package:sqflite/sqflite.dart';
import '../app_database.dart';

class EditorDraftsDao {
  EditorDraftsDao(this._db);
  final AppDatabase _db;

  Future<void> upsert({required String repoFullName, required String branch,
      required String path, required String content, String? baseSha}) async {
    await _db.db.insert('editor_drafts', {
      'repo_full_name': repoFullName, 'branch': branch, 'path': path,
      'content': content, 'base_sha': baseSha,
      'saved_at': DateTime.now().millisecondsSinceEpoch,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<Map<String, Object?>?> get({required String repoFullName,
      required String branch, required String path}) async {
    final r = await _db.db.query('editor_drafts',
        where: 'repo_full_name = ? AND branch = ? AND path = ?',
        whereArgs: [repoFullName, branch, path], limit: 1);
    if (r.isEmpty) return null;
    return r.first;
  }

  Future<void> delete({required String repoFullName, required String branch,
      required String path}) async {
    await _db.db.delete('editor_drafts',
        where: 'repo_full_name = ? AND branch = ? AND path = ?',
        whereArgs: [repoFullName, branch, path]);
  }

  Future<List<Map<String, Object?>>> listAll({int limit = 200}) async {
    return _db.db.query('editor_drafts', orderBy: 'saved_at DESC', limit: limit);
  }
}
