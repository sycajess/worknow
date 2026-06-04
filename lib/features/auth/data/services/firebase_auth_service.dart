import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../domain/models/auth_user.dart';
import '../../domain/services/auth_service.dart';

class FirebaseAuthService implements AuthService {
  FirebaseAuthService(this._firebaseAuth, this._googleSignIn);

  final FirebaseAuth _firebaseAuth;
  final GoogleSignIn _googleSignIn;

  @override
  Stream<AuthUser?> authStateChanges() {
    return _firebaseAuth.authStateChanges().map(_mapFirebaseUser);
  }

  @override
  AuthUser? getCurrentUser() {
    return _mapFirebaseUser(_firebaseAuth.currentUser);
  }

  @override
  Future<AuthUser> signInWithEmailPassword({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();

    final credential = await _firebaseAuth.signInWithEmailAndPassword(
      email: normalizedEmail,
      password: password,
    );

    final user = credential.user;
    if (user == null) {
      throw StateError('Sign-in failed: Firebase returned null user.');
    }
    return _mapFirebaseUser(user)!;
  }

  @override
  Future<AuthUser> signUpWithEmailPassword({
    required String email,
    required String password,
    String? displayName,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();

    final credential = await _firebaseAuth.createUserWithEmailAndPassword(
      email: normalizedEmail,
      password: password,
    );

    final user = credential.user;
    if (user == null) {
      throw StateError('Sign-up failed: Firebase returned null user.');
    }

    final trimmedName = displayName?.trim();
    if (trimmedName != null && trimmedName.isNotEmpty) {
      unawaited(user.updateDisplayName(trimmedName));
    }

    return AuthUser(
      uid: user.uid,
      email: user.email,
      displayName: trimmedName,
      isNewUser: true,
    );
  }

  @override
  Future<AuthUser> signInWithGoogle() async {
    final GoogleSignInAccount? googleUser = kIsWeb
        ? await _resolveGoogleAccountForWeb()
        : await _googleSignIn.signIn();
    if (googleUser == null) {
      throw FirebaseAuthException(
        code: 'google-sign-in-cancelled',
        message: kIsWeb
            ? 'Google sign-in was cancelled or not completed.'
            : 'Google sign-in was cancelled.',
      );
    }
    return _signInToFirebaseWithGoogleAccount(googleUser);
  }

  /// Web uses GIS [renderButton]; the button sets [currentUser] before this runs.
  Future<GoogleSignInAccount?> _resolveGoogleAccountForWeb() async {
    return _googleSignIn.currentUser;
  }

  Future<AuthUser> _signInToFirebaseWithGoogleAccount(
    GoogleSignInAccount googleUser,
  ) async {
    final GoogleSignInAuthentication googleAuth =
        await googleUser.authentication;

    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    final result = await _firebaseAuth.signInWithCredential(credential);
    final user = result.user;
    if (user == null) {
      throw StateError('Google sign-in failed: Firebase returned null user.');
    }

    final firebaseName = user.displayName?.trim();
    final googleName = googleUser.displayName?.trim();
    final displayName = (firebaseName != null && firebaseName.isNotEmpty)
        ? firebaseName
        : googleName;

    return AuthUser(
      uid: user.uid,
      email: user.email,
      displayName: displayName,
      isNewUser: result.additionalUserInfo?.isNewUser ?? false,
    );
  }

  @override
  Future<void> signOut() async {
    await _firebaseAuth.signOut();
    await _googleSignIn.signOut();
  }

  AuthUser? _mapFirebaseUser(User? user) {
    if (user == null) {
      return null;
    }
    final name = user.displayName?.trim();
    return AuthUser(
      uid: user.uid,
      email: user.email,
      displayName: (name != null && name.isNotEmpty) ? name : null,
    );
  }
}

