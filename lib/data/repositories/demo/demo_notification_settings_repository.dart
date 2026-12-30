import '../../models/notification_settings.dart';
import '../notification_settings_repository.dart';
import 'demo_local_storage.dart';

class DemoNotificationSettingsRepository
    implements NotificationSettingsRepository {
  DemoNotificationSettingsRepository(this._storage);

  final DemoLocalStorage _storage;

  @override
  Future<NotificationSettings> loadSettings() async {
    final raw = _storage.readAll()['notification_settings'];
    if (raw is Map<String, dynamic>) {
      return NotificationSettings.fromMap(raw);
    }
    return const NotificationSettings();
  }

  @override
  Future<void> saveSettings(NotificationSettings settings) async {
    await _storage.update((data) {
      data['notification_settings'] = settings.toMap();
    });
  }

  @override
  Future<void> registerDeviceToken({
    required String token,
    required String platform,
  }) async {}

  @override
  Future<void> unregisterDeviceToken(String token) async {}
}
