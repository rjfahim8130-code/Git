enum FileChangeStatus { isNew, modified, unchanged, conflict, skipped }

class ClassifiedFile {
  final String path; final FileChangeStatus status;
  final String? localSha; final String? remoteSha; final int size;
  const ClassifiedFile({required this.path, required this.status, this.localSha, this.remoteSha, this.size = 0});
}

class UploadPlan {
  final List<ClassifiedFile> files;
  final String baseTreeSha; final String baseCommitSha;
  const UploadPlan({required this.files, required this.baseTreeSha, required this.baseCommitSha});
  List<ClassifiedFile> get toUpload => files.where((f) => f.status == FileChangeStatus.isNew || f.status == FileChangeStatus.modified).toList();
}

class UploadResult {
  final String commitSha; final int fileCount;
  const UploadResult({required this.commitSha, required this.fileCount});
}
