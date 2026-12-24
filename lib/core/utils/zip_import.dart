import 'dart:typed_data';
import 'package:archive/archive.dart';
import 'path_utils.dart';

class ZipImportLimits {
  static const maxCompressedBytes = 50 * 1024 * 1024;
  static const maxUncompressedBytes = 150 * 1024 * 1024;
  static const maxEntries = 5000;
  static const maxFileBytes = 20 * 1024 * 1024;
}

class ImportedFile {
  final String path;
  final Uint8List bytes;
  const ImportedFile({required this.path, required this.bytes});
}

class ZipImporter {
  ZipImporter._();

  static List<ImportedFile> import(Uint8List zipBytes) {
    if (zipBytes.length > ZipImportLimits.maxCompressedBytes) {
      throw Exception('ZIP too large (max 50 MB compressed)');
    }
    final archive = ZipDecoder().decodeBytes(zipBytes, verify: true);
    if (archive.length > ZipImportLimits.maxEntries) {
      throw Exception('Too many entries in ZIP (max 5000)');
    }
    var totalUncompressed = 0;
    final files = <ImportedFile>[];
    final paths = <String>[];

    // Detect common root folder
    String? commonRoot;
    final topLevels = <String>{};
    for (final f in archive) {
      if (!f.isFile) continue;
      final parts = f.name.replaceAll('\\', '/').split('/');
      if (parts.isNotEmpty && parts.first.isNotEmpty) topLevels.add(parts.first);
    }
    if (topLevels.length == 1) commonRoot = topLevels.first;

    for (final f in archive) {
      if (!f.isFile) continue;
      var name = f.name.replaceAll('\\', '/');
      // strip junk
      if (name.startsWith('__MACOSX/') || name.contains('/.DS_Store') || name.endsWith('.DS_Store')) continue;
      if (commonRoot != null && name.startsWith('$commonRoot/')) {
        name = name.substring(commonRoot.length + 1);
      }
      if (name.isEmpty) continue;
      final path = PathUtils.tryNormalize(name);
      if (path == null) continue;
      final content = f.content as List<int>;
      if (content.length > ZipImportLimits.maxFileBytes) {
        throw Exception('File too large in ZIP: $path (max 20 MB)');
      }
      totalUncompressed += content.length;
      if (totalUncompressed > ZipImportLimits.maxUncompressedBytes) {
        throw Exception('Uncompressed ZIP too large (max 150 MB)');
      }
      paths.add(path);
      files.add(ImportedFile(path: path, bytes: Uint8List.fromList(content)));
    }

    final collision = PathUtils.findCaseCollision(paths);
    if (collision != null) {
      throw Exception('Case-only path collision: ${collision.$1} vs ${collision.$2}');
    }
    return files;
  }
}
