import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/config/app_config.dart';
import 'core/logger/app_logger.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/repository_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    SystemUiOverlayStyle.dark.copyWith(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: white,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  final config = AppConfig.fromEnvironment();
  if (!config.hasSupabaseConfig && !config.demoMode) {
    throw StateError(
      'Supabase is not configured. Run with '
      '--dart-define-from-file=env/dev.json, or explicitly enable offline '
      'demo mode with --dart-define=DEMO_MODE=true.',
    );
  }

  SupabaseClient? db;
  if (config.hasSupabaseConfig) {
    await Supabase.initialize(
      url: config.supabaseUrl,
      publishableKey: config.supabasePublishableKey,
    );
    db = Supabase.instance.client;
  }

  final prefs = await SharedPreferences.getInstance();
  final app = ProviderScope(
    overrides: buildRepositoryOverrides(
      prefs: prefs,
      supabaseClient: db,
      config: config,
    ),
    child: const LoveFriendApp(),
  );

  if (config.hasSentryConfig) {
    await SentryFlutter.init(
      (options) {
        options.dsn = config.sentryDsn;
        options.environment = config.appEnv;
        options.tracesSampleRate = 0.2;
      },
      appRunner: () {
        AppLogger.registerErrorHook((message, error, stackTrace, {context}) {
          Sentry.captureException(
            error,
            stackTrace: stackTrace,
            withScope: (scope) {
              scope.setTag('log_message', message);
              if (context != null) {
                for (final entry in context.entries) {
                  scope.setContexts(entry.key, entry.value);
                }
              }
            },
          );
        });
        runApp(app);
      },
    );
  } else {
    runApp(app);
  }
}
