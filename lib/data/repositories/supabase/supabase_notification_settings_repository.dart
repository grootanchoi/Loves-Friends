import 'package:supabase_flutter/supabase_flutter.dart';

import '../../models/notification_settings.dart';
import '../notification_settings_repository.dart';

class SupabaseNotificationSettingsRepository
    implements NotificationSettingsRepository {
  SupabaseNotificationSettingsRepository(this._client);

  final SupabaseClient _client;

  String get _uid => _client.auth.currentUser?.id ?? '';

  @override
  Future<NotificationSettings> loadSettings() async {
    if (_uid.isEmpty) return const NotificationSettings();
    final row = await _client
        .from('lf_notification_settings')
        .select('notify_matches,notify_messages,hide_message_preview')
        .eq('user_id', _uid)
        .maybeSingle();
    if (row == null) return const NotificationSettings();
    return NotificationSettings.fromMap(row);
  }

  @override
  Future<void> saveSettings(NotificationSettings settings) async {
    if (_uid.isEmpty) return;
    await _client.from('lf_notification_settings').upsert({
      'user_id': _uid,
      ...settings.toMap(),
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    });
  }

  @override
  Future<void> registerDeviceToken({
    required String token,
    required String platform,
  }) async {
    if (_uid.isEmpty || token.trim().isEmpty) return;
    await _client.from('lf_devices').upsert({
      'user_id': _uid,
      'token': token.trim(),
      'platform': platform,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    });
  }

  @override
  Future<void> unregisterDeviceToken(String token) async {
    if (_uid.isEmpty || token.trim().isEmpty) return;
    await _client
        .from('lf_devices')
        .delete()
        .eq('user_id', _uid)
        .eq('token', token.trim());
  }
}
