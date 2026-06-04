import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

/// Ensures Firebase Auth has restored any persisted session before routing.
abstract final class AuthSession {
  static bool _initialized = false;

  static bool get isInitialized => _initialized;

  static Future<void> initialize() async {
    if (_initialized) {
      return;
    }

    if (kIsWeb) {
      await FirebaseAuth.instance.setPersistence(Persistence.LOCAL);
    }

    await FirebaseAuth.instance.authStateChanges().first;
    _initialized = true;
  }
}
