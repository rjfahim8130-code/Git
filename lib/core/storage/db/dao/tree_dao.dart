import 'package:sqflite/sqflite.dart';
import '../../../github/models.dart';
import '../app_database.dart';

class TreeDao {
  TreeDao(this._db);
  final AppDatabase _db;

  Future<void> replaceTree({required String repoFullName, required String branch,
      required String treeSha, required List<GhTreeItem> items}) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final batch = _db.db.batch();
    batch.delete('tree_items', where: 'repo_full_name = ? AND branch = ? AND tree_sha != ?',
        whereArgs: [repoFullName, branch, treeSha]);
    batch.delete('tree_items', where: 'repo_full_name = ? AND branch = ? AND tree_sha = ?',
        whereArgs: [repoFullName, branch, treeSha]);
    for (final it in items) {
      batch.insert('tree_items', {
        'repo_full_name': repoFullName, 'branch': branch, 'tree_sha': treeSha,
        'path': it.path, 'type': it.type, 'sha': it.sha, 'size': it.size,
        'mode': it.mode, 'cached_at': now,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await batch.commit(noResult: true);
  }

  Future<List<GhTreeItem>> list({required String repoFullName, required String branch,
      String? treeSha, String type = 'blob', String? pathPrefix, int limit = 5000}) async {
    final where = StringBuffer('repo_full_name = ? AND branch = ?');
    final args = <Object?>[repoFullName, branch];
    if (treeSha != null) { where.write(' AND tree_sha = ?'); args.add(treeSha); }
    if (type.isNotEmpty) { where.write(' AND type = ?'); args.add(type); }
    if (pathPrefix != null && pathPrefix.isNotEmpty) {
      where.write(' AND path LIKE ?'); args.add('$pathPrefix%');
    }
    final rows = await _db.db.query('tree_items', where: where.toString(),
        whereArgs: args, orderBy: 'path ASC', limit: limit);
    return rows.map((r) => GhTreeItem(
      path: r['path'] as String? ?? '', type: r['type'] as String? ?? '',
      sha: r['sha'] as String?, size: (r['size'] as num?)?.toInt(),
      mode: r['mode'] as String?,
    )).toList();
  }

  Future<List<GhTreeItem>> search({required String repoFullName, required String branch,
      required String query, int limit = 200}) async {
    final q = '%${query.toLowerCase()}%';
    final rows = await _db.db.query('tree_items',
        where: 'repo_full_name = ? AND branch = ? AND type = ? AND lower(path) LIKE ?',
        whereArgs: [repoFullName, branch, 'blob', q], orderBy: 'path ASC', limit: limit);
    return rows.map((r) => GhTreeItem(
      path: r['path'] as String? ?? '', type: r['type'] as String? ?? '',
      sha: r['sha'] as String?, size: (r['size'] as num?)?.toInt(),
    )).toList();
  }

  Future<void> clearRepo(String repoFullName) async {
    await _db.db.delete('tree_items', where: 'repo_full_name = ?', whereArgs: [repoFullName]);
  }
}
