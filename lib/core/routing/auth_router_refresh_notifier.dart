import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

/// Triggers GoRouter reevaluation whenever Firebase auth state changes,
/// so session restore and protection redirects happen automatically.
class AuthRouterRefreshNotifier extends ChangeNotifier {
  AuthRouterRefreshNotifier() {
    _subscription = FirebaseAuth.instance.authStateChanges().listen((_) {
      notifyListeners();
    });
  }

  late final StreamSubscription<User?> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
