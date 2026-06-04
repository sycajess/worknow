import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/cache/employer_profile_memory_cache.dart';
import '../../../../core/logging/app_logger.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/services/employer_company_media_storage_service.dart';
import '../../../worker_profile/domain/worker_showcase_limits.dart';
import 'employer_profile_providers.dart';

class EmployerCompanyShowcaseUploadState {
  const EmployerCompanyShowcaseUploadState({
    this.isUploadingPhoto = false,
    this.isUploadingVideo = false,
    this.uploadingPhotoSlot,
    this.uploadingVideoSlot,
  });

  final bool isUploadingPhoto;
  final bool isUploadingVideo;
  final int? uploadingPhotoSlot;
  final int? uploadingVideoSlot;

  EmployerCompanyShowcaseUploadState copyWith({
    bool? isUploadingPhoto,
    bool? isUploadingVideo,
    int? uploadingPhotoSlot,
    int? uploadingVideoSlot,
    bool clearUploadingPhotoSlot = false,
    bool clearUploadingVideoSlot = false,
  }) {
    return EmployerCompanyShowcaseUploadState(
      isUploadingPhoto: isUploadingPhoto ?? this.isUploadingPhoto,
      isUploadingVideo: isUploadingVideo ?? this.isUploadingVideo,
      uploadingPhotoSlot: clearUploadingPhotoSlot
          ? null
          : (uploadingPhotoSlot ?? this.uploadingPhotoSlot),
      uploadingVideoSlot: clearUploadingVideoSlot
          ? null
          : (uploadingVideoSlot ?? this.uploadingVideoSlot),
    );
  }
}

final employerCompanyShowcaseUploadProvider =
    NotifierProvider<EmployerCompanyShowcaseUploadNotifier,
        EmployerCompanyShowcaseUploadState>(
  EmployerCompanyShowcaseUploadNotifier.new,
);

class EmployerCompanyShowcaseUploadNotifier
    extends Notifier<EmployerCompanyShowcaseUploadState> {
  @override
  EmployerCompanyShowcaseUploadState build() =>
      const EmployerCompanyShowcaseUploadState();

  Future<bool> uploadPhotoAtSlot(int slotIndex, ImageSource source) async {
    final user = ref.read(authRepositoryProvider).getCurrentUser();
    if (user == null) return false;

    final repo = ref.read(employerProfileRepositoryProvider);
    final existing = EmployerProfileMemoryCache.instance.get(user.uid) ??
        await repo.fetchByUid(user.uid);
    if (existing == null) return false;

    final urls = existing.showcasePhotoUrls;
    if (slotIndex >= kWorkerShowcasePhotoSlots) return false;
    if (slotIndex >= urls.length && urls.length >= kWorkerShowcasePhotoSlots) {
      return false;
    }

    state = state.copyWith(
      isUploadingPhoto: true,
      uploadingPhotoSlot: slotIndex,
    );

    try {
      final storage = ref.read(employerCompanyMediaStorageServiceProvider);
      final url = await storage.pickAndUploadShowcasePhoto(
        uid: user.uid,
        source: source,
      );

      final nextUrls = List<String>.from(existing.showcasePhotoUrls);
      if (slotIndex < nextUrls.length) {
        final old = nextUrls[slotIndex];
        nextUrls[slotIndex] = url;
        await storage.deleteStorageUrlIfPresent(old);
      } else if (nextUrls.length < kWorkerShowcasePhotoSlots) {
        nextUrls.add(url);
      } else {
        return false;
      }
      final cleaned =
          nextUrls.map((u) => u.trim()).where((u) => u.isNotEmpty).toList();

      final updated = existing.copyWith(
        showcasePhotoUrls: cleaned,
        updatedAt: DateTime.now(),
      );
      EmployerProfileMemoryCache.instance.put(user.uid, updated);
      await repo.upsert(updated);
      ref.invalidate(employerProfileByCurrentUserProvider);
      return true;
    } on EmployerCompanyMediaCancelledException {
      return false;
    } catch (error, stackTrace) {
      appLogger.e(
        'employer_showcase_photo_persist_failed',
        error: error,
        stackTrace: stackTrace,
      );
      return false;
    } finally {
      state = state.copyWith(
        isUploadingPhoto: false,
        clearUploadingPhotoSlot: true,
      );
    }
  }

  Future<bool> uploadVideoAtSlot(int slotIndex, ImageSource source) async {
    final user = ref.read(authRepositoryProvider).getCurrentUser();
    if (user == null) return false;

    final repo = ref.read(employerProfileRepositoryProvider);
    final existing = EmployerProfileMemoryCache.instance.get(user.uid) ??
        await repo.fetchByUid(user.uid);
    if (existing == null) return false;
    if (slotIndex >= kWorkerShowcaseVideoSlots) return false;

    final urls = existing.showcaseVideoUrls;
    if (slotIndex >= urls.length && urls.length >= kWorkerShowcaseVideoSlots) {
      return false;
    }

    state = state.copyWith(
      isUploadingVideo: true,
      uploadingVideoSlot: slotIndex,
    );

    try {
      final storage = ref.read(employerCompanyMediaStorageServiceProvider);
      final url = await storage.pickAndUploadShowcaseVideo(
        uid: user.uid,
        source: source,
      );
      final nextUrls = List<String>.from(urls);
      String? previous;
      if (slotIndex < nextUrls.length) {
        previous = nextUrls[slotIndex];
        nextUrls[slotIndex] = url;
      } else if (nextUrls.length < kWorkerShowcaseVideoSlots) {
        nextUrls.add(url);
      } else {
        return false;
      }
      final cleaned =
          nextUrls.map((u) => u.trim()).where((u) => u.isNotEmpty).toList();
      final updated = existing.copyWith(
        showcaseVideoUrls: cleaned,
        updatedAt: DateTime.now(),
      );
      EmployerProfileMemoryCache.instance.put(user.uid, updated);
      await repo.upsert(updated);
      if (previous != null && previous != url) {
        await storage.deleteStorageUrlIfPresent(previous);
      }
      ref.invalidate(employerProfileByCurrentUserProvider);
      return true;
    } on EmployerCompanyMediaCancelledException {
      return false;
    } catch (error, stackTrace) {
      appLogger.e(
        'employer_showcase_video_persist_failed',
        error: error,
        stackTrace: stackTrace,
      );
      return false;
    } finally {
      state = state.copyWith(
        isUploadingVideo: false,
        clearUploadingVideoSlot: true,
      );
    }
  }
}
