import '../models/auth_user.dart';

abstract class AuthService {
  Stream<AuthUser?> authStateChanges();

  Future<AuthUser> signInWithEmailPassword({
    required String email,
    required String password,
  });

  Future<AuthUser> signUpWithEmailPassword({
    required String email,
    required String password,
    String? displayName,
  });

  Future<AuthUser> signInWithGoogle();

  Future<void> signOut();

  AuthUser? getCurrentUser();
}

