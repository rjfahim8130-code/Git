import '../app_database.dart';

class DownloadsDao {
  DownloadsDao(this._db);
  final AppDatabase _db;

  Future<int> add({required String repoFullName, int? runId, int? artifactId,
      String? artifactName, String? filePath, int? sizeBytes,
      String status = 'success', String? error}) async {
    final id = await _db.db.insert('downloads', {
      'repo_full_name': repoFullName, 'run_id': runId, 'artifact_id': artifactId,
      'artifact_name': artifactName, 'file_path': filePath, 'size_bytes': sizeBytes,
      'status': status, 'error': error,
      'created_at': DateTime.now().millisecondsSinceEpoch,
    });
    await _db.db.rawDelete('''
      DELETE FROM downloads WHERE id NOT IN (
        SELECT id FROM downloads ORDER BY created_at DESC LIMIT 100)''');
    return id;
  }

  Future<List<Map<String, Object?>>> list({int limit = 50}) async {
    return _db.db.query('downloads', orderBy: 'created_at DESC', limit: limit);
  }

  Future<void> clear() async { await _db.db.delete('downloads'); }
}
