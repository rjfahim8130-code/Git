import '../app_database.dart';

class ActivityDao {
  ActivityDao(this._db);
  final AppDatabase _db;

  Future<void> add({String? accountId, String? repoFullName,
      required String type, String? title, String? detail}) async {
    await _db.db.insert('activity', {
      'account_id': accountId, 'repo_full_name': repoFullName,
      'type': type, 'title': title, 'detail': detail,
      'created_at': DateTime.now().millisecondsSinceEpoch,
    });
    await _db.db.rawDelete('''
      DELETE FROM activity WHERE id NOT IN (
        SELECT id FROM activity ORDER BY created_at DESC LIMIT 200)''');
  }

  Future<List<Map<String, Object?>>> list({int limit = 50}) async {
    return _db.db.query('activity', orderBy: 'created_at DESC', limit: limit);
  }

  Future<void> clear() async { await _db.db.delete('activity'); }
}
