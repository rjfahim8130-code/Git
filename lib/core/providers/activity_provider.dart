import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../storage/db/app_database.dart';
import '../storage/db/dao/activity_dao.dart';

final activityDaoProvider = Provider<ActivityDao>((ref) => ActivityDao(AppDatabase.instance));

class ActivityEntry {
  final int id; final String? accountId; final String? repoFullName;
  final String type; final String? title; final String? detail; final DateTime createdAt;
  const ActivityEntry({required this.id, this.accountId, this.repoFullName,
    required this.type, this.title, this.detail, required this.createdAt});
  factory ActivityEntry.fromRow(Map<String, Object?> r) => ActivityEntry(
    id: (r['id'] as num?)?.toInt() ?? 0, accountId: r['account_id'] as String?,
    repoFullName: r['repo_full_name'] as String?, type: r['type'] as String? ?? '',
    title: r['title'] as String?, detail: r['detail'] as String?,
    createdAt: DateTime.fromMillisecondsSinceEpoch((r['created_at'] as num?)?.toInt() ?? 0),
  );
}

class ActivityNotifier extends StateNotifier<AsyncValue<List<ActivityEntry>>> {
  ActivityNotifier(this._dao) : super(const AsyncValue.loading());
  final ActivityDao _dao;
  Future<void> load() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final rows = await _dao.list(limit: 50);
      return rows.map(ActivityEntry.fromRow).toList();
    });
  }
  Future<void> add({String? accountId, String? repoFullName, required String type,
      String? title, String? detail}) async {
    await _dao.add(accountId: accountId, repoFullName: repoFullName, type: type, title: title, detail: detail);
    await load();
  }
  Future<void> clear() async { await _dao.clear(); await load(); }
}

final activityProvider = StateNotifierProvider<ActivityNotifier, AsyncValue<List<ActivityEntry>>>((ref) {
  return ActivityNotifier(ref.read(activityDaoProvider))..load();
});
