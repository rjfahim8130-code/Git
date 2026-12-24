import 'dart:convert';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import '../../../core/github/models.dart';
import 'upload_models.dart';

class UploadClassifier {
  UploadClassifier._();

  static String gitBlobSha(Uint8List content) {
    final header = utf8.encode('blob ${content.length}\x00');
    final data = Uint8List(header.length + content.length);
    data.setAll(0, header); data.setAll(header.length, content);
    return sha1.convert(data).toString();
  }

  static Map<String, String> remoteBlobMap(List<GhTreeItem> tree) {
    final m = <String, String>{};
    for (final t in tree) {
      if (t.type == 'blob' && t.sha != null) m[t.path] = t.sha!;
    }
    return m;
  }

  static List<ClassifiedFile> classify({required List<PushFile> local, required Map<String, String> remote}) {
    return local.map((f) {
      final localSha = gitBlobSha(f.bytes);
      final remoteSha = remote[f.path];
      if (remoteSha == null) return ClassifiedFile(path: f.path, status: FileChangeStatus.isNew, localSha: localSha, size: f.bytes.length);
      if (remoteSha == localSha) return ClassifiedFile(path: f.path, status: FileChangeStatus.unchanged, localSha: localSha, remoteSha: remoteSha, size: f.bytes.length);
      return ClassifiedFile(path: f.path, status: FileChangeStatus.modified, localSha: localSha, remoteSha: remoteSha, size: f.bytes.length);
    }).toList();
  }
}
