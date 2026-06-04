import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/cache/worker_profile_memory_cache.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../auth/presentation/providers/pending_sign_up_name_provider.dart';
import '../providers/worker_onboarding_prefill_provider.dart';
import '../services/worker_onboarding_profile_persist.dart';
import '../../data/repositories/firebase_worker_profile_repository.dart';
import '../../domain/models/worker_profile.dart';
import '../../domain/repositories/worker_profile_repository.dart';

final firebaseStorageProvider = Provider<FirebaseStorage>(
  (ref) => FirebaseStorage.instance,
);

final imagePickerProvider = Provider<ImagePicker>(
  (ref) => ImagePicker(),
);

final workerProfileRepositoryProvider = Provider<WorkerProfileRepository>(
  (ref) => FirebaseWorkerProfileRepository(ref.watch(firebaseFirestoreProvider)),
);

WorkerProfile? _localWorkerProfileFallback(
  Ref ref,
  String uid,
) {
  final cached = WorkerProfileMemoryCache.instance.get(uid);
  if (cached != null) {
    if (cached.uid.trim() != uid.trim()) {
      WorkerProfileMemoryCache.instance.remove(uid);
    } else if (cached.displayName.trim().isNotEmpty) {
      return cached;
    }
  }
  final prefill = ref.read(workerOnboardingPrefillProvider);
  if (prefill != null && prefillHasSavableWorkerFields(prefill)) {
    return workerProfileFromOnboardingPrefill(
      uid: uid,
      prefill: prefill,
      existing: cached,
    );
  }
  final pending = ref.read(pendingSignUpNamePartsProvider);
  if (pending != null &&
      (pending.firstName.trim().isNotEmpty ||
          pending.lastName.trim().isNotEmpty)) {
    return workerProfileFromOnboardingPrefill(
      uid: uid,
      prefill: WorkerOnboardingPrefill(
        firstName: pending.firstName,
        middleName: pending.middleName,
        lastName: pending.lastName,
        skillsInput: '',
        roleInterestsInput: '',
        availability: '',
        location: '',
      ),
      existing: cached,
    );
  }
  return cached;
}

final workerProfileByCurrentUserProvider = FutureProvider<WorkerProfile?>(
  (ref) async {
    ref.keepAlive();
    final user = ref.read(authRepositoryProvider).getCurrentUser();
    if (user == null) {
      return null;
    }
    final uid = user.uid;
    final local = _localWorkerProfileFallback(ref, uid);
    try {
      final remote =
          await ref.read(workerProfileRepositoryProvider).fetchByUid(uid);
      if (remote != null) {
        return remote;
      }
      return local;
    } catch (_) {
      return local;
    }
  },
);

