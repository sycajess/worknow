import '../models/auth_user.dart';
import '../models/user_profile.dart';

abstract class AuthRepository {
  Stream<AuthUser?> authStateChanges();

  AuthUser? getCurrentUser();

  Future<AuthUser> signIn({
    required String email,
    required String password,
  });

  Future<AuthUser> signUp({
    required String email,
    required String password,
    String? displayName,
  });

  Future<AuthUser> signInWithGoogle();

  Future<void> signOut();

  Future<void> upsertUserProfile(UserProfile profile);

  Future<UserProfile?> getUserProfile(String uid);
}

