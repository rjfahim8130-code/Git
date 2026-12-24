import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/account_providers.dart';
import '../../../core/storage/db/app_database.dart';
import '../../../core/storage/db/dao/activity_dao.dart';
import '../../../core/storage/db/dao/tree_dao.dart';
import '../../../core/storage/db/dao/uploads_dao.dart';
import '../data/upload_repository.dart';

final uploadRepositoryProvider = Provider<UploadRepository?>((ref) {
  final api = ref.watch(apiProvider);
  if (api == null) return null;
  return UploadRepository(
    api: api,
    treeDao: TreeDao(AppDatabase.instance),
    uploadsDao: UploadsDao(AppDatabase.instance),
    activityDao: ActivityDao(AppDatabase.instance),
  );
});
