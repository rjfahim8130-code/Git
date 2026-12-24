import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/account_providers.dart';
import '../../../core/storage/db/app_database.dart';
import '../../../core/storage/db/dao/downloads_dao.dart';
import '../data/actions_repository.dart';

final actionsRepositoryProvider = Provider<ActionsRepository?>((ref) {
  final api = ref.watch(apiProvider);
  if (api == null) return null;
  return ActionsRepository(api: api, downloadsDao: DownloadsDao(AppDatabase.instance));
});
