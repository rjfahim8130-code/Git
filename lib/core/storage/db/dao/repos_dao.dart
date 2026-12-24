import 'package:sqflite/sqflite.dart';
import '../../../../core/github/models.dart';
import '../app_database.dart';

class ReposDao {
  ReposDao(this._db);
  final AppDatabase _db;

  Future<void> upsertAll(String accountId, List<GhRepo> repos) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final batch = _db.db.batch();
    for (final r in repos) {
      batch.insert('repos', {
        'id': r.id, 'full_name': r.fullName, 'owner': r.owner, 'name': r.name,
        'private': r.private ? 1 : 0, 'default_branch': r.defaultBranch,
        'description': r.description,
        'pushed_at': r.pushedAt?.millisecondsSinceEpoch,
        'updated_at': r.updatedAt?.millisecondsSinceEpoch,
        'cached_at': now, 'account_id': accountId,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await batch.commit(noResult: true);
  }

  Future<List<GhRepo>> listByAccount(String accountId, {int limit = 500}) async {
    final rows = await _db.db.query('repos', where: 'account_id = ?',
        whereArgs: [accountId], orderBy: 'updated_at DESC', limit: limit);
    return rows.map(_rowToRepo).toList();
  }

  Future<List<GhRepo>> search(String accountId, String query) async {
    final q = '%${query.toLowerCase()}%';
    final rows = await _db.db.query('repos',
        where: 'account_id = ? AND lower(full_name) LIKE ?',
        whereArgs: [accountId, q], orderBy: 'updated_at DESC', limit: 200);
    return rows.map(_rowToRepo).toList();
  }

  Future<void> setFavorite(String fullName, bool fav) async {
    await _db.db.update('repos', {'favorite': fav ? 1 : 0},
        where: 'full_name = ?', whereArgs: [fullName]);
  }

  Future<Set<String>> favoriteFullNames() async {
    final rows = await _db.db.query('repos', columns: ['full_name'], where: 'favorite = 1');
    return rows.map((r) => r['full_name'] as String).toSet();
  }

  Future<void> clearAccount(String accountId) async {
    await _db.db.delete('repos', where: 'account_id = ?', whereArgs: [accountId]);
  }

  GhRepo _rowToRepo(Map<String, Object?> r) => GhRepo(
    id: (r['id'] as num?)?.toInt() ?? 0,
    fullName: r['full_name'] as String? ?? '',
    owner: r['owner'] as String? ?? '',
    name: r['name'] as String? ?? '',
    private: (r['private'] as num?)?.toInt() == 1,
    defaultBranch: r['default_branch'] as String? ?? 'main',
    description: r['description'] as String?,
    pushedAt: r['pushed_at'] == null ? null : DateTime.fromMillisecondsSinceEpoch(r['pushed_at'] as int),
    updatedAt: r['updated_at'] == null ? null : DateTime.fromMillisecondsSinceEpoch(r['updated_at'] as int),
  );
}
