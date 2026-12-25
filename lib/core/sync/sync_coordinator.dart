import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';
import '../github/models.dart';
import '../providers/account_providers.dart';
import '../storage/db/app_database.dart';
import 'sync_state.dart';

final syncCoordinatorProvider = StateNotifierProvider<SyncCoordinator, SyncState>((ref) {
  return SyncCoordinator(ref);
});

class SyncCoordinator extends StateNotifier<SyncState> {
  SyncCoordinator(this.ref) : super(const SyncState());
  final Ref ref;
  DateTime? _lastAttempt;
  Future<void>? _running;
  static const minimumInterval = Duration(seconds: 45);

  Future<void> syncNow({bool force = false}) async {
    if (_running != null) return _running!;
    final now = DateTime.now();
    if (!force && _lastAttempt != null && now.difference(_lastAttempt!) < minimumInterval) return;
    final account = ref.read(activeAccountProvider);
    final api = ref.read(apiProvider);
    if (account == null || api == null) return;
    _lastAttempt = now;
    _running = _perform(api, account.id);
    try { await _running; } finally { _running = null; }
  }

  Future<void> _perform(dynamic api, String accountId) async {
    state = state.copyWith(status: SyncStatus.syncing, message: 'Refreshing GitHub data');
    try {
      // Fetch independent, low-cost account-level data in parallel.
      final results = await Future.wait<dynamic>([
        api.getUser() as Future<dynamic>,
        api.listRepos() as Future<dynamic>,
        api.getRateLimit() as Future<dynamic>,
      ]);
      final user = Map<String, dynamic>.from(results[0] as Map);
      final repos = List<GhRepo>.from(results[1] as List<GhRepo>);
      final rate = Map<String, dynamic>.from(results[2] as Map);
      final db = AppDatabase.instance.db;
      final now = DateTime.now().millisecondsSinceEpoch;
      await db.transaction((txn) async {
        await txn.update('accounts', {
          'login': user['login']?.toString(),
          'avatar_url': user['avatar_url']?.toString(),
          'last_used_at': now,
        }, where: 'id = ?', whereArgs: [accountId]);
        for (final r in repos) {
          await txn.insert('repos', {
            'id': r.id, 'full_name': r.fullName, 'owner': r.owner, 'name': r.name,
            'private': r.private ? 1 : 0, 'default_branch': r.defaultBranch,
            'description': r.description, 'pushed_at': r.pushedAt?.millisecondsSinceEpoch,
            'updated_at': r.updatedAt?.millisecondsSinceEpoch, 'cached_at': now,
            'account_id': accountId,
          }, conflictAlgorithm: ConflictAlgorithm.ignore);
          await txn.update('repos', {
            'owner': r.owner, 'name': r.name, 'private': r.private ? 1 : 0,
            'default_branch': r.defaultBranch, 'description': r.description,
            'pushed_at': r.pushedAt?.millisecondsSinceEpoch,
            'updated_at': r.updatedAt?.millisecondsSinceEpoch, 'cached_at': now,
            'account_id': accountId,
          }, where: 'id = ?', whereArgs: [r.id]);
        }
        await txn.insert('kv_cache', {
          'key': 'sync:rate_limit:$accountId', 'value': jsonEncode(rate),
          'expires_at': now + const Duration(minutes: 5).inMilliseconds,
        }, conflictAlgorithm: ConflictAlgorithm.replace);
        await txn.insert('kv_cache', {
          'key': 'sync:last_success:$accountId', 'value': now.toString(),
          'expires_at': null,
        }, conflictAlgorithm: ConflictAlgorithm.replace);
      });
      state = SyncState(status: SyncStatus.success, lastSync: DateTime.now(), syncedRepositories: repos.length);
    } catch (e) {
      state = state.copyWith(status: SyncStatus.error, message: e.toString());
    }
  }
}
