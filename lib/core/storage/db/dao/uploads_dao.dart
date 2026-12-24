import '../app_database.dart';

class UploadsDao {
  UploadsDao(this._db);
  final AppDatabase _db;

  Future<int> add({required String repoFullName, required String branch,
      String? commitSha, required String message, required int fileCount,
      required int totalBytes, String? sourceType, String? sourceName,
      required String status, String? error, int? durationMs}) async {
    final id = await _db.db.insert('uploads', {
      'repo_full_name': repoFullName, 'branch': branch, 'commit_sha': commitSha,
      'message': message, 'file_count': fileCount, 'total_bytes': totalBytes,
      'source_type': sourceType, 'source_name': sourceName, 'status': status,
      'error': error, 'created_at': DateTime.now().millisecondsSinceEpoch,
      'duration_ms': durationMs,
    });
    await _db.db.rawDelete('''
      DELETE FROM uploads WHERE id NOT IN (
        SELECT id FROM uploads ORDER BY created_at DESC LIMIT 200)''');
    return id;
  }

  Future<List<Map<String, Object?>>> list({int limit = 50}) async {
    return _db.db.query('uploads', orderBy: 'created_at DESC', limit: limit);
  }

  Future<void> clear() async { await _db.db.delete('uploads'); }
}
