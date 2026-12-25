import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import 'app_database.dart';

/// Namespaced JSON cache stored on-device. Tokens must never be written here.
class LocalCache {
  LocalCache._();
  static final LocalCache instance = LocalCache._();

  Future<void> putJson(String key, Object? value, {Duration? ttl}) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await AppDatabase.instance.db.insert('kv_cache', {
      'key': key,
      'value': jsonEncode(value),
      'expires_at': ttl == null ? null : now + ttl.inMilliseconds,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<T?> getJson<T>(String key, T Function(Object?) decode) async {
    final rows = await AppDatabase.instance.db.query('kv_cache',
      where: 'key = ?', whereArgs: [key], limit: 1);
    if (rows.isEmpty) return null;
    final row = rows.first;
    final expiry = row['expires_at'] as int?;
    if (expiry != null && expiry < DateTime.now().millisecondsSinceEpoch) {
      await AppDatabase.instance.db.delete('kv_cache', where: 'key = ?', whereArgs: [key]);
      return null;
    }
    try { return decode(jsonDecode(row['value'] as String)); } catch (_) { return null; }
  }

  Future<void> remove(String key) async =>
      AppDatabase.instance.db.delete('kv_cache', where: 'key = ?', whereArgs: [key]);

  Future<void> pruneExpired() async => AppDatabase.instance.db.delete(
    'kv_cache', where: 'expires_at IS NOT NULL AND expires_at < ?',
    whereArgs: [DateTime.now().millisecondsSinceEpoch]);
}
