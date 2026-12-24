import 'package:sqflite/sqflite.dart';
import '../app_database.dart';

class KvDao {
  KvDao(this._db);
  final AppDatabase _db;

  Future<String?> get(String key) async {
    final r = await _db.db.query('kv_cache', where: 'key = ?', whereArgs: [key], limit: 1);
    if (r.isEmpty) return null;
    final exp = r.first['expires_at'] as int?;
    if (exp != null && exp < DateTime.now().millisecondsSinceEpoch) {
      await delete(key); return null;
    }
    return r.first['value'] as String?;
  }

  Future<void> set(String key, String value, {Duration? ttl}) async {
    final exp = ttl == null ? null : DateTime.now().add(ttl).millisecondsSinceEpoch;
    await _db.db.insert('kv_cache', {'key': key, 'value': value, 'expires_at': exp},
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> delete(String key) async {
    await _db.db.delete('kv_cache', where: 'key = ?', whereArgs: [key]);
  }
}
