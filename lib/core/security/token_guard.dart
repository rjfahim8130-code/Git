import 'dart:developer' as dev;

class TokenGuard {
  TokenGuard._();

  static final _ghTokenRe = RegExp(
    r'\b(gh[pousr]_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{20,})\b',
  );

  static final _bearerRe = RegExp(
    r'(Bearer\s+)([A-Za-z0-9._\-]+)',
    caseSensitive: false,
  );

  static final _basicRe = RegExp(
    r'(Basic\s+)([A-Za-z0-9+/=]+)',
    caseSensitive: false,
  );

  // Covers common URL/query and JSON-style token fields in diagnostic text.
  // Deliberately does not parse or mutate URLs used by the API client.
  static final _tokenFieldRe = RegExp(
    r'((?:access_token|refresh_token|token|client_secret)\s*[=:]\s*[\"\']?)([^&\s,\"\']+)',
    caseSensitive: false,
  );

  static String redact(String input) {
    var out = input;
    out = out.replaceAllMapped(_ghTokenRe, (_) => 'ghp_***REDACTED***');
    out = out.replaceAllMapped(_bearerRe, (m) => '${m.group(1)}***REDACTED***');
    out = out.replaceAllMapped(_basicRe, (m) => '${m.group(1)}***REDACTED***');
    out = out.replaceAllMapped(
      _tokenFieldRe,
      (m) => '${m.group(1)}***REDACTED***',
    );
    return out;
  }

  static void log(String message, {String name = 'gito'}) {
    dev.log(redact(message), name: name);
  }

  static String fingerprint(String token) {
    if (token.isEmpty) return 'empty';
    if (token.length <= 6) return '***';
    return '…${token.substring(token.length - 4)}';
  }

  static bool looksSafeForExport(String s) {
    return !_ghTokenRe.hasMatch(s) &&
        !_bearerRe.hasMatch(s) &&
        !_basicRe.hasMatch(s) &&
        !_tokenFieldRe.hasMatch(s);
  }
}
