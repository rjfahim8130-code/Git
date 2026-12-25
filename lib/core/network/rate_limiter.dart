import 'package:flutter/foundation.dart';

class RateLimiter {
  int? remaining;
  int? limit;
  DateTime? resetAt;
  DateTime? updatedAt;

  RateLimiter();

  void updateFromHeaders(Map<String, dynamic> headers) {
    final rem = _intHeader(headers, 'x-ratelimit-remaining');
    final lim = _intHeader(headers, 'x-ratelimit-limit');
    final reset = _intHeader(headers, 'x-ratelimit-reset');
    if (rem != null) remaining = rem;
    if (lim != null) limit = lim;
    if (reset != null) {
      resetAt = DateTime.fromMillisecondsSinceEpoch(reset * 1000, isUtc: true);
    }
    updatedAt = DateTime.now();
  }

  bool get isLow => remaining != null && remaining! < 1000;
  bool get isCritical => remaining != null && remaining! < 100;
  bool get isExhausted => remaining != null && remaining! <= 0;

  Duration? get untilReset {
    if (resetAt == null) return null;
    final d = resetAt!.difference(DateTime.now().toUtc());
    return d.isNegative ? Duration.zero : d;
  }

  bool canAfford(int callsNeeded, {int margin = 5}) {
    if (remaining == null) return true;
    return remaining! >= (callsNeeded + margin);
  }

  int? _intHeader(Map<String, dynamic> h, String key) {
    for (final e in h.entries) {
      if (e.key.toLowerCase() == key) {
        final v = e.value;
        if (v is int) return v;
        if (v is String) return int.tryParse(v);
        if (v is List && v.isNotEmpty) return int.tryParse(v.first.toString());
      }
    }
    return null;
  }

  void debugPrintState() {
    debugPrint(
      '[RateLimiter] remaining=$remaining limit=$limit resetIn=${untilReset?.inSeconds}s',
    );
  }
}
