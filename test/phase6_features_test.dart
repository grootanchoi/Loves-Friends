import 'package:flutter_test/flutter_test.dart';
import 'package:love_and_friend/core/constants/vietnam_provinces.dart';
import 'package:love_and_friend/core/utils/activity_status.dart';
import 'package:love_and_friend/data/models/demo_data.dart';
import 'package:love_and_friend/data/models/discovery_filters.dart';
import 'package:love_and_friend/data/models/notification_settings.dart';
import 'package:love_and_friend/data/repositories/demo/demo_local_storage.dart';
import 'package:love_and_friend/data/repositories/demo/demo_notification_settings_repository.dart';
import 'package:love_and_friend/features/discovery/application/discovery_filters_logic.dart';
import 'package:love_and_friend/l10n/app_localizations_vi.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('vietnamProvinces contains 63 unique provinces including major cities', () {
    expect(vietnamProvinces.length, 63);
    expect(vietnamProvinces.toSet().length, 63);
    expect(vietnamProvinces, containsAll(['TP. Hồ Chí Minh', 'Hà Nội', 'Đà Nẵng']));
  });

  test('formatLastActive formats online, minutes, hours, and days', () {
    final l10n = AppLocalizationsVi();
    final now = DateTime(2026, 6, 15, 12, 0);

    expect(formatLastActive(l10n, null, now), isNull);

    final online = formatLastActive(
      l10n,
      now.subtract(const Duration(minutes: 2)),
      now,
    )!;
    expect(online.isOnline, isTrue);
    expect(online.label, 'Đang hoạt động');

    final mins = formatLastActive(
      l10n,
      now.subtract(const Duration(minutes: 15)),
      now,
    )!;
    expect(mins.isOnline, isFalse);
    expect(mins.label, 'Hoạt động 15 phút trước');

    final hours = formatLastActive(
      l10n,
      now.subtract(const Duration(hours: 3)),
      now,
    )!;
    expect(hours.label, 'Hoạt động 3 giờ trước');

    final days = formatLastActive(
      l10n,
      now.subtract(const Duration(days: 2)),
      now,
    )!;
    expect(days.label, 'Hoạt động 2 ngày trước');
  });

  test('DiscoveryFilters defaults to 18-100 and filters by maxDistanceKm', () {
    const defaults = DiscoveryFilters();
    expect(defaults.minAge, 18);
    expect(defaults.maxAge, 100);
    expect(defaults.maxDistanceKm, isNull);

    final nearby = filterCandidates(
      profiles: demoPeople,
      decisions: const {},
      matched: const {},
      filters: const DiscoveryFilters(maxDistanceKm: 5),
      me: demoMe,
    );
    expect(nearby.every((p) => p.km == null || p.km! <= 5), isTrue);
    expect(nearby.any((p) => p.id == 'leo'), isFalse); // leo is 12 km
  });

  test('DemoNotificationSettingsRepository persists preferences', () async {
    SharedPreferences.setMockInitialValues({});
    final storage = DemoLocalStorage(await SharedPreferences.getInstance());
    final repo = DemoNotificationSettingsRepository(storage);

    expect(await repo.loadSettings(), const NotificationSettings());

    const updated = NotificationSettings(
      notifyMatches: false,
      notifyMessages: true,
      hideMessagePreview: false,
    );
    await repo.saveSettings(updated);
    expect(await repo.loadSettings(), updated);
  });
}
