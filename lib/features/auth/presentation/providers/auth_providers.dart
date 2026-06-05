import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../data/repositories/firebase_auth_repository.dart';
import '../../data/services/firebase_auth_service.dart';
import '../../domain/models/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/services/auth_service.dart';

/// Web OAuth 2.0 client (Firebase console / same project as `google-services.json`).
/// Web requires this for `google_sign_in_web`; mobile uses it as `serverClientId`
/// so Firebase Auth receives an ID token.
const String kGoogleOAuthWebClientId =
    '354259919198-rg6vaf8cq7t740q06p14qi2l6h4159vi.apps.googleusercontent.com';

const String kGoogleOAuthIosClientId =
    '354259919198-1m02ohe8ngk3vi4uokljcof395mkdsal.apps.googleusercontent.com';

final firebaseAuthProvider = Provider<FirebaseAuth>(
  (ref) => FirebaseAuth.instance,
);

final firebaseFirestoreProvider = Provider<FirebaseFirestore>(
  (ref) =>
      FirebaseFirestore.instanceFor(app: Firebase.app(), databaseId: 'default'),
);

final GoogleSignIn _sharedGoogleSignIn = GoogleSignIn(
  scopes: const ['email'],
  serverClientId: kIsWeb ? null : kGoogleOAuthWebClientId,
  clientId: kIsWeb
      ? kGoogleOAuthWebClientId
      : (defaultTargetPlatform == TargetPlatform.iOS
          ? kGoogleOAuthIosClientId
          : null),
);

final googleSignInProvider = Provider<GoogleSignIn>(
  (ref) => _sharedGoogleSignIn,
);

final authServiceProvider = Provider<AuthService>(
  (ref) => FirebaseAuthService(
    ref.watch(firebaseAuthProvider),
    ref.watch(googleSignInProvider),
  ),
);

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => FirebaseAuthRepository(
    authService: ref.watch(authServiceProvider),
    firestore: ref.watch(firebaseFirestoreProvider),
  ),
);

final authStateChangesProvider = StreamProvider<AuthUser?>(
  (ref) => ref.watch(authRepositoryProvider).authStateChanges(),
);
