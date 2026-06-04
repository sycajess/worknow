import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/cache/worker_profile_memory_cache.dart';
import '../../../../core/errors/user_safe_error.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/services/worker_profile_photo_storage_service.dart';
import 'worker_profile_providers.dart';

class WorkerProfilePhotoUploadState {
  const WorkerProfilePhotoUploadState({
    this.isUploading = false,
    this.progress = 0,
    this.errorMessage,
    this.previewBytes,
    this.optimisticPhotoUrl,
  });

  final bool isUploading;
  final double progress;
  final String? errorMessage;

  /// Local image shown immediately after pick (before upload finishes).
  final Uint8List? previewBytes;

  /// Storage download URL shown as soon as upload completes (before profile refresh).
  final String? optimisticPhotoUrl;

  WorkerProfilePhotoUploadState copyWith({
    bool? isUploading,
    double? progress,
    String? errorMessage,
    Uint8List? previewBytes,
    String? optimisticPhotoUrl,
    bool clearError = false,
    bool clearPreviewBytes = false,
    bool clearOptimisticPhotoUrl = false,
  }) {
    return WorkerProfilePhotoUploadState(
      isUploading: isUploading ?? this.isUploading,
      progress: progress ?? this.progress,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      previewBytes:
          clearPreviewBytes ? null : (previewBytes ?? this.previewBytes),
      optimisticPhotoUrl: clearOptimisticPhotoUrl
          ? null
          : (optimisticPhotoUrl ?? this.optimisticPhotoUrl),
    );
  }
}

final workerProfilePhotoUploadProvider =
    NotifierProvider<WorkerProfilePhotoUploadNotifier,
        WorkerProfilePhotoUploadState>(
  WorkerProfilePhotoUploadNotifier.new,
);

class WorkerProfilePhotoUploadNotifier
    extends Notifier<WorkerProfilePhotoUploadState> {
  @override
  WorkerProfilePhotoUploadState build() {
    ref.keepAlive();
    return const WorkerProfilePhotoUploadState();
  }

  Future<bool> pickAndSave(ImageSource source) async {
    final user = ref.read(authRepositoryProvider).getCurrentUser();
    if (user == null) return false;

    state = state.copyWith(
      isUploading: true,
      progress: 0.05,
      clearError: true,
      clearPreviewBytes: true,
      clearOptimisticPhotoUrl: true,
    );

    try {
      final storage = ref.read(workerProfilePhotoStorageServiceProvider);
      final picked = await storage.pickProfilePhotoBytes(source: source);

      state = state.copyWith(
        previewBytes: picked.bytes,
        progress: 0.12,
      );

      final existing = WorkerProfileMemoryCache.instance.get(user.uid) ??
          await ref.read(workerProfileRepositoryProvider).fetchByUid(user.uid);
      final previousUrl = existing?.photoUrl;

      state = state.copyWith(progress: 0.2);
      final compressed = await storage.compressForUpload(picked.bytes);

      final url = await storage.uploadProfilePhoto(
        uid: user.uid,
        bytes: compressed,
        extension: picked.extension,
        onProgress: (p) => state = state.copyWith(
          progress: 0.2 + p * 0.55,
        ),
      );

      state = state.copyWith(
        optimisticPhotoUrl: url,
        progress: 0.82,
        clearPreviewBytes: true,
      );

      await ref.read(workerProfileRepositoryProvider).updatePhotoUrl(
            uid: user.uid,
            photoUrl: url,
            knownProfile: existing,
          );

      if (previousUrl != null &&
          previousUrl.trim().isNotEmpty &&
          previousUrl != url) {
        await storage.deleteStorageUrlIfPresent(previousUrl);
      }

      ref.invalidate(workerProfileByCurrentUserProvider);
      state = const WorkerProfilePhotoUploadState();
      return true;
    } on WorkerProfilePhotoCancelledException {
      state = const WorkerProfilePhotoUploadState();
      return false;
    } catch (error, stackTrace) {
      state = WorkerProfilePhotoUploadState(
        errorMessage: userSafeErrorMessage(
          fallbackMessage: 'Could not upload profile photo. Please try again.',
          context: 'worker_profile_photo_save',
          error: error,
          stackTrace: stackTrace,
        ),
      );
      return false;
    }
  }

  Future<bool> removePhoto() async {
    final user = ref.read(authRepositoryProvider).getCurrentUser();
    if (user == null) return false;

    state = state.copyWith(
      isUploading: true,
      progress: 0,
      clearError: true,
      clearPreviewBytes: true,
      clearOptimisticPhotoUrl: true,
    );

    try {
      final existing = WorkerProfileMemoryCache.instance.get(user.uid) ??
          await ref.read(workerProfileRepositoryProvider).fetchByUid(user.uid);
      final previousUrl = existing?.photoUrl;

      await ref.read(workerProfileRepositoryProvider).updatePhotoUrl(
            uid: user.uid,
            photoUrl: null,
            knownProfile: existing,
          );
      await ref
          .read(workerProfilePhotoStorageServiceProvider)
          .deleteStorageUrlIfPresent(previousUrl);

      ref.invalidate(workerProfileByCurrentUserProvider);
      state = const WorkerProfilePhotoUploadState();
      return true;
    } catch (error, stackTrace) {
      state = WorkerProfilePhotoUploadState(
        errorMessage: userSafeErrorMessage(
          fallbackMessage: 'Could not remove profile photo.',
          context: 'worker_profile_photo_remove',
          error: error,
          stackTrace: stackTrace,
        ),
      );
      return false;
    }
  }
}
