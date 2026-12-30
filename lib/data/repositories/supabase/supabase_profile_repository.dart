import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/logger/app_logger.dart';
import '../../../core/media/image_sanitizer.dart';
import '../../models/person.dart';
import '../profile_repository.dart';

class SupabaseProfileRepository implements ProfileRepository {
  SupabaseProfileRepository(this._client);

  final SupabaseClient _client;

  String get _uid => _client.auth.currentUser?.id ?? '';

  @override
  Future<Person?> getMyProfile() async {
    if (_uid.isEmpty) return null;
    final row = await _client
        .from('lf_profiles')
        .select()
        .eq('id', _uid)
        .maybeSingle();
    if (row == null) return null;
    return Person.fromMap(row);
  }

  @override
  Future<Person> upsertProfile(Person profile, {Uint8List? imageBytes}) async {
    final uid = _uid;
    if (uid.isEmpty) throw const AuthException('Sign in to save a profile');
    final previousPhoto = profile.photo;
    var updated = profile.copyWith(id: uid);
    String? uploadedPath;

    if (imageBytes != null) {
      final sanitized = ImageSanitizer.sanitizeToJpeg(imageBytes);
      final bucket = _client.storage.from('lf-portraits');
      uploadedPath = '$uid/avatar-${DateTime.now().microsecondsSinceEpoch}.jpg';
      await bucket.uploadBinary(
        uploadedPath,
        sanitized,
        fileOptions: const FileOptions(contentType: 'image/jpeg'),
      );
      // Store private storage path in DB instead of a public URL.
      updated = updated.copyWith(photo: uploadedPath);
    }

    // PostgREST upsert would also update id, which is intentionally read-only.
    final fields = updated.toMap()..remove('id');
    Future<bool> edit() async {
      final rows = await _client
          .from('lf_profiles')
          .update(fields)
          .eq('id', uid)
          .select('id');
      return rows.isNotEmpty;
    }

    if (!await edit()) {
      try {
        await _client.from('lf_profiles').insert({'id': uid, ...fields});
      } on PostgrestException catch (error) {
        // A second session may have created the profile in the meantime.
        if (error.code != '23505' || !await edit()) rethrow;
      }
    }

    // Delete old avatar file from private storage after DB update succeeds.
    if (uploadedPath != null) {
      final oldPath = _extractOwnedStoragePath(previousPhoto);
      if (oldPath != null && oldPath != uploadedPath) {
        try {
          await _client.storage.from('lf-portraits').remove([oldPath]);
        } catch (e, st) {
          AppLogger.warning('Failed to delete old portrait $oldPath', e, st);
        }
      }
    }

    return updated;
  }

  @override
  Future<void> updateApproximateLocation({
    required double latitude,
    required double longitude,
  }) async {
    await _client.rpc(
      'lf_update_approx_location',
      params: {'p_lat': latitude, 'p_lng': longitude},
    );
  }

  String? _extractOwnedStoragePath(String photo) {
    if (photo.isEmpty) return null;
    if (photo.startsWith('$_uid/')) return photo;
    const marker = '/lf-portraits/';
    final idx = photo.indexOf(marker);
    if (idx != -1) {
      final extracted = photo.substring(idx + marker.length).split('?').first;
      if (extracted.startsWith('$_uid/')) return extracted;
    }
    return null;
  }
}
