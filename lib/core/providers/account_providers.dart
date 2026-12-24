import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../github/github_api.dart';
import '../storage/account_store.dart';
import '../storage/prefs_store.dart';

final accountStoreProvider = Provider<AccountStore>((ref) => AccountStore());

class AccountsNotifier extends StateNotifier<AsyncValue<List<GhAccount>>> {
  AccountsNotifier(this._store) : super(const AsyncValue.loading());
  final AccountStore _store;

  Future<void> load() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _store.loadAccounts());
  }

  Future<void> upsert(GhAccount a) async {
    final current = state.valueOrNull ?? const <GhAccount>[];
    final list = List<GhAccount>.from(current);
    final idx = list.indexWhere((x) => x.id == a.id);
    if (idx >= 0) { list[idx] = a; } else { list.add(a); }
    await _store.saveAccounts(list);
    state = AsyncValue.data(list);
  }

  Future<void> remove(String id) async {
    final current = state.valueOrNull ?? const <GhAccount>[];
    final list = List<GhAccount>.from(current)..removeWhere((x) => x.id == id);
    await _store.saveAccounts(list);
    state = AsyncValue.data(list);
  }
}

final accountsProvider = StateNotifierProvider<AccountsNotifier, AsyncValue<List<GhAccount>>>((ref) {
  return AccountsNotifier(ref.read(accountStoreProvider))..load();
});

class ActiveAccountNotifier extends StateNotifier<String?> {
  ActiveAccountNotifier(this._prefs) : super(null);
  final PrefsStore _prefs;
  Future<void> load() async { state = await _prefs.getActiveAccountId(); }
  Future<void> set(String? id) async { await _prefs.setActiveAccountId(id); state = id; }
}

final activeAccountIdProvider = StateNotifierProvider<ActiveAccountNotifier, String?>((ref) {
  return ActiveAccountNotifier(ref.read(prefsStoreProvider))..load();
});

final activeAccountProvider = Provider<GhAccount?>((ref) {
  final activeId = ref.watch(activeAccountIdProvider);
  final accounts = ref.watch(accountsProvider).valueOrNull ?? const <GhAccount>[];
  if (accounts.isEmpty) return null;
  if (activeId == null) return accounts.first;
  for (final a in accounts) { if (a.id == activeId) return a; }
  return accounts.first;
});

final apiProvider = Provider<GitHubApi?>((ref) {
  final account = ref.watch(activeAccountProvider);
  if (account == null || account.token.isEmpty) return null;
  return GitHubApi(account.token);
});
