import 'dart:typed_data';

import '../models/person.dart';

abstract class ProfileRepository {
  Future<Person?> getMyProfile();
  Future<Person> upsertProfile(Person profile, {Uint8List? imageBytes});
  Future<void> updateApproximateLocation({
    required double latitude,
    required double longitude,
  });
}
