import '../models/notification_settings.dart';

abstract class NotificationSettingsRepository {
  Future<NotificationSettings> loadSettings();
  Future<void> saveSettings(NotificationSettings settings);
  Future<void> registerDeviceToken({
    required String token,
    required String platform,
  });
  Future<void> unregisterDeviceToken(String token);
}
