import 'package:dio/dio.dart';

class RetryPolicy {
  RetryPolicy._();

  static const int maxGetRetries = 1;
  static const int maxRateLimitRetries = 2;

  static bool isRateLimitError(DioException e) {
    final code = e.response?.statusCode;
    if (code == 429) return true;
    if (code == 403) {
      final headers = e.response?.headers.map ?? const {};
      for (final k in headers.keys) {
        if (k.toLowerCase() == 'x-ratelimit-remaining') {
          final v = headers[k];
          final s = v is List ? v.first?.toString() : v?.toString();
          if (s == '0') return true;
        }
      }
    }
    return false;
  }

  static bool isTransient(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return true;
      default:
        break;
    }
    final code = e.response?.statusCode;
    if (code != null && code >= 500 && code < 600) return true;
    return false;
  }

  static bool isIdempotent(DioException e) {
    final m = e.requestOptions.method.toUpperCase();
    return m == 'GET' || m == 'HEAD';
  }

  static Duration? nextDelay(DioException e, int attempt) {
    if (isRateLimitError(e)) {
      if (attempt >= maxRateLimitRetries) return null;
      final retryAfter = _retryAfter(e);
      if (retryAfter != null) return retryAfter;
      final reset = _rateReset(e);
      if (reset != null) return reset;
      return Duration(seconds: 2 << attempt);
    }
    if (isTransient(e) && isIdempotent(e)) {
      if (attempt >= maxGetRetries) return null;
      return Duration(milliseconds: 500 * (attempt + 1));
    }
    return null;
  }

  static Duration? _retryAfter(DioException e) {
    final headers = e.response?.headers.map ?? const {};
    for (final k in headers.keys) {
      if (k.toLowerCase() == 'retry-after') {
        final v = headers[k];
        final s = v is List ? v.first?.toString() : v?.toString();
        final secs = int.tryParse(s ?? '');
        if (secs != null) return Duration(seconds: secs);
      }
    }
    return null;
  }

  static Duration? _rateReset(DioException e) {
    final headers = e.response?.headers.map ?? const {};
    for (final k in headers.keys) {
      if (k.toLowerCase() == 'x-ratelimit-reset') {
        final v = headers[k];
        final s = v is List ? v.first?.toString() : v?.toString();
        final epoch = int.tryParse(s ?? '');
        if (epoch != null) {
          final reset = DateTime.fromMillisecondsSinceEpoch(epoch * 1000, isUtc: true);
          final d = reset.difference(DateTime.now().toUtc());
          if (d.isNegative) return const Duration(seconds: 1);
          return d > const Duration(minutes: 5) ? const Duration(minutes: 5) : d;
        }
      }
    }
    return null;
  }
}
