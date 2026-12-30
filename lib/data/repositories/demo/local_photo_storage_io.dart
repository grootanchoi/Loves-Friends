import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

import '../../../../core/logger/app_logger.dart';

Future<String?> savePhotoToLocalFile({
  required Uint8List bytes,
  required String extension,
  String? previousPhotoUri,
}) async {
  try {
    final dir = await getApplicationDocumentsDirectory();
    final photosDir = Directory('${dir.path}${Platform.pathSeparator}demo_photos');
    if (!await photosDir.exists()) {
      await photosDir.create(recursive: true);
    }
    final filename = 'avatar_${DateTime.now().microsecondsSinceEpoch}.$extension';
    final file = File('${photosDir.path}${Platform.pathSeparator}$filename');
    await file.writeAsBytes(bytes, flush: true);

    if (previousPhotoUri != null && previousPhotoUri.startsWith('file://')) {
      final oldFile = File(previousPhotoUri.substring('file://'.length));
      if (await oldFile.exists()) {
        await oldFile.delete();
      }
    }
    return 'file://${file.path}';
  } catch (e, st) {
    AppLogger.warning('Fallback to base64 because local file save failed', e, st);
    return null;
  }
}
