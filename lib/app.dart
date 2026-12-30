import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/theme/app_theme.dart';
import 'data/repositories/repository_providers.dart';
import 'features/auth/presentation/auth_page.dart';
import 'features/auth/presentation/reset_password_page.dart';
import 'features/home/presentation/home_shell.dart';
import 'l10n/app_localizations.dart';

class LoveFriendApp extends ConsumerStatefulWidget {
  const LoveFriendApp({super.key, this.locale = const Locale('vi')});

  final Locale locale;

  @override
  ConsumerState<LoveFriendApp> createState() => _LoveFriendAppState();
}

class _LoveFriendAppState extends ConsumerState<LoveFriendApp> {
  StreamSubscription<bool>? _recoverySub;

  @override
  void initState() {
    super.initState();
    _recoverySub = ref
        .read(authRepositoryProvider)
        .passwordRecoveryEvents()
        .listen((_) {
          if (mounted) {
            ref.read(passwordRecoveryActiveProvider.notifier).state = true;
          }
        });
  }

  @override
  void dispose() {
    _recoverySub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authRepo = ref.watch(authRepositoryProvider);
    final isRecovering = ref.watch(passwordRecoveryActiveProvider);

    Widget home;
    if (isRecovering) {
      home = const ResetPasswordPage();
    } else if (!authRepo.requiresAuthentication) {
      home = const HomeShell();
    } else {
      final authAsync = ref.watch(authUserIdProvider);
      final userId = authAsync.valueOrNull ?? authRepo.authenticatedUserId;
      home = userId == null
          ? const AuthPage()
          : HomeShell(key: ValueKey(userId));
    }

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      locale: widget.locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: appTheme(),
      home: home,
    );
  }
}
