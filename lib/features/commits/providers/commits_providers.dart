import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/account_providers.dart';
import '../data/commits_repository.dart';

final commitsRepositoryProvider = Provider<CommitsRepository?>((ref) {
  final api = ref.watch(apiProvider);
  if (api == null) return null;
  return CommitsRepository(api: api);
});
