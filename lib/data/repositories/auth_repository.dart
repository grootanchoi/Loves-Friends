class AuthSignUpResult {
  const AuthSignUpResult({required this.requiresEmailConfirmation});

  final bool requiresEmailConfirmation;
}

enum AuthErrorCode {
  invalidCredentials,
  emailNotConfirmed,
  userAlreadyExists,
  weakPassword,
  rateLimited,
  unknown,
}

class AuthFailure implements Exception {
  const AuthFailure(this.code, [this.rawMessage = '']);

  final AuthErrorCode code;
  final String rawMessage;

  @override
  String toString() => 'AuthFailure(${code.name}: $rawMessage)';
}

abstract class AuthRepository {
  String get currentUserId;
  String? get authenticatedUserId;
  Stream<String?> authUserIdChanges();
  Stream<bool> passwordRecoveryEvents();
  bool get requiresAuthentication;
  bool get canSignOut;

  Future<AuthSignUpResult> signUp({
    required String email,
    required String password,
  });

  Future<void> signIn({required String email, required String password});

  Future<void> signInWithGoogle();
  Future<void> signInWithApple();
  Future<void> resetPasswordForEmail(String email);
  Future<void> updatePassword(String newPassword);

  Future<void> signOut();
}
