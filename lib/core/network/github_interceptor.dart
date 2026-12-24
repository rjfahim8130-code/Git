import 'package:dio/dio.dart';
import 'rate_limiter.dart';
import 'retry_policy.dart';

class GitHubInterceptor extends Interceptor {
  GitHubInterceptor({
    required this.token,
    required this.rateLimiter,
  });

  final String token;
  final RateLimiter rateLimiter;
  late Dio parentDio;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers['Authorization'] = 'Bearer $token';
    options.headers['Accept'] = 'application/vnd.github+json';
    options.headers['X-GitHub-Api-Version'] = '2022-11-28';
    options.headers['User-Agent'] = 'Gito-Android-App';
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    rateLimiter.updateFromHeaders(response.headers.map);
    handler.next(response);
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    rateLimiter.updateFromHeaders(err.response?.headers.map ?? const {});
    final attempt = (err.requestOptions.extra['_retry_attempt'] as int?) ?? 0;
    final delay = RetryPolicy.nextDelay(err, attempt);
    if (delay == null) {
      handler.next(err);
      return;
    }
    final opts = err.requestOptions;
    opts.extra['_retry_attempt'] = attempt + 1;
    await Future<void>.delayed(delay);
    try {
      final response = await parentDio.fetch(opts);
      handler.resolve(response);
    } on DioException catch (e) {
      handler.next(e);
    } catch (_) {
      handler.next(err);
    }
  }
}
