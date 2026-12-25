import 'package:flutter_test/flutter_test.dart';
import 'package:gito/core/network/rate_limiter.dart';

void main() {
  group('RateLimiter', () {
    test('reads headers case-insensitively and parses string values', () {
      final limiter = RateLimiter()
        ..updateFromHeaders({
          'X-RateLimit-Remaining': '42',
          'x-ratelimit-limit': 5000,
          'X-RateLimit-Reset': '1893456000',
        });
      expect(limiter.remaining, 42);
      expect(limiter.limit, 5000);
      expect(limiter.isLow, isTrue);
      expect(limiter.isCritical, isTrue);
      expect(limiter.updatedAt, isNotNull);
    });

    test('reserves a safety margin before approving calls', () {
      final limiter = RateLimiter()..remaining = 10;
      expect(limiter.canAfford(5), isTrue);
      expect(limiter.canAfford(6), isFalse);
      expect(limiter.canAfford(8, margin: 1), isTrue);
    });

    test('unknown quota does not block requests', () {
      expect(RateLimiter().canAfford(100), isTrue);
    });
  });
}
