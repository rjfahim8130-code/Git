import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../storage/prefs_store.dart';

class SessionTarget {
  final String owner; final String repo; final String branch;
  const SessionTarget({required this.owner, required this.repo, required this.branch});
  String get fullName => '$owner/$repo';
}

class SessionNotifier extends StateNotifier<SessionTarget?> {
  SessionNotifier(this._prefs) : super(null);
  final PrefsStore _prefs;

  Future<void> restore() async {
    final fullName = await _prefs.getLastRepo();
    final branch = await _prefs.getLastBranch() ?? 'main';
    if (fullName == null || !fullName.contains('/')) return;
    final parts = fullName.split('/');
    if (parts.length != 2) return;
    state = SessionTarget(owner: parts[0], repo: parts[1], branch: branch);
  }

  Future<void> set({required String owner, required String repo, required String branch}) async {
    state = SessionTarget(owner: owner, repo: repo, branch: branch);
    await _prefs.setLastRepo('$owner/$repo');
    await _prefs.setLastBranch(branch);
  }

  Future<void> setBranch(String branch) async {
    final cur = state;
    if (cur == null) return;
    state = SessionTarget(owner: cur.owner, repo: cur.repo, branch: branch);
    await _prefs.setLastBranch(branch);
  }

  Future<void> clear() async {
    state = null;
    await _prefs.setLastRepo(null);
    await _prefs.setLastBranch(null);
  }
}

final sessionProvider = StateNotifierProvider<SessionNotifier, SessionTarget?>((ref) {
  return SessionNotifier(ref.read(prefsStoreProvider))..restore();
});
