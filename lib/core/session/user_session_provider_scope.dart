import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/presentation/providers/onboarding_role_provider.dart';
import '../../features/auth/presentation/providers/pending_sign_up_name_provider.dart';
import '../../features/auth/presentation/providers/sign_up_terms_accepted_provider.dart';
import '../../features/contracts_payroll/presentation/providers/contracts_payroll_providers.dart';
import '../../features/employer_profile/presentation/providers/employer_profile_providers.dart';
import '../../features/job_posting/presentation/providers/job_posting_providers.dart';
import '../../features/swipe/data/mutual_match_hint_store.dart';
import '../../features/swipe/presentation/providers/swipe_feed_providers.dart';
import '../../features/worker_profile/presentation/providers/worker_onboarding_prefill_provider.dart';
import '../../features/worker_profile/presentation/providers/worker_profile_providers.dart';
import '../cache/user_session_cache_registry.dart';
import '../nav/worker_nav_seen_store.dart';
import '../nav/employer_nav_seen_store.dart';
import '../routing/app_route_guard.dart';

/// Resets Riverpod state that must not leak across accounts.
final class UserSessionProviderScope {
  UserSessionProviderScope._();

  /// After sign-out or before a different account's data is shown.
  static void clearAuthenticatedState(
    Ref ref, {
    String? signedOutUserId,
    MutualMatchHintStore? mutualMatchHintStore,
  }) {
    final uid = signedOutUserId?.trim();
    if (uid != null && uid.isNotEmpty) {
      UserSessionCacheRegistry.instance.clearForUser(
        uid,
        mutualMatchHintStore: mutualMatchHintStore,
      );
    }

    AppRouteGuard.clearRoleCache();
    ref.read(pendingSignUpNamePartsProvider.notifier).state = null;
    ref.read(workerOnboardingPrefillProvider.notifier).state = null;
    ref.read(signUpLegalAcceptanceProvider.notifier).state = null;
    ref.read(onboardingSelectedRoleProvider.notifier).state = null;

    ref.invalidate(liveSwipeFeedRepositoryProvider);
    ref.invalidate(swipeFeedControllerProvider);
    ref.invalidate(workerProfileByCurrentUserProvider);
    ref.invalidate(employerProfileByCurrentUserProvider);
    ref.invalidate(employerJobPostingsProvider);
    ref.invalidate(employerContractsProvider);
    ref.invalidate(employerShiftLogsProvider);
    ref.invalidate(workerShiftLogsProvider);
    ref.invalidate(workerContractsProvider);
  }

  /// Ensures a newly signed-in user never sees the previous account's UI state.
  static void prepareForNewUser(
    Ref ref,
    String userId, {
    MutualMatchHintStore? mutualMatchHintStore,
  }) {
    final uid = userId.trim();
    if (uid.isEmpty) return;

    ref.read(workerOnboardingPrefillProvider.notifier).state = null;
    ref.read(pendingSignUpNamePartsProvider.notifier).state = null;

    UserSessionCacheRegistry.instance.clearForUser(
      uid,
      mutualMatchHintStore: mutualMatchHintStore,
    );

    unawaited(WorkerNavSeenStore.instance.hydrateForUser(uid));
    unawaited(EmployerNavSeenStore.instance.hydrateForUser(uid));

    ref.invalidate(liveSwipeFeedRepositoryProvider);
    ref.invalidate(swipeFeedControllerProvider);
    ref.invalidate(workerProfileByCurrentUserProvider);
    ref.invalidate(employerProfileByCurrentUserProvider);
    ref.invalidate(employerJobPostingsProvider);
    ref.invalidate(employerContractsProvider);
    ref.invalidate(employerShiftLogsProvider);
    ref.invalidate(workerShiftLogsProvider);
    ref.invalidate(workerContractsProvider);
  }
}
