import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final prefsStoreProvider = Provider<PrefsStore>((ref) => PrefsStore());

class PrefsStore {
  static const _kTheme = 'theme_mode_v1';
  static const _kActiveAccount = 'active_account_id_v1';
  static const _kLastRepo = 'last_repo_v1';
  static const _kLastBranch = 'last_branch_v1';

  Future<SharedPreferences> get _p => SharedPreferences.getInstance();

  Future<String?> getThemeMode() async => (await _p).getString(_kTheme);
  Future<void> setThemeMode(String mode) async => (await _p).setString(_kTheme, mode);

  Future<String?> getActiveAccountId() async => (await _p).getString(_kActiveAccount);
  Future<void> setActiveAccountId(String? id) async {
    final p = await _p;
    if (id == null) { await p.remove(_kActiveAccount); }
    else { await p.setString(_kActiveAccount, id); }
  }

  Future<String?> getLastRepo() async => (await _p).getString(_kLastRepo);
  Future<void> setLastRepo(String? v) async {
    final p = await _p;
    if (v == null) { await p.remove(_kLastRepo); }
    else { await p.setString(_kLastRepo, v); }
  }

  Future<String?> getLastBranch() async => (await _p).getString(_kLastBranch);
  Future<void> setLastBranch(String? v) async {
    final p = await _p;
    if (v == null) { await p.remove(_kLastBranch); }
    else { await p.setString(_kLastBranch, v); }
  }
}
