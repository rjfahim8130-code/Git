import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/account_providers.dart';
import '../../../core/storage/db/app_database.dart';
import '../../../core/storage/db/dao/file_cache_dao.dart';
import '../../../core/storage/db/dao/tree_dao.dart';
import '../data/explorer_repository.dart';

final explorerRepositoryProvider = Provider<ExplorerRepository?>((ref) {
  final api = ref.watch(apiProvider);
  if (api == null) return null;
  return ExplorerRepository(api: api, treeDao: TreeDao(AppDatabase.instance), fileCacheDao: FileCacheDao(AppDatabase.instance));
});
