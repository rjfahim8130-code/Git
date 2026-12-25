import 'package:flutter_test/flutter_test.dart';
import 'package:gito/core/security/token_guard.dart';

void main() {
  group('TokenGuard', () {
    test('redacts GitHub classic and fine-grained tokens', () {
      const classic = 'ghp_123456789012345678901234567890123456';
      const fine = 'github_pat_123456789012345678901234567890123456';
      final result = TokenGuard.redact('classic=$classic fine=$fine');
      expect(result, isNot(contains(classic)));
      expect(result, isNot(contains(fine)));
      expect(result, contains('REDACTED'));
    });

    test('redacts bearer, basic and common token fields', () {
      final result = TokenGuard.redact(
        'Authorization: Bearer abc.def_123; Basic YWJjMTIz; '
        'access_token=secret-value&refresh_token=refresh-value',
      );
      expect(result, isNot(contains('abc.def_123')));
      expect(result, isNot(contains('YWJjMTIz')));
      expect(result, isNot(contains('secret-value')));
      expect(result, isNot(contains('refresh-value')));
    });

    test('fingerprint never returns a full token', () {
      expect(TokenGuard.fingerprint(''), 'empty');
      expect(TokenGuard.fingerprint('short'), '***');
      expect(TokenGuard.fingerprint('1234567890'), '…7890');
    });

    test('unsafe export detector catches credentials', () {
      expect(TokenGuard.looksSafeForExport('ordinary log line'), isTrue);
      expect(TokenGuard.looksSafeForExport('token=secret-value'), isFalse);
      expect(TokenGuard.looksSafeForExport('Bearer abc.def'), isFalse);
    });
  });
}
