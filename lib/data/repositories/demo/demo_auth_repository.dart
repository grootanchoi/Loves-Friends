import '../auth_repository.dart';

class DemoAuthRepository implements AuthRepository {
  const DemoAuthRepository();

  @override
  String get currentUserId => 'me';

  @override
  String? get authenticatedUserId => 'me';

  @override
  Stream<String?> authUserIdChanges() => Stream<String?>.value('me');

  @override
  Stream<bool> passwordRecoveryEvents() => const Stream<bool>.empty();

  @override
  bool get requiresAuthentication => false;

  @override
  bool get canSignOut => false;

  @override
  Future<AuthSignUpResult> signUp({
    required String email,
    required String password,
  }) async => const AuthSignUpResult(requiresEmailConfirmation: false);

  @override
  Future<void> signIn({
    required String email,
    required String password,
  }) async {}

  @override
  Future<void> signInWithGoogle() async {}

  @override
  Future<void> signInWithApple() async {}

  @override
  Future<void> resetPasswordForEmail(String email) async {}

  @override
  Future<void> updatePassword(String newPassword) async {}

  @override
  Future<void> signOut() async {}
}
