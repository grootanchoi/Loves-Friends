import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:love_and_friend/core/media/image_sanitizer.dart';
import 'package:love_and_friend/core/media/signed_url_service.dart';

void main() {
  group('ImageSanitizer', () {
    test('resizes large images and strips EXIF/GPS metadata', () {
      final original = img.Image(width: 1600, height: 1200);
      original.exif.gpsIfd.gpsLatitude = 10.762622;
      original.exif.gpsIfd.gpsLongitude = 106.660172;
      final rawJpg = Uint8List.fromList(img.encodeJpg(original, quality: 90));

      final sanitizedBytes = ImageSanitizer.sanitizeToJpeg(
        rawJpg,
        maxWidth: 800,
        maxHeight: 1000,
      );
      final decoded = img.decodeImage(sanitizedBytes);

      expect(decoded, isNotNull);
      expect(decoded!.width, lessThanOrEqualTo(800));
      expect(decoded.height, lessThanOrEqualTo(1000));
      expect(decoded.exif.gpsIfd.gpsLatitude, isNull);
      expect(decoded.exif.gpsIfd.gpsLongitude, isNull);
    });
  });

  group('SignedUrlService', () {
    test('classifies storage paths vs assets/urls/data/file URIs', () {
      final service = SignedUrlService();
      expect(service.isStoragePath('uid-123/avatar-1.jpg'), isTrue);
      expect(service.isStoragePath('assets/photos/1382731.jpg'), isFalse);
      expect(service.isStoragePath('https://example.com/a.jpg'), isFalse);
      expect(service.isStoragePath('file:///tmp/a.jpg'), isFalse);
      expect(service.isStoragePath('data:image/jpeg;base64,abc'), isFalse);
      expect(service.isStoragePath(''), isFalse);
    });
  });
}
