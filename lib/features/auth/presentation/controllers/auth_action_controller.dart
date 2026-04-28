import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/app_user_role.dart';
import '../../domain/models/user_profile.dart';
import '../../domain/repositories/auth_repository.dart';
import '../providers/auth_providers.dart';
import '../providers/onboarding_role_provider.dart';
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
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => _repository.signUp(email: email, password: password),
    );
    return !state.hasError;
  }

  Future<bool> signInWithGoogle() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_repository.signInWithGoogle);
    return !state.hasError;
  }

  Future<void> signOut() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await _repository.signOut();
      ref.invalidate(authStateChangesProvider);
      ref.invalidate(onboardingSelectedRoleProvider);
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
      final profile = UserProfile(
        uid: currentUser.uid,
        email: currentUser.email!,
        role: role,
        createdAt: existingProfile?.createdAt ?? now,
        updatedAt: now,
      );

      await _repository.upsertUserProfile(profile);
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
