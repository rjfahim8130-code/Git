import 'package:dio/dio.dart';
import 'github_interceptor.dart';
import 'rate_limiter.dart';

class GitHubDio {
  GitHubDio({required String token, RateLimiter? rateLimiter})
      : rateLimiter = rateLimiter ?? RateLimiter() {
    final interceptor = GitHubInterceptor(
      token: token.trim(),
      rateLimiter: this.rateLimiter,
    );
    dio = Dio(
      BaseOptions(
        baseUrl: 'https://api.github.com',
        connectTimeout: const Duration(seconds: 45),
        receiveTimeout: const Duration(seconds: 90),
        sendTimeout: const Duration(seconds: 90),
        validateStatus: (s) => s != null && s < 400,
      ),
    );
    interceptor.parentDio = dio;
    dio.interceptors.add(interceptor);
  }

  late final Dio dio;
  final RateLimiter rateLimiter;
}
