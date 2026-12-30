import 'package:flutter/foundation.dart';

class AppConfig {
  const AppConfig({
    required this.supabaseUrl,
    required this.supabasePublishableKey,
    this.authRedirectUrl = defaultAuthRedirectUrl,
    this.enableGoogleSignIn = false,
    this.enableAppleSignIn = false,
    this.sentryDsn = '',
    this.appEnv = 'dev',
    this.demoMode = false,
  });

  static const String defaultAuthRedirectUrl =
      'vn.loveandfriend://login-callback';

  factory AppConfig.fromEnvironment() => const AppConfig(
    supabaseUrl: String.fromEnvironment('SUPABASE_URL'),
    supabasePublishableKey: String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY'),
    authRedirectUrl: String.fromEnvironment(
      'AUTH_REDIRECT_URL',
      defaultValue: defaultAuthRedirectUrl,
    ),
    enableGoogleSignIn: bool.fromEnvironment('ENABLE_GOOGLE_SIGN_IN'),
    enableAppleSignIn: bool.fromEnvironment('ENABLE_APPLE_SIGN_IN'),
    sentryDsn: String.fromEnvironment('SENTRY_DSN'),
    appEnv: String.fromEnvironment('APP_ENV', defaultValue: 'dev'),
    demoMode: bool.fromEnvironment('DEMO_MODE'),
  );

  final String supabaseUrl;
  final String supabasePublishableKey;
  final String authRedirectUrl;
  final bool enableGoogleSignIn;
  final bool enableAppleSignIn;
  final String sentryDsn;
  final String appEnv;
  final bool demoMode;

  bool get hasSupabaseConfig =>
      supabaseUrl.isNotEmpty && supabasePublishableKey.isNotEmpty;

  bool get hasSentryConfig => sentryDsn.isNotEmpty;

  /// Trên Web dùng origin hiện tại; trên Mobile dùng custom scheme / App Link.
  String? get effectiveRedirectUrl => kIsWeb ? null : authRedirectUrl;
}
