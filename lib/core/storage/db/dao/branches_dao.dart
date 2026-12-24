import 'package:sqflite/sqflite.dart';
import '../../../github/models.dart';
import '../app_database.dart';

class BranchesDao {
  BranchesDao(this._db);
  final AppDatabase _db;

  Future<void> replaceAll(String repoFullName, List<GhBranch> branches) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final batch = _db.db.batch();
    batch.delete('branches', where: 'repo_full_name = ?', whereArgs: [repoFullName]);
    for (final b in branches) {
      batch.insert('branches', {
        'repo_full_name': repoFullName, 'name': b.name, 'sha': b.sha,
        'protected': b.protected ? 1 : 0, 'cached_at': now,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await batch.commit(noResult: true);
  }

  Future<List<GhBranch>> list(String repoFullName) async {
    final rows = await _db.db.query('branches', where: 'repo_full_name = ?',
        whereArgs: [repoFullName], orderBy: 'name ASC');
    return rows.map((r) => GhBranch(
      name: r['name'] as String? ?? '',
      sha: r['sha'] as String?,
      protected: (r['protected'] as num?)?.toInt() == 1,
    )).toList();
  }

  Future<void> delete(String repoFullName, String name) async {
    await _db.db.delete('branches', where: 'repo_full_name = ? AND name = ?',
        whereArgs: [repoFullName, name]);
  }
}
