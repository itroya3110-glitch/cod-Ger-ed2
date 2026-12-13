import 'auth_user.dart';

/// Contrato abstracto de autenticación para desacoplar Supabase de la UI.
abstract interface class AuthRepository {
  Future<AuthUser?> currentUser();

  Future<AuthUser> signInWithEmail({
    required String email,
    required String password,
  });

  Future<AuthUser> signUpWithEmail({
    required String fullName,
    required String email,
    required String password,
  });

  Future<AuthUser> signInWithGoogle();

  Future<void> signOut();
}
