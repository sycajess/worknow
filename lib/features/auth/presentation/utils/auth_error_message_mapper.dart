import 'package:firebase_auth/firebase_auth.dart';

class AuthErrorMessageMapper {
  const AuthErrorMessageMapper._();

  static String map(Object error) {
    if (error is FirebaseAuthException) {
      return _mapFirebaseCode(error.code);
    }
    return 'Something went wrong. Please try again.';
  }

  static String _mapFirebaseCode(String code) {
    switch (code) {
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'user-disabled':
        return 'This account has been disabled. Contact support.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password.';
      case 'email-already-in-use':
        return 'An account with this email already exists.';
      case 'weak-password':
        return 'Your password is too weak. Use at least 8 characters.';
      case 'network-request-failed':
        return 'Network issue detected. Check your internet and retry.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait a moment and try again.';
      case 'google-sign-in-cancelled':
        return 'Google sign in was cancelled.';
      default:
        return 'Authentication failed. Please try again.';
    }
  }
}

