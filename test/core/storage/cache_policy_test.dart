import 'package:flutter_test/flutter_test.dart';
import 'package:gito/core/storage/cache_policy.dart';

void main() {
  group('CachePolicy', () {
    test('produces account-scoped deterministic keys', () {
      expect(
        CachePolicy.key(accountId: 'acct-1', resource: 'repos', qualifier: 'page-1'),
        'gh:acct-1:repos:page-1',
      );
      expect(
        CachePolicy.key(accountId: 'acct-2', resource: 'repos', qualifier: 'page-1'),
        isNot(CachePolicy.key(accountId: 'acct-1', resource: 'repos', qualifier: 'page-1')),
      );
    });

    test('rejects empty account and resource identifiers', () {
      expect(() => CachePolicy.key(accountId: '', resource: 'repos'), throwsArgumentError);
      expect(() => CachePolicy.key(accountId: 'acct', resource: ' '), throwsArgumentError);
    });

    test('sets shorter TTL for volatile resources', () {
      expect(CachePolicy.workflowRuns, lessThan(CachePolicy.fileContent));
      expect(CachePolicy.issuesAndPullRequests, lessThan(CachePolicy.repositories));
    });

    test('never allows stale cache to authorize a write', () {
      expect(CachePolicy.mayUseCacheForWrite(isOnline: true), isFalse);
      expect(CachePolicy.mayUseCacheForWrite(isOnline: false), isFalse);
    });
  });
}
