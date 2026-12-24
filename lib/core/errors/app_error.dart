import '../github/errors.dart';

enum AppErrorKind {
  network,
  auth,
  permission,
  notFound,
  conflict,
  invalidInput,
  rateLimit,
  server,
  unknown,
}

class AppError implements Exception {
  final AppErrorKind kind;
  final String message;
  final Object? cause;

  const AppError({
    required this.kind,
    required this.message,
    this.cause,
  });

  factory AppError.from(Object error) {
    final friendly = GitHubErrors.friendly(error);
    final kind = _classify(error);
    return AppError(kind: kind, message: friendly, cause: error);
  }

  static AppErrorKind _classify(Object error) {
    final s = error.toString().toLowerCase();
    if (s.contains('401') || s.contains('unauthorized')) return AppErrorKind.auth;
    if (s.contains('403') || s.contains('forbidden')) {
      if (s.contains('rate limit')) return AppErrorKind.rateLimit;
      return AppErrorKind.permission;
    }
    if (s.contains('404') || s.contains('not found')) return AppErrorKind.notFound;
    if (s.contains('409') || s.contains('conflict')) return AppErrorKind.conflict;
    if (s.contains('422') || s.contains('unprocessable')) return AppErrorKind.invalidInput;
    if (s.contains('429') || s.contains('too many')) return AppErrorKind.rateLimit;
    if (s.contains('500') || s.contains('502') || s.contains('503') || s.contains('504')) {
      return AppErrorKind.server;
    }
    if (s.contains('socket') || s.contains('timeout') || s.contains('host lookup') || s.contains('network')) {
      return AppErrorKind.network;
    }
    return AppErrorKind.unknown;
  }

  @override
  String toString() => message;
}
