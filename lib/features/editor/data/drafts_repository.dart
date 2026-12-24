import '../../../core/storage/db/dao/editor_drafts_dao.dart';

class DraftsRepository {
  DraftsRepository(this._dao);
  final EditorDraftsDao _dao;
  Future<void> save({required String repo, required String branch, required String path, required String content, String? baseSha}) =>
    _dao.upsert(repoFullName: repo, branch: branch, path: path, content: content, baseSha: baseSha);
  Future<Map<String, Object?>?> get({required String repo, required String branch, required String path}) =>
    _dao.get(repoFullName: repo, branch: branch, path: path);
  Future<void> delete({required String repo, required String branch, required String path}) =>
    _dao.delete(repoFullName: repo, branch: branch, path: path);
}
