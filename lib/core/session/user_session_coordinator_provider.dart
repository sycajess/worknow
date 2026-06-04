import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/presentation/providers/auth_providers.dart';
import '../../features/swipe/presentation/providers/mutual_match_hint_provider.dart';
import 'user_session_provider_scope.dart';

/// Watches auth transitions and keeps user-scoped cache/providers isolated.
final userSessionCoordinatorProvider = Provider<void>((ref) {
  ref.listen(authStateChangesProvider, (previous, next) {
    final prevUid = previous?.valueOrNull?.uid.trim() ?? '';
    final nextUid = next.valueOrNull?.uid.trim() ?? '';
    if (prevUid == nextUid) return;

    final hintStore = ref.read(mutualMatchHintStoreProvider);

    if (prevUid.isNotEmpty) {
      UserSessionProviderScope.clearAuthenticatedState(
        ref,
        signedOutUserId: prevUid,
        mutualMatchHintStore: hintStore,
      );
    }

    if (nextUid.isNotEmpty) {
      UserSessionProviderScope.prepareForNewUser(
        ref,
        nextUid,
        mutualMatchHintStore: hintStore,
      );
    }
  });
});
