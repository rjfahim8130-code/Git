import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:sqflite/sqflite.dart';
import 'db/app_database.dart';

class GhAccount {
  final String id;
  final String label;
  final String token;
  final String? login;
  final String? avatarUrl;

  const GhAccount({
    required this.id, required this.label, required this.token,
    this.login, this.avatarUrl,
  });

  GhAccount copyWith({String? label, String? token, String? login, String? avatarUrl}) {
    return GhAccount(
      id: id, label: label ?? this.label, token: token ?? this.token,
      login: login ?? this.login, avatarUrl: avatarUrl ?? this.avatarUrl,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id, 'label': label, 'token': token, 'login': login, 'avatarUrl': avatarUrl,
  };

  factory GhAccount.fromJson(Map<String, dynamic> j) => GhAccount(
    id: j['id'] as String,
    label: j['label'] as String? ?? 'Account',
    token: j['token'] as String,
    login: j['login'] as String?,
    avatarUrl: j['avatarUrl'] as String?,
  );
}

class AccountStore {
  AccountStore({FlutterSecureStorage? secureStorage, AppDatabase? db})
      : _secure = secureStorage ?? const FlutterSecureStorage(
          aOptions: AndroidOptions(encryptedSharedPreferences: true),
        ),
        _db = db ?? AppDatabase.instance;

  final FlutterSecureStorage _secure;
  final AppDatabase _db;
  static const _keyAccounts = 'gh_accounts_v2';

  Future<List<GhAccount>> loadAccounts() async {
    try {
      final raw = await _secure.read(key: _keyAccounts);
      if (raw == null || raw.isEmpty) return const [];
      final list = jsonDecode(raw) as List;
      return list.map((e) => GhAccount.fromJson(Map<String, dynamic>.from(e as Map))).toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveAccounts(List<GhAccount> accounts) async {
    final encoded = jsonEncode(accounts.map((e) => e.toJson()).toList());
    await _secure.write(key: _keyAccounts, value: encoded);
    await _syncMetadata(accounts);
  }

  Future<void> _syncMetadata(List<GhAccount> accounts) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final batch = _db.db.batch();
    for (final a in accounts) {
      batch.insert('accounts', {
        'id': a.id, 'label': a.label, 'login': a.login,
        'avatar_url': a.avatarUrl, 'created_at': now,
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
      batch.update('accounts', {
        'label': a.label, 'login': a.login, 'avatar_url': a.avatarUrl,
      }, where: 'id = ?', whereArgs: [a.id]);
    }
    await batch.commit(noResult: true);
  }

  Future<void> clearAll() async {
    await _secure.delete(key: _keyAccounts);
    await _db.db.delete('accounts');
  }
}
