import 'dart:io';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Compresses visit attachment images into the app documents directory.
///
/// Returns the destination file path for storage in `visit_attachments.file_path`.
class VisitAttachmentStore {
  VisitAttachmentStore({this.documentsDirectory, this.quality = 70});

  /// Optional override for tests; when null, uses [getApplicationDocumentsDirectory].
  final Directory? documentsDirectory;
  final int quality;

  Future<Directory> _attachmentsDir() async {
    final docs = documentsDirectory ?? await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(docs.path, 'visit_attachments'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  /// Compresses [sourcePath] and saves under `visit_attachments/`.
  /// Returns the absolute path of the saved file.
  Future<String> saveCompressedImage(String sourcePath) async {
    final source = File(sourcePath);
    if (!await source.exists()) {
      throw ArgumentError.value(sourcePath, 'sourcePath', 'file does not exist');
    }

    final dir = await _attachmentsDir();
    final stamp = DateTime.now().toUtc().millisecondsSinceEpoch;
    final base = p.basenameWithoutExtension(sourcePath);
    final targetPath = p.join(dir.path, '${stamp}_$base.jpg');

    final result = await FlutterImageCompress.compressAndGetFile(
      source.absolute.path,
      targetPath,
      quality: quality,
      format: CompressFormat.jpeg,
    );
    if (result == null) {
      throw StateError('فشل ضغط صورة المرفق');
    }
    return result.path;
  }
}
