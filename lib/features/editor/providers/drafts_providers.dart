import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/storage/db/app_database.dart';
import '../../../core/storage/db/dao/editor_drafts_dao.dart';
import '../data/drafts_repository.dart';

final draftsRepositoryProvider = Provider((ref) => DraftsRepository(EditorDraftsDao(AppDatabase.instance)));
