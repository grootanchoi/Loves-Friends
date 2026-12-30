import 'dart:typed_data';

import 'package:image/image.dart' as img;

import '../logger/app_logger.dart';

class ImageSanitizer {
  const ImageSanitizer._();

  /// Nén/resize ảnh về tối đa [maxWidth]x[maxHeight] và xuất JPEG sạch
  /// để loại bỏ hoàn toàn siêu dữ liệu EXIF/GPS trước khi tải lên.
  static Uint8List sanitizeToJpeg(
    Uint8List rawBytes, {
    int maxWidth = 800,
    int maxHeight = 1000,
    int quality = 82,
  }) {
    try {
      final decoded = img.decodeImage(rawBytes);
      if (decoded == null) return rawBytes;

      final oriented = img.bakeOrientation(decoded);
      final resized =
          (oriented.width > maxWidth || oriented.height > maxHeight)
          ? img.copyResize(
              oriented,
              width: oriented.width >= oriented.height ? maxWidth : null,
              height: oriented.height > oriented.width ? maxHeight : null,
              interpolation: img.Interpolation.linear,
            )
          : oriented;

      // Xóa EXIF/GPS trước khi mã hóa lại JPEG.
      resized.exif.clear();
      return Uint8List.fromList(img.encodeJpg(resized, quality: quality));
    } catch (e, st) {
      AppLogger.warning('Image sanitization failed; using original bytes', e, st);
      return rawBytes;
    }
  }
}
