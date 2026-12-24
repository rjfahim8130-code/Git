import 'package:dio/dio.dart';

class GitHubErrors {
  GitHubErrors._();

  static String friendly(Object e) {
    if (e is DioException) {
      final data = e.response?.data;
      final msg = data is Map
          ? (data['message']?.toString() ?? e.message ?? 'Network error')
          : (e.message ?? 'Network error');
      final status = e.response?.statusCode;
      final blob = '${e.type} ${e.message} $msg'.toLowerCase();

      if (e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.unknown ||
          blob.contains('failed host lookup') ||
          blob.contains('socketexception') ||
          blob.contains('network is unreachable') ||
          blob.contains('connection errored') ||
          blob.contains('timed out')) {
        return 'নেটওয়ার্ক/DNS সমস্যা: api.github.com-এ পৌঁছানো যাচ্ছে না। '
            'Wi‑Fi বা মোবাইল ডেটা চালু আছে কিনা দেখুন, VPN/Private DNS বন্ধ করুন।';
      }
      if (status == 401) {
        return 'টোকেন সঠিক নয়। নতুন PAT বানিয়ে আবার দিন (repo scope)।';
      }
      if (status == 403) {
        if (blob.contains('rate limit')) {
          return 'API rate limit শেষ। কিছুক্ষণ পর চেষ্টা করুন।';
        }
        return 'অনুমতি নেই। Token-এ repo অথবা Contents: Read and write লাগবে।';
      }
      if (status == 404) {
        return 'রিপো/রিসোর্স পাওয়া যায়নি। নাম ও টোকেন অ্যাক্সেস চেক করুন।';
      }
      if (status == 409) {
        return 'ব্রাঞ্চ কনফ্লিক্ট — রিমোট বদলেছে। আবার চেষ্টা করুন।';
      }
      if (status == 422) {
        return 'অবৈধ রিকোয়েস্ট: $msg';
      }
      if (status == 429) {
        return 'Too many requests। একটু পর চেষ্টা করুন।';
      }
      if (status != null && status >= 500) {
        return 'GitHub সার্ভার এরর ($status)। একটু পর চেষ্টা করুন।';
      }
      if (status != null && status >= 400) {
        return msg;
      }
      return msg;
    }
    final s = e.toString().toLowerCase();
    if (s.contains('failed host lookup') || s.contains('socketexception')) {
      return 'নেটওয়ার্ক/DNS সমস্যা — api.github.com resolve হচ্ছে না।';
    }
    return e.toString().replaceFirst('Exception: ', '');
  }
}
