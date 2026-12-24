import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'migrations.dart';

class AppDatabase {
  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();
  static const int _version = 1;
  Database? _db;

  Database get db {
    final d = _db;
    if (d == null) throw StateError('AppDatabase.init() not called');
    return d;
  }

  Future<void> init() async {
    if (_db != null) return;
    final dir = await getDatabasesPath();
    final path = p.join(dir, 'gito.db');
    _db = await openDatabase(
      path, version: _version,
      onConfigure: (d) async { await d.execute('PRAGMA foreign_keys = ON'); },
      onCreate: (d, v) async { for (final sql in Migrations.v1) { await d.execute(sql); } },
      onUpgrade: (d, oldV, newV) async {},
    );
  }

  Future<void> close() async { await _db?.close(); _db = null; }

  Future<void> reset() async {
    await close();
    final dir = await getDatabasesPath();
    final path = p.join(dir, 'gito.db');
    await deleteDatabase(path);
    await init();
  }

  Future<Map<String, int>> tableRowCounts() async {
    final tables = [
      'accounts','repos','branches','tree_items','file_cache','commits',
      'commit_files','uploads','downloads','activity','editor_drafts','kv_cache',
    ];
    final out = <String, int>{};
    for (final t in tables) {
      final r = await db.rawQuery('SELECT COUNT(*) AS c FROM $t');
      out[t] = (r.first['c'] as num?)?.toInt() ?? 0;
    }
    return out;
  }

  Future<void> clearTable(String table) async { await db.delete(table); }

  Future<void> clearCacheTables() async {
    for (final t in ['repos','branches','tree_items','file_cache','commits','commit_files','kv_cache']) {
      await db.delete(t);
    }
  }
}
