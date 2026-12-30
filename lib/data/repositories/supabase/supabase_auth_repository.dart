import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/app_config.dart';
import '../../../core/logger/app_logger.dart';
import '../auth_repository.dart';

class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._client, this._config);

  final SupabaseClient _client;
  final AppConfig _config;

  @override
  String get currentUserId => _client.auth.currentUser?.id ?? '';

  @override
  String? get authenticatedUserId => _client.auth.currentUser?.id;

  @override
  Stream<String?> authUserIdChanges() =>
      _client.auth.onAuthStateChange.map((_) => _client.auth.currentUser?.id);

  @override
  Stream<bool> passwordRecoveryEvents() => _client.auth.onAuthStateChange
      .where((state) => state.event == AuthChangeEvent.passwordRecovery)
      .map((_) => true);

  @override
  bool get requiresAuthentication => true;

  @override
  bool get canSignOut => true;

  @override
  Future<AuthSignUpResult> signUp({
    required String email,
    required String password,
  }) async {
    try {
      final res = await _client.auth.signUp(
        email: email,
        password: password,
        emailRedirectTo: _config.effectiveRedirectUrl,
      );
      return AuthSignUpResult(requiresEmailConfirmation: res.session == null);
    } on AuthException catch (e, st) {
      AppLogger.warning('Supabase signUp failed', e, st);
      throw _mapAuthException(e);
    }
  }

  @override
  Future<void> signIn({required String email, required String password}) async {
    try {
      await _client.auth.signInWithPassword(email: email, password: password);
    } on AuthException catch (e, st) {
      AppLogger.warning('Supabase signIn failed', e, st);
      throw _mapAuthException(e);
    }
  }

  @override
  Future<void> signInWithGoogle() async {
    try {
      await _client.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: _config.effectiveRedirectUrl,
      );
    } on AuthException catch (e, st) {
      AppLogger.warning('Google OAuth signIn failed', e, st);
      throw _mapAuthException(e);
    }
  }

  @override
  Future<void> signInWithApple() async {
    try {
      await _client.auth.signInWithOAuth(
        OAuthProvider.apple,
        redirectTo: _config.effectiveRedirectUrl,
      );
    } on AuthException catch (e, st) {
      AppLogger.warning('Apple OAuth signIn failed', e, st);
      throw _mapAuthException(e);
    }
  }

  @override
  Future<void> resetPasswordForEmail(String email) async {
    try {
      await _client.auth.resetPasswordForEmail(
        email,
        redirectTo: _config.effectiveRedirectUrl,
      );
    } on AuthException catch (e, st) {
      AppLogger.warning('resetPasswordForEmail failed', e, st);
      throw _mapAuthException(e);
    }
  }

  @override
  Future<void> updatePassword(String newPassword) async {
    try {
      await _client.auth.updateUser(UserAttributes(password: newPassword));
    } on AuthException catch (e, st) {
      AppLogger.warning('updatePassword failed', e, st);
      throw _mapAuthException(e);
    }
  }

  @override
  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  AuthFailure _mapAuthException(AuthException e) {
    final msg = e.message.toLowerCase();
    if (msg.contains('invalid login') || msg.contains('invalid credentials')) {
      return AuthFailure(AuthErrorCode.invalidCredentials, e.message);
    }
    if (msg.contains('email not confirmed')) {
      return AuthFailure(AuthErrorCode.emailNotConfirmed, e.message);
    }
    if (msg.contains('already registered') || msg.contains('already exists')) {
      return AuthFailure(AuthErrorCode.userAlreadyExists, e.message);
    }
    if (msg.contains('password') &&
        (msg.contains('weak') || msg.contains('short') || msg.contains('6'))) {
      return AuthFailure(AuthErrorCode.weakPassword, e.message);
    }
    if (msg.contains('rate limit') ||
        msg.contains('too many') ||
        e.statusCode == '429') {
      return AuthFailure(AuthErrorCode.rateLimited, e.message);
    }
    return AuthFailure(AuthErrorCode.unknown, e.message);
  }
}
