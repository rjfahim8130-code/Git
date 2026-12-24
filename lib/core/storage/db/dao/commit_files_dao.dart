import 'package:sqflite/sqflite.dart';
import '../app_database.dart';

class CommitFileEntry {
  final String path; final String status;
  final int additions; final int deletions; final int changes;
  final String? patch; final bool patchTruncated;
  const CommitFileEntry({required this.path, required this.status,
    this.additions = 0, this.deletions = 0, this.changes = 0,
    this.patch, this.patchTruncated = false});
}

class CommitFilesDao {
  CommitFilesDao(this._db);
  final AppDatabase _db;

  Future<void> replaceAll(String repoFullName, String commitSha, List<CommitFileEntry> files) async {
    final batch = _db.db.batch();
    batch.delete('commit_files', where: 'repo_full_name = ? AND commit_sha = ?',
        whereArgs: [repoFullName, commitSha]);
    for (final f in files) {
      batch.insert('commit_files', {
        'repo_full_name': repoFullName, 'commit_sha': commitSha, 'path': f.path,
        'status': f.status, 'additions': f.additions, 'deletions': f.deletions,
        'changes': f.changes, 'patch': f.patch, 'patch_truncated': f.patchTruncated ? 1 : 0,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await batch.commit(noResult: true);
  }

  Future<List<CommitFileEntry>> list(String repoFullName, String commitSha) async {
    final rows = await _db.db.query('commit_files',
        where: 'repo_full_name = ? AND commit_sha = ?',
        whereArgs: [repoFullName, commitSha], orderBy: 'path ASC');
    return rows.map((r) => CommitFileEntry(
      path: r['path'] as String? ?? '', status: r['status'] as String? ?? '',
      additions: (r['additions'] as num?)?.toInt() ?? 0,
      deletions: (r['deletions'] as num?)?.toInt() ?? 0,
      changes: (r['changes'] as num?)?.toInt() ?? 0,
      patch: r['patch'] as String?,
      patchTruncated: (r['patch_truncated'] as num?)?.toInt() == 1,
    )).toList();
  }
}
