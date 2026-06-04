import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/session/user_session_provider_scope.dart';
import '../../../swipe/presentation/providers/mutual_match_hint_provider.dart';

/// Sign-out hygiene for caches and Riverpod state (called before auth stream settles).
final class UserSessionLifecycle {
  UserSessionLifecycle._();

  static void onSignedOut(Ref ref, {required String? signedOutUserId}) {
    UserSessionProviderScope.clearAuthenticatedState(
      ref,
      signedOutUserId: signedOutUserId,
      mutualMatchHintStore: ref.read(mutualMatchHintStoreProvider),
    );
  }
}
