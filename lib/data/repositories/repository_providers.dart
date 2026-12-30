import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/config/app_config.dart';
import '../../core/media/signed_url_service.dart';
import 'auth_repository.dart';
import 'bookmark_repository.dart';
import 'chat_repository.dart';
import 'demo/demo_auth_repository.dart';
import 'demo/demo_bookmark_repository.dart';
import 'demo/demo_chat_repository.dart';
import 'demo/demo_discovery_repository.dart';
import 'demo/demo_local_storage.dart';
import 'demo/demo_match_repository.dart';
import 'demo/demo_notification_settings_repository.dart';
import 'demo/demo_profile_repository.dart';
import 'demo/demo_safety_repository.dart';
import 'discovery_repository.dart';
import 'match_repository.dart';
import 'notification_settings_repository.dart';
import 'profile_repository.dart';
import 'safety_repository.dart';
import 'supabase/supabase_auth_repository.dart';
import 'supabase/supabase_bookmark_repository.dart';
import 'supabase/supabase_chat_repository.dart';
import 'supabase/supabase_discovery_repository.dart';
import 'supabase/supabase_match_repository.dart';
import 'supabase/supabase_notification_settings_repository.dart';
import 'supabase/supabase_profile_repository.dart';
import 'supabase/supabase_safety_repository.dart';

final appConfigProvider = Provider<AppConfig>(
  (ref) => AppConfig.fromEnvironment(),
);

final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError(
    'sharedPreferencesProvider must be overridden',
  ),
);

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => throw UnimplementedError('authRepositoryProvider must be overridden'),
);

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) =>
      throw UnimplementedError('profileRepositoryProvider must be overridden'),
);

final discoveryRepositoryProvider = Provider<DiscoveryRepository>(
  (ref) => throw UnimplementedError(
    'discoveryRepositoryProvider must be overridden',
  ),
);

final matchRepositoryProvider = Provider<MatchRepository>(
  (ref) =>
      throw UnimplementedError('matchRepositoryProvider must be overridden'),
);

final chatRepositoryProvider = Provider<ChatRepository>(
  (ref) => throw UnimplementedError('chatRepositoryProvider must be overridden'),
);

final bookmarkRepositoryProvider = Provider<BookmarkRepository>(
  (ref) =>
      throw UnimplementedError('bookmarkRepositoryProvider must be overridden'),
);

final safetyRepositoryProvider = Provider<SafetyRepository>(
  (ref) =>
      throw UnimplementedError('safetyRepositoryProvider must be overridden'),
);

final notificationSettingsRepositoryProvider =
    Provider<NotificationSettingsRepository>(
      (ref) => throw UnimplementedError(
        'notificationSettingsRepositoryProvider must be overridden',
      ),
    );

final authUserIdProvider = StreamProvider<String?>((ref) {
  final repo = ref.watch(authRepositoryProvider);
  return repo.authUserIdChanges();
});

final passwordRecoveryActiveProvider = StateProvider<bool>((ref) => false);

/// Điểm duy nhất chọn chế độ demo (offline) hoặc Supabase (online).
List<Override> buildRepositoryOverrides({
  required SharedPreferences prefs,
  SupabaseClient? supabaseClient,
  AppConfig? config,
}) {
  final effectiveConfig = config ?? AppConfig.fromEnvironment();
  if (supabaseClient != null) {
    return [
      appConfigProvider.overrideWithValue(effectiveConfig),
      sharedPreferencesProvider.overrideWithValue(prefs),
      signedUrlServiceProvider.overrideWithValue(
        SignedUrlService(supabaseClient),
      ),
      authRepositoryProvider.overrideWithValue(
        SupabaseAuthRepository(supabaseClient, effectiveConfig),
      ),
      profileRepositoryProvider.overrideWithValue(
        SupabaseProfileRepository(supabaseClient),
      ),
      discoveryRepositoryProvider.overrideWithValue(
        SupabaseDiscoveryRepository(supabaseClient),
      ),
      matchRepositoryProvider.overrideWithValue(
        SupabaseMatchRepository(supabaseClient),
      ),
      chatRepositoryProvider.overrideWithValue(
        SupabaseChatRepository(supabaseClient),
      ),
      bookmarkRepositoryProvider.overrideWithValue(
        SupabaseBookmarkRepository(supabaseClient),
      ),
      safetyRepositoryProvider.overrideWithValue(
        SupabaseSafetyRepository(supabaseClient),
      ),
      notificationSettingsRepositoryProvider.overrideWithValue(
        SupabaseNotificationSettingsRepository(supabaseClient),
      ),
    ];
  }

  final demoStorage = DemoLocalStorage(prefs);
  return [
    appConfigProvider.overrideWithValue(effectiveConfig),
    sharedPreferencesProvider.overrideWithValue(prefs),
    signedUrlServiceProvider.overrideWithValue(SignedUrlService()),
    authRepositoryProvider.overrideWithValue(const DemoAuthRepository()),
    profileRepositoryProvider.overrideWithValue(
      DemoProfileRepository(demoStorage),
    ),
    discoveryRepositoryProvider.overrideWithValue(
      DemoDiscoveryRepository(demoStorage),
    ),
    matchRepositoryProvider.overrideWithValue(DemoMatchRepository(demoStorage)),
    chatRepositoryProvider.overrideWithValue(DemoChatRepository(demoStorage)),
    bookmarkRepositoryProvider.overrideWithValue(
      DemoBookmarkRepository(demoStorage),
    ),
    safetyRepositoryProvider.overrideWithValue(
      DemoSafetyRepository(demoStorage),
    ),
    notificationSettingsRepositoryProvider.overrideWithValue(
      DemoNotificationSettingsRepository(demoStorage),
    ),
  ];
}
