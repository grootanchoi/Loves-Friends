import 'dart:convert';
import 'dart:typed_data';

import '../../models/demo_data.dart';
import '../../models/person.dart';
import '../profile_repository.dart';
import 'demo_local_storage.dart';
import 'local_photo_storage_stub.dart'
    if (dart.library.io) 'local_photo_storage_io.dart'
    as local_photo;

class DemoProfileRepository implements ProfileRepository {
  DemoProfileRepository(this._storage);

  final DemoLocalStorage _storage;

  @override
  Future<Person?> getMyProfile() async {
    final data = _storage.readAll();
    final rawMe = data['me'];
    if (rawMe is Map<String, dynamic>) {
      return Person.fromMap(rawMe);
    }
    return demoMe;
  }

  @override
  Future<Person> upsertProfile(Person profile, {Uint8List? imageBytes}) async {
    var updated = profile;
    if (imageBytes != null) {
      final extension = _detectImageExtension(imageBytes);
      final fileUri = await local_photo.savePhotoToLocalFile(
        bytes: imageBytes,
        extension: extension,
        previousPhotoUri: profile.photo,
      );
      if (fileUri != null) {
        updated = profile.copyWith(photo: fileUri);
      } else {
        final mime = extension == 'jpg' ? 'image/jpeg' : 'image/$extension';
        updated = profile.copyWith(
          photo: 'data:$mime;base64,${base64Encode(imageBytes)}',
        );
      }
    }
    await _storage.update((data) {
      data['me'] = updated.toMap();
    });
    return updated;
  }

  @override
  Future<void> updateApproximateLocation({
    required double latitude,
    required double longitude,
  }) async {}

  String _detectImageExtension(Uint8List image) {
    if (image.length > 3 && image[0] == 0x89) return 'png';
    if (image.length > 12 &&
        ascii.decode(image.sublist(8, 12), allowInvalid: true) == 'WEBP') {
      return 'webp';
    }
    return 'jpg';
  }
}
