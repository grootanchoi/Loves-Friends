import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/logger/app_logger.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/brand.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/repository_providers.dart';
import '../../../l10n/app_localizations.dart';
import '../../safety/presentation/legal_document_page.dart';
import '../application/auth_validators.dart';
import 'auth_error_l10n.dart';
import 'forgot_password_page.dart';

class AuthPage extends ConsumerStatefulWidget {
  const AuthPage({super.key});

  @override
  ConsumerState<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends ConsumerState<AuthPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _signup = false;
  bool _acceptedLegal = false;
  bool _obscurePassword = true;
  bool _busy = false;
  String? _notice;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    if (!AuthValidators.isValidEmail(_email.text) ||
        !AuthValidators.isValidPassword(_password.text)) {
      setState(() => _notice = l10n.authInvalidCredentials);
      return;
    }
    if (_signup && !_acceptedLegal) {
      setState(() => _notice = l10n.authMustAcceptLegal);
      return;
    }
    setState(() {
      _busy = true;
      _notice = null;
    });
    final authRepo = ref.read(authRepositoryProvider);
    try {
      if (_signup) {
        final result = await authRepo.signUp(
          email: _email.text.trim(),
          password: _password.text,
        );
        if (mounted && result.requiresEmailConfirmation) {
          setState(() {
            _signup = false;
            _notice = l10n.authConfirmEmailNotice;
          });
        }
      } else {
        await authRepo.signIn(
          email: _email.text.trim(),
          password: _password.text,
        );
      }
    } on AuthFailure catch (e) {
      if (mounted) setState(() => _notice = localizeAuthFailure(l10n, e));
    } catch (e, st) {
      AppLogger.error('Unexpected auth failure', error: e, stackTrace: st);
      if (mounted) setState(() => _notice = l10n.authConnectionError);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _oauthSignIn(Future<void> Function() action) async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _notice = null;
    });
    try {
      await action();
    } on AuthFailure catch (e) {
      if (mounted) setState(() => _notice = localizeAuthFailure(l10n, e));
    } catch (e, st) {
      AppLogger.error('OAuth signIn failed', error: e, stackTrace: st);
      if (mounted) setState(() => _notice = l10n.authConnectionError);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final config = ref.watch(appConfigProvider);
    final showGoogle = config.enableGoogleSignIn;
    // Apple Guideline 4.8: trên iOS nếu có Google Sign-In phải có Sign in with Apple.
    final showApple =
        config.enableAppleSignIn ||
        (showGoogle && !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS);
    final showSocial = showGoogle || showApple;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Align(child: Brand()),
                  const SizedBox(height: 38),
                  Text(
                    _signup ? l10n.authCreateAccount : l10n.authWelcomeBack,
                    style: serif(31),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(labelText: l10n.authEmailLabel),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _password,
                    obscureText: _obscurePassword,
                    decoration: InputDecoration(
                      labelText: l10n.authPasswordLabel,
                      suffixIcon: IconButton(
                        onPressed: () => setState(
                          () => _obscurePassword = !_obscurePassword,
                        ),
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                      ),
                    ),
                  ),
                  if (!_signup)
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: _busy
                            ? null
                            : () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ForgotPasswordPage(
                                    initialEmail: _email.text.trim(),
                                  ),
                                ),
                              ),
                        child: Text(l10n.authForgotPassword),
                      ),
                    ),
                  if (_signup) ...[
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Checkbox(
                          value: _acceptedLegal,
                          onChanged: _busy
                              ? null
                              : (v) =>
                                    setState(() => _acceptedLegal = v ?? false),
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 10),
                            child: Wrap(
                              children: [
                                Text(
                                  l10n.authAcceptLegalPrefix,
                                  style: const TextStyle(fontSize: 13),
                                ),
                                GestureDetector(
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const LegalDocumentPage(
                                        type: LegalDocumentType
                                            .communityGuidelines,
                                      ),
                                    ),
                                  ),
                                  child: Text(
                                    l10n.communityGuidelinesTitle,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: rose,
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                ),
                                Text(
                                  l10n.authAcceptLegalAnd,
                                  style: const TextStyle(fontSize: 13),
                                ),
                                GestureDetector(
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const LegalDocumentPage(
                                        type: LegalDocumentType.termsAndPrivacy,
                                      ),
                                    ),
                                  ),
                                  child: Text(
                                    l10n.termsAndPrivacyTitle,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: rose,
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (_notice != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(_notice!),
                    ),
                  const SizedBox(height: 18),
                  FilledButton(
                    onPressed: _busy ? null : _submit,
                    child: Text(
                      _busy
                          ? l10n.authProcessing
                          : _signup
                          ? l10n.authCreateAccount
                          : l10n.authSignIn,
                    ),
                  ),
                  if (showSocial) ...[
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        const Expanded(child: Divider()),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            l10n.authOrContinueWith,
                            style: const TextStyle(color: muted, fontSize: 12),
                          ),
                        ),
                        const Expanded(child: Divider()),
                      ],
                    ),
                    const SizedBox(height: 14),
                    if (showGoogle)
                      OutlinedButton.icon(
                        onPressed: _busy
                            ? null
                            : () => _oauthSignIn(
                                ref.read(authRepositoryProvider).signInWithGoogle,
                              ),
                        icon: const Icon(Icons.g_mobiledata_rounded, size: 22),
                        label: Text(l10n.authSignInGoogle),
                      ),
                    if (showGoogle && showApple) const SizedBox(height: 10),
                    if (showApple)
                      OutlinedButton.icon(
                        onPressed: _busy
                            ? null
                            : () => _oauthSignIn(
                                ref.read(authRepositoryProvider).signInWithApple,
                              ),
                        icon: const Icon(Icons.apple, size: 20),
                        label: Text(l10n.authSignInApple),
                      ),
                  ],
                  TextButton(
                    onPressed: _busy
                        ? null
                        : () => setState(() {
                            _signup = !_signup;
                            _notice = null;
                          }),
                    child: Text(
                      _signup
                          ? l10n.authHaveAccountSignIn
                          : l10n.authNoAccountSignUp,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
