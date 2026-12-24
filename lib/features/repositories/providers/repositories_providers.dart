import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/account_providers.dart';
import '../data/repositories_repository.dart';

final repositoriesRepositoryProvider = Provider<RepositoriesRepository?>((ref) {
  final api = ref.watch(apiProvider);
  if (api == null) return null;
  return RepositoriesRepository(api: api);
});
