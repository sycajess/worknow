import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/routing/user_role_session_cache.dart';
import '../../domain/models/auth_user.dart';
import '../../domain/models/user_profile.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/services/auth_service.dart';
import '../mappers/user_profile_mapper.dart';

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository({
    required AuthService authService,
    required FirebaseFirestore firestore,
  })  : _authService = authService,
        _firestore = firestore;

  final AuthService _authService;
  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _profilesCollection =>
      _firestore.collection('users');

  @override
  Stream<AuthUser?> authStateChanges() => _authService.authStateChanges();

  @override
  AuthUser? getCurrentUser() => _authService.getCurrentUser();

  @override
  Future<AuthUser> signIn({
    required String email,
    required String password,
  }) {
    return _authService.signInWithEmailPassword(
      email: email,
      password: password,
    );
  }

  @override
  Future<AuthUser> signUp({
    required String email,
    required String password,
    String? displayName,
  }) {
    return _authService.signUpWithEmailPassword(
      email: email,
      password: password,
      displayName: displayName,
    );
  }

  @override
  Future<AuthUser> signInWithGoogle() {
    return _authService.signInWithGoogle();
  }

  @override
  Future<void> signOut() => _authService.signOut();

  @override
  Future<void> upsertUserProfile(UserProfile profile) async {
    await _profilesCollection.doc(profile.uid).set(
          UserProfileMapper.toMap(profile),
          SetOptions(merge: true),
        );
    UserRoleSessionCache.write(profile.uid, profile.role);
  }

  @override
  Future<UserProfile?> getUserProfile(String uid) async {
    final snapshot = await _profilesCollection.doc(uid).get();
    final data = snapshot.data();
    if (data == null) {
      return null;
    }
    final profile = UserProfileMapper.fromMap(data);
    UserRoleSessionCache.write(uid, profile.role);
    return profile;
  }
}

