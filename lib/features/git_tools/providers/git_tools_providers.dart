import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/account_providers.dart';
import '../data/pr_repository.dart';
import '../data/issues_repository.dart';
import '../data/tags_releases_repository.dart';

final prRepositoryProvider = Provider<PrRepository?>((ref) {
  final api = ref.watch(apiProvider);
  if (api == null) return null;
  return PrRepository(api: api);
});

final issuesRepositoryProvider = Provider<IssuesRepository?>((ref) {
  final api = ref.watch(apiProvider);
  if (api == null) return null;
  return IssuesRepository(api: api);
});

final tagsReleasesRepositoryProvider = Provider<TagsReleasesRepository?>((ref) {
  final api = ref.watch(apiProvider);
  if (api == null) return null;
  return TagsReleasesRepository(api: api);
});
