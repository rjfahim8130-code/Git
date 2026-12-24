class PathUtils {
  PathUtils._();

  static String normalize(String raw) {
    final p = raw.trim().replaceAll('\\', '/');
    if (p.startsWith('/')) throw FormatException('Leading slash not allowed: $raw');
    if (RegExp(r'^[A-Za-z]:').hasMatch(p)) throw FormatException('Absolute drive path not allowed: $raw');
    final segs = p.split('/').where((s) => s.isNotEmpty).toList();
    for (final s in segs) {
      if (s == '.' || s == '..') throw FormatException('Relative segment not allowed: $raw');
      if (_hasControlChars(s)) throw FormatException('Control characters in path: $raw');
    }
    if (segs.isEmpty) throw FormatException('Empty path');
    return segs.join('/');
  }

  static String? tryNormalize(String raw) {
    try { return normalize(raw); } catch (_) { return null; }
  }

  static String join(String prefix, String path) {
    final p = normalize(prefix); final q = normalize(path);
    return '$p/$q';
  }

  static (String, String)? findCaseCollision(Iterable<String> paths) {
    final seen = <String, String>{};
    for (final p in paths) {
      final key = p.toLowerCase();
      final prev = seen[key];
      if (prev != null && prev != p) return (prev, p);
      seen[key] = p;
    }
    return null;
  }

  static bool _hasControlChars(String s) {
    for (final c in s.codeUnits) { if (c < 0x20 || c == 0x7F) return true; }
    return false;
  }

  static String basename(String path) {
    final n = normalize(path);
    final i = n.lastIndexOf('/');
    return i < 0 ? n : n.substring(i + 1);
  }

  static String dirname(String path) {
    final n = normalize(path);
    final i = n.lastIndexOf('/');
    return i < 0 ? '' : n.substring(0, i);
  }
}
