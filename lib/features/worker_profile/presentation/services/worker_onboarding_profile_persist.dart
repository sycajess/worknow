import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/cache/worker_profile_memory_cache.dart';
import '../../../../core/ui/worknow_snackbar.dart';
import '../../../../core/logging/app_logger.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../auth/presentation/providers/pending_sign_up_name_provider.dart';
import '../../domain/models/worker_profile.dart';
import '../providers/worker_onboarding_prefill_provider.dart';
import '../providers/worker_profile_providers.dart';

List<String> _parseCommaList(String raw) {
  return raw
      .split(',')
      .map((e) => e.trim())
      .where((e) => e.isNotEmpty)
      .toList(growable: false);
}

bool prefillHasSavableWorkerFields(WorkerOnboardingPrefill prefill) {
  return prefill.firstName.trim().isNotEmpty ||
      prefill.lastName.trim().isNotEmpty ||
      prefill.middleName.trim().isNotEmpty ||
      prefill.skillsInput.trim().isNotEmpty ||
      prefill.roleInterestsInput.trim().isNotEmpty ||
      prefill.availability.trim().isNotEmpty ||
      prefill.location.trim().isNotEmpty;
}

/// Builds a profile document from onboarding draft (merge with [existing] when present).
WorkerProfile workerProfileFromOnboardingPrefill({
  required String uid,
  required WorkerOnboardingPrefill prefill,
  WorkerProfile? existing,
}) {
  final now = DateTime.now();
  final skills = _parseCommaList(prefill.skillsInput);
  final roleInterests = _parseCommaList(prefill.roleInterestsInput);

  return WorkerProfile(
    uid: uid,
    firstName: prefill.firstName.trim().isNotEmpty
        ? prefill.firstName.trim()
        : (existing?.firstName ?? ''),
    middleName: prefill.middleName.trim().isNotEmpty
        ? prefill.middleName.trim()
        : (existing?.middleName ?? ''),
    lastName: prefill.lastName.trim().isNotEmpty
        ? prefill.lastName.trim()
        : (existing?.lastName ?? ''),
    roleInterests: roleInterests.isNotEmpty
        ? roleInterests
        : (existing?.roleInterests ?? const <String>[]),
    skills: skills.isNotEmpty ? skills : (existing?.skills ?? const <String>[]),
    availability: prefill.availability.trim().isNotEmpty
        ? prefill.availability.trim()
        : (existing?.availability ?? ''),
    location: prefill.location.trim().isNotEmpty
        ? prefill.location.trim()
        : (existing?.location ?? ''),
    photoUrl: existing?.photoUrl,
    videoUrl: existing?.videoUrl,
    showcaseVideoUrls: existing?.showcaseVideoUrls ?? const <String>[],
    createdAt: existing?.createdAt ?? now,
    updatedAt: now,
    isReadyNow: existing?.isReadyNow ?? false,
    activatedAt: existing?.activatedAt,
    expiresAt: existing?.expiresAt,
    sector: existing?.sector,
    visaStatus: existing?.visaStatus,
    documents: prefill.documents.isNotEmpty
        ? prefill.documents
        : (existing?.documents ?? const <Map<String, dynamic>>[]),
  );
}

WorkerOnboardingPrefill? _prefillFromPendingName(WidgetRef ref) {
  final pending = ref.read(pendingSignUpNamePartsProvider);
  if (pending == null) return null;
  if (pending.firstName.trim().isEmpty && pending.lastName.trim().isEmpty) {
    return null;
  }
  return WorkerOnboardingPrefill(
    firstName: pending.firstName,
    middleName: pending.middleName,
    lastName: pending.lastName,
    skillsInput: '',
    roleInterestsInput: '',
    availability: '',
    location: '',
    documents: const <Map<String, dynamic>>[],
  );
}

/// Ensures Profile tab has at least signup / onboarding name in memory.
void seedWorkerProfileCacheFromPrefill(WidgetRef ref) {
  final user = ref.read(authRepositoryProvider).getCurrentUser();
  if (user == null) return;

  final cached = WorkerProfileMemoryCache.instance.get(user.uid);
  if (cached != null && cached.displayName.trim().isNotEmpty) return;

  final prefill =
      ref.read(workerOnboardingPrefillProvider) ?? _prefillFromPendingName(ref);
  if (prefill == null || !prefillHasSavableWorkerFields(prefill)) return;

  final profile = workerProfileFromOnboardingPrefill(
    uid: user.uid,
    prefill: prefill,
    existing: cached,
  );
  if (profile.displayName.trim().isEmpty) return;
  WorkerProfileMemoryCache.instance.put(user.uid, profile);
}

/// Cache + Firestore save for signup name when user skipped full onboarding.
Future<void> ensureWorkerProfileDraftSaved(
  WidgetRef ref, {
  BuildContext? snackbarContext,
}) async {
  seedWorkerProfileCacheFromPrefill(ref);
  await persistWorkerOnboardingDraft(ref, snackbarContext: snackbarContext);
}

/// Writes onboarding draft fields to `worker_profiles/{uid}` so Profile shows data.
Future<bool> persistWorkerOnboardingDraft(
  WidgetRef ref, {
  BuildContext? snackbarContext,
}) async {
  final prefill =
      ref.read(workerOnboardingPrefillProvider) ?? _prefillFromPendingName(ref);
  if (prefill == null || !prefillHasSavableWorkerFields(prefill)) {
    return true;
  }

  final user = ref.read(authRepositoryProvider).getCurrentUser();
  if (user == null) {
    return false;
  }

  WorkerProfile? existing = WorkerProfileMemoryCache.instance.get(user.uid);
  if (existing == null) {
    try {
      existing = await ref
          .read(workerProfileRepositoryProvider)
          .fetchByUid(user.uid);
    } catch (error, stackTrace) {
      appLogger.e(
        'Could not read existing worker profile before onboarding save; saving draft only.',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  final profile = workerProfileFromOnboardingPrefill(
    uid: user.uid,
    prefill: prefill,
    existing: existing,
  );
  WorkerProfileMemoryCache.instance.put(user.uid, profile);
  ref.invalidate(workerProfileByCurrentUserProvider);

  try {
    await ref.read(workerProfileRepositoryProvider).upsert(profile);
    return true;
  } catch (error, stackTrace) {
    appLogger.e(
      'Failed to persist worker profile from onboarding',
      error: error,
      stackTrace: stackTrace,
    );
    if (snackbarContext != null && snackbarContext.mounted) {
      snackbarContext.showWorkNowSnackBar(
        'Profile saved on this device. Cloud sync will retry when you are back online.',
        variant: WorkNowSnackBarVariant.warning,
      );
    }
    return false;
  }
}
