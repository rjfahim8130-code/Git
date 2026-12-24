import 'package:sqflite/sqflite.dart';
import '../../../github/models.dart';
import '../app_database.dart';

class CommitsDao {
  CommitsDao(this._db);
  final AppDatabase _db;

  Future<void> upsertAll(String repoFullName, List<GhCommitSummary> commits) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final batch = _db.db.batch();
    for (final c in commits) {
      batch.insert('commits', {
        'repo_full_name': repoFullName, 'sha': c.sha, 'message': c.message,
        'author_name': c.authorName, 'author_login': c.authorLogin,
        'author_avatar': c.authorAvatar, 'date': c.date?.millisecondsSinceEpoch,
        'cached_at': now,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await batch.commit(noResult: true);
  }

  Future<List<GhCommitSummary>> list(String repoFullName, {int limit = 50}) async {
    final rows = await _db.db.query('commits', where: 'repo_full_name = ?',
        whereArgs: [repoFullName], orderBy: 'date DESC', limit: limit);
    return rows.map((r) => GhCommitSummary(
      sha: r['sha'] as String? ?? '', message: r['message'] as String? ?? '',
      authorName: r['author_name'] as String?, authorLogin: r['author_login'] as String?,
      authorAvatar: r['author_avatar'] as String?,
      date: r['date'] == null ? null : DateTime.fromMillisecondsSinceEpoch(r['date'] as int),
    )).toList();
  }

  Future<void> clearRepo(String repoFullName) async {
    await _db.db.delete('commits', where: 'repo_full_name = ?', whereArgs: [repoFullName]);
  }
}
