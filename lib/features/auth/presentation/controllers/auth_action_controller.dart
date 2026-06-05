import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/routing/app_route_guard.dart';
import '../../domain/models/auth_user.dart';
import 'user_session_lifecycle.dart';
import '../../domain/models/app_user_role.dart';
import '../../domain/models/user_profile.dart';
import '../../domain/repositories/auth_repository.dart';
import '../providers/auth_providers.dart';
import '../providers/onboarding_role_provider.dart';
import '../providers/pending_sign_up_name_provider.dart';
import '../providers/sign_up_terms_accepted_provider.dart';
import '../utils/auth_error_message_mapper.dart';
final authActionControllerProvider =
    AutoDisposeAsyncNotifierProvider<AuthActionController, void>(
  AuthActionController.new,
);

class AuthActionController extends AutoDisposeAsyncNotifier<void> {
  @override
  Future<void> build() async {}

  AuthRepository get _repository => ref.read(authRepositoryProvider);

  Future<bool> signInWithEmailPassword({
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => _repository.signIn(email: email, password: password),
    );
    return !state.hasError;
  }

  Future<bool> signUpWithEmailPassword({
    required String email,
    required String password,
    String? displayName,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => _repository.signUp(
        email: email,
        password: password,
        displayName: displayName,
      ),
    );
    return !state.hasError;
  }

  Future<bool> signInWithGoogle() async {
    state = const AsyncLoading();
    AuthUser? signedInUser;
    state = await AsyncValue.guard(() async {
      signedInUser = await _repository.signInWithGoogle();
    });
    if (!state.hasError && signedInUser != null) {
      _stashPendingNameAfterGoogleSignUp(signedInUser!);
    }
    return !state.hasError;
  }

  void _stashPendingNameAfterGoogleSignUp(AuthUser user) {
    if (!user.isNewUser) {
      return;
    }
    final parts = pendingSignUpNamePartsFromDisplayName(user.displayName);
    if (parts != null) {
      ref.read(pendingSignUpNamePartsProvider.notifier).state = parts;
    }
  }

  Future<void> signOut() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final signedInUid = _repository.getCurrentUser()?.uid;
      await _repository.signOut();
      UserSessionLifecycle.onSignedOut(ref, signedOutUserId: signedInUid);
      ref.invalidate(onboardingSelectedRoleProvider);
      ref.invalidate(authStateChangesProvider);
    });
  }

  Future<bool> completeOnboardingRoleSelection(AppUserRole role) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final currentUser = _repository.getCurrentUser();
      if (currentUser == null || currentUser.email == null) {
        throw StateError('No authenticated user found for role persistence.');
      }

      final existingProfile = await _repository.getUserProfile(currentUser.uid);
      final now = DateTime.now();
      final pendingLegalAcceptance = ref.read(signUpLegalAcceptanceProvider);
      final profile = UserProfile(
        uid: currentUser.uid,
        email: currentUser.email!,
        role: role,
        createdAt: existingProfile?.createdAt ?? now,
        updatedAt: now,
        legalAcceptance:
            existingProfile?.legalAcceptance ?? pendingLegalAcceptance,
      );

      await _repository.upsertUserProfile(profile);
      AppRouteGuard.clearRoleCache();
      ref.read(onboardingSelectedRoleProvider.notifier).state = null;
    });

    return !state.hasError;
  }

  String? get errorMessage {
    final error = state.error;
    if (error == null) {
      return null;
    }
    return AuthErrorMessageMapper.map(error);
  }
}

