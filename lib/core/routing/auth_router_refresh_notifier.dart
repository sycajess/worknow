import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../auth/auth_session.dart';

/// Triggers GoRouter reevaluation whenever Firebase auth state changes,
/// so session restore and protection redirects happen automatically.
class AuthRouterRefreshNotifier extends ChangeNotifier {
  AuthRouterRefreshNotifier() {
    _initialize();
  }

  StreamSubscription<User?>? _subscription;

  Future<void> _initialize() async {
    await AuthSession.initialize();
    _subscription = FirebaseAuth.instance.authStateChanges().listen((_) {
      notifyListeners();
    });
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}

