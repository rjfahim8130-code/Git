import 'dart:convert';

import '../storage/account_store.dart';
import 'token_guard.dart';

class SecureExport {
  SecureExport._();

  static String accountsMetadata(List<GhAccount> accounts) {
    final safe = accounts
        .map((a) => {
              'id': a.id,
              'label': a.label,
              'login': a.login,
              'avatar_url': a.avatarUrl,
            })
        .toList();

    final json = const JsonEncoder.withIndent('  ').convert({
      'exported_at': DateTime.now().toUtc().toIso8601String(),
      'note': 'Tokens are NOT included. Re-add them on the new device.',
      'accounts': safe,
    });

    if (!TokenGuard.looksSafeForExport(json)) {
      throw StateError('Refusing to export: token pattern detected.');
    }
    return json;
  }

  static String summary(List<GhAccount> accounts) {
    final labels = accounts.map((a) => a.label).join(', ');
    return '${accounts.length} account(s): $labels (tokens not included)';
  }
}
