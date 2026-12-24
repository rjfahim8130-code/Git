import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class FileStore {
  FileStore._();

  static Future<Directory> _ensure(Directory dir, String sub) async {
    final d = Directory(p.join(dir.path, sub));
    if (!await d.exists()) await d.create(recursive: true);
    return d;
  }

  static Future<File> saveLog({
    required String repoFullName, required int runId,
    required List<int> bytes, String ext = 'log',
  }) async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = await _ensure(docs, 'gito/logs');
    final repoSlug = repoFullName.replaceAll('/', '_');
    final file = File(p.join(dir.path, '${repoSlug}_$runId.$ext'));
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }

  static Future<File> saveArtifact({
    required String repoFullName, required String artifactName,
    required List<int> bytes,
  }) async {
    Directory dir;
    try {
      final dl = await getDownloadsDirectory();
      if (dl != null) { dir = await _ensure(dl, 'gito'); }
      else {
        final docs = await getApplicationDocumentsDirectory();
        dir = await _ensure(docs, 'gito/artifacts');
      }
    } catch (_) {
      final docs = await getApplicationDocumentsDirectory();
      dir = await _ensure(docs, 'gito/artifacts');
    }
    final repoSlug = repoFullName.replaceAll('/', '_');
    final safeName = artifactName.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
    final file = File(p.join(dir.path, '${repoSlug}_$safeName.zip'));
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }
}
