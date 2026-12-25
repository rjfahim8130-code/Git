/// Central cache lifetimes for GitHub resources.
///
/// Keep these values conservative: GitHub data can change frequently and the
/// cache is a convenience for offline/read-only browsing, never an authority
/// for write operations.
class CachePolicy {
  CachePolicy._();

  static const Duration profile = Duration(minutes: 15);
  static const Duration repositories = Duration(minutes: 5);
  static const Duration branches = Duration(minutes: 5);
  static const Duration repositoryTree = Duration(minutes: 3);
  static const Duration fileContent = Duration(minutes: 30);
  static const Duration commits = Duration(minutes: 5);
  static const Duration issuesAndPullRequests = Duration(minutes: 2);
  static const Duration workflowRuns = Duration(minutes: 1);

  /// Cache keys are account-scoped so switching GitHub accounts cannot leak
  /// one account's private repository metadata into another account's view.
  static String key({
    required String accountId,
    required String resource,
    String qualifier = '',
  }) {
    final account = accountId.trim();
    final name = resource.trim();
    if (account.isEmpty || name.isEmpty) {
      throw ArgumentError('accountId and resource must not be empty');
    }
    final suffix = qualifier.trim();
    return suffix.isEmpty ? 'gh:$account:$name' : 'gh:$account:$name:$suffix';
  }

  /// Writes must never be fulfilled from a stale cache entry.
  static bool mayUseCacheForWrite({required bool isOnline}) => false;
}
