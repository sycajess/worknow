import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/cache/worker_profile_memory_cache.dart';
import '../../../../core/logging/app_logger.dart';
import '../../../../core/errors/user_safe_error.dart';
import '../../../../core/media/media_image_compress.dart';
import '../../../../core/media/media_upload_limits.dart';
import '../../../../core/media/media_upload_rejected_exception.dart';
import '../../../../core/media/profile_video_prepare.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../auth/presentation/providers/pending_sign_up_name_provider.dart';
import '../../domain/models/worker_profile.dart';
import '../models/worker_profile_form_state.dart';
import '../providers/worker_onboarding_prefill_provider.dart';
import '../providers/worker_profile_providers.dart';

final workerProfileFormControllerProvider =
    AutoDisposeAsyncNotifierProvider<
      WorkerProfileFormController,
      WorkerProfileFormState
    >(WorkerProfileFormController.new);

class WorkerProfileFormController
    extends AutoDisposeAsyncNotifier<WorkerProfileFormState> {
  @override
  Future<WorkerProfileFormState> build() async {
    final user = ref.read(authRepositoryProvider).getCurrentUser();
    if (user == null) {
      throw StateError('No authenticated user for worker profile.');
    }

    WorkerProfile? profile;
    try {
      profile = await ref
          .read(workerProfileRepositoryProvider)
          .fetchByUid(user.uid);
    } catch (_) {
      profile = WorkerProfileMemoryCache.instance.get(user.uid);
    }
    if (profile == null) {
      final prefill = ref.read(workerOnboardingPrefillProvider);
      final pending = ref.read(pendingSignUpNamePartsProvider);
      ref.read(workerOnboardingPrefillProvider.notifier).state = null;
      ref.read(pendingSignUpNamePartsProvider.notifier).state = null;

      if (prefill != null) {
        return WorkerProfileFormState.initial().copyWith(
          hasOnboardingPrefill: true,
          firstName: prefill.firstName,
          middleName: prefill.middleName,
          lastName: prefill.lastName,
          roleInterestsInput: prefill.roleInterestsInput,
          skillsInput: prefill.skillsInput,
          availability: prefill.availability,
          location: prefill.location,
        );
      }
      if (pending != null) {
        return WorkerProfileFormState.initial().copyWith(
          hasOnboardingPrefill: true,
          firstName: pending.firstName,
          middleName: pending.middleName,
          lastName: pending.lastName,
        );
      }
      return WorkerProfileFormState.initial();
    }
    return WorkerProfileFormState(
      hasExistingProfile: true,
      hasOnboardingPrefill: false,
      firstName: profile.firstName,
      middleName: profile.middleName,
      lastName: profile.lastName,
      roleInterestsInput: profile.roleInterests.join(', '),
      skillsInput: profile.skills.join(', '),
      availability: profile.availability,
      location: profile.location,
      photoUrl: profile.photoUrl ?? '',
      videoUrl: profile.videoUrl ?? '',
      isUploadingPhoto: false,
      isUploadingVideo: false,
      photoUploadProgress: 0,
      videoUploadProgress: 0,
      mediaErrorMessage: null,
      sector: profile.sector,
      visaStatus: profile.visaStatus,
      documents: List<Map<String, dynamic>>.from(profile.documents),
      isUploadingDocument: false,
      documentUploadProgress: 0,
    );
  }

  void updateFirstName(String value) =>
      _update((s) => s.copyWith(firstName: value));
  void updateMiddleName(String value) =>
      _update((s) => s.copyWith(middleName: value));
  void updateLastName(String value) =>
      _update((s) => s.copyWith(lastName: value));
  void updateRoleInterests(String value) =>
      _update((s) => s.copyWith(roleInterestsInput: value));
  void updateSkills(String value) =>
      _update((s) => s.copyWith(skillsInput: value));
  void updateAvailability(String value) =>
      _update((s) => s.copyWith(availability: value));
  void updateLocation(String value) =>
      _update((s) => s.copyWith(location: value));
  void updatePhotoUrl(String value) =>
      _update((s) => s.copyWith(photoUrl: value));
  void updateVideoUrl(String value) =>
      _update((s) => s.copyWith(videoUrl: value));
  void updateSector(String? value) {
    final trimmed = value?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      _update((s) => s.copyWith(clearSector: true));
    } else {
      _update((s) => s.copyWith(sector: trimmed));
    }
  }
  void updateVisaStatus(String? value) {
    final trimmed = value?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      _update((s) => s.copyWith(clearVisaStatus: true));
    } else {
      _update((s) => s.copyWith(visaStatus: trimmed));
    }
  }

  Future<void> pickAndUploadPhoto({ImageSource source = ImageSource.gallery}) async {
    await _pickAndUploadMedia(_MediaType.photo, imageSource: source);
  }

  Future<void> pickAndUploadVideo() async {
    await _pickAndUploadMedia(_MediaType.video);
  }

  Future<void> removePhoto() async {
    await _removeMedia(_MediaType.photo);
  }

  Future<void> removeVideo() async {
    await _removeMedia(_MediaType.video);
  }

  Future<void> pickAndUploadDocument() async {
    final current = state.valueOrNull;
    if (current == null) return;

    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const [
          'pdf',
          'doc',
          'docx',
          'jpg',
          'jpeg',
          'png',
          'txt',
        ],
        withData: true,
      );
      if (result == null || result.files.isEmpty) return;
      final picked = result.files.single;
      final bytes = picked.bytes;
      if (bytes == null) return;

      if (bytes.length > MediaUploadLimits.maxChatDocumentBytes) {
        _update(
          (s) => s.copyWith(
            mediaErrorMessage:
                'This document is too large (max ${MediaUploadLimits.formatMegabytes(MediaUploadLimits.maxChatDocumentBytes)} MB).',
          ),
        );
        return;
      }

      _update(
        (s) => s.copyWith(
          isUploadingDocument: true,
          documentUploadProgress: 0,
          clearMediaErrorMessage: true,
        ),
      );

      final user = ref.read(authRepositoryProvider).getCurrentUser();
      if (user == null) {
        throw StateError('No authenticated user for document upload.');
      }
      final storage = ref.read(firebaseStorageProvider);
      final safeName = picked.name.trim().isEmpty ? 'document' : picked.name;
      final ext = _fileExtension(safeName, fallback: 'pdf');
      final path =
          'worker_profiles/${user.uid}/documents/${DateTime.now().millisecondsSinceEpoch}.$ext';
      final refStorage = storage.ref().child(path);
      final uploadTask = refStorage.putData(bytes);
      uploadTask.snapshotEvents.listen((snapshot) {
        final total = snapshot.totalBytes == 0 ? 1 : snapshot.totalBytes;
        _update(
          (s) => s.copyWith(
            documentUploadProgress: snapshot.bytesTransferred / total,
          ),
        );
      });
      await uploadTask;
      final url = await refStorage.getDownloadURL();
      final entry = <String, dynamic>{
        'url': url,
        'name': safeName,
        'sizeBytes': bytes.length,
        'uploadedAtMs': DateTime.now().millisecondsSinceEpoch,
      };
      _update(
        (s) => s.copyWith(
          documents: [...s.documents, entry],
          isUploadingDocument: false,
          documentUploadProgress: 1,
        ),
      );
    } catch (error, stackTrace) {
      appLogger.e(
        'media_upload worker_profile_document failed',
        error: error,
        stackTrace: stackTrace,
      );
      _update(
        (s) => s.copyWith(
          isUploadingDocument: false,
          documentUploadProgress: 0,
          mediaErrorMessage: userSafeErrorMessage(
            fallbackMessage: 'Document upload failed. Please try again.',
            context: 'worker_profile_document_upload',
            error: error,
            stackTrace: stackTrace,
          ),
        ),
      );
    }
  }

  Future<void> removeDocument(int index) async {
    final current = state.valueOrNull;
    if (current == null) return;
    if (index < 0 || index >= current.documents.length) return;
    final removed = current.documents[index];
    final url = (removed['url'] as String? ?? '').trim();
    if (url.isNotEmpty) {
      try {
        await ref.read(firebaseStorageProvider).refFromURL(url).delete();
      } catch (_) {
        // Best-effort delete; continue regardless.
      }
    }
    final next = [...current.documents]..removeAt(index);
    _update((s) => s.copyWith(documents: next));
  }

  Future<bool> saveOrUpdate() async {
    final current = state.valueOrNull;
    if (current == null) {
      return false;
    }
    if (!current.hasRequiredFields) {
      state = AsyncData(
        current.copyWith(
          mediaErrorMessage: 'Complete all required fields before saving.',
        ),
      );
      return false;
    }
    if (current.isUploadingPhoto ||
        current.isUploadingVideo ||
        current.isUploadingDocument) {
      state = AsyncData(
        current.copyWith(
          mediaErrorMessage: 'Please wait for media upload to finish.',
        ),
      );
      return false;
    }

    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final user = ref.read(authRepositoryProvider).getCurrentUser();
      if (user == null) {
        throw StateError('No authenticated user for worker profile save.');
      }

      final repository = ref.read(workerProfileRepositoryProvider);
      final existing = await repository.fetchByUid(user.uid);
      final now = DateTime.now();

      final profile = WorkerProfile(
        uid: user.uid,
        firstName: current.firstName.trim(),
        middleName: current.middleName.trim(),
        lastName: current.lastName.trim(),
        roleInterests: _parseList(current.roleInterestsInput),
        skills: _parseList(current.skillsInput),
        availability: current.availability.trim(),
        location: current.location.trim(),
        photoUrl: _nullable(current.photoUrl),
        videoUrl: _nullable(current.videoUrl),
        showcaseVideoUrls: existing?.showcaseVideoUrls ?? const <String>[],
        createdAt: existing?.createdAt ?? now,
        updatedAt: now,
        isReadyNow: existing?.isReadyNow ?? false,
        activatedAt: existing?.activatedAt,
        expiresAt: existing?.expiresAt,
        sector: null,
        visaStatus: null,
        documents: List<Map<String, dynamic>>.from(current.documents),
      );

      await repository.upsert(profile);
      return current;
    });

    return !state.hasError;
  }

  void _update(WorkerProfileFormState Function(WorkerProfileFormState) mutate) {
    final current = state.valueOrNull ?? WorkerProfileFormState.initial();
    state = AsyncData(mutate(current));
  }

  List<String> _parseList(String raw) {
    return raw
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList(growable: false);
  }

  String? _nullable(String raw) {
    final value = raw.trim();
    return value.isEmpty ? null : value;
  }

  Future<void> _pickAndUploadMedia(
    _MediaType type, {
    ImageSource? imageSource,
  }) async {
    final current = state.valueOrNull;
    if (current == null) {
      return;
    }

    var uploadStageFailureLogged = false;
    try {
      final picker = ref.read(imagePickerProvider);
      final user = ref.read(authRepositoryProvider).getCurrentUser();
      if (user == null) {
        throw StateError('No authenticated user for media upload.');
      }

      final XFile? file = switch (type) {
        _MediaType.photo => await picker.pickImage(
          source: imageSource ?? ImageSource.gallery,
          imageQuality: 95,
        ),
        _MediaType.video => await picker.pickVideo(source: ImageSource.gallery),
      };

      if (file == null) {
        return;
      }

      _update(
        (s) => switch (type) {
          _MediaType.photo => s.copyWith(
            isUploadingPhoto: true,
            photoUploadProgress: 0,
            clearMediaErrorMessage: true,
          ),
          _MediaType.video => s.copyWith(
            isUploadingVideo: true,
            videoUploadProgress: 0,
            clearMediaErrorMessage: true,
          ),
        },
      );

      final prepareSw = Stopwatch()..start();
      final Uint8List uploadBytes = switch (type) {
        _MediaType.photo => await compressProfilePhotoForUpload(
          await file.readAsBytes(),
        ),
        _MediaType.video => await prepareProfileVideoForUpload(file),
      };
      prepareSw.stop();
      appLogger.i(
        'media_upload prepare worker_profile_${type.name} '
        'ms=${prepareSw.elapsedMilliseconds} bytes=${uploadBytes.length}',
      );

      final storage = ref.read(firebaseStorageProvider);
      final folder = type == _MediaType.photo ? 'photos' : 'videos';
      final ext = _fileExtension(
        file.name,
        fallback: type == _MediaType.photo ? 'jpg' : 'mp4',
      );
      final path =
          'worker_profiles/${user.uid}/$folder/${DateTime.now().millisecondsSinceEpoch}.$ext';
      final refStorage = storage.ref().child(path);

      final uploadSw = Stopwatch()..start();
      try {
        final uploadTask = refStorage.putData(uploadBytes);

        uploadTask.snapshotEvents.listen((snapshot) {
          final total = snapshot.totalBytes == 0 ? 1 : snapshot.totalBytes;
          final progress = snapshot.bytesTransferred / total;
          _update(
            (s) => switch (type) {
              _MediaType.photo => s.copyWith(photoUploadProgress: progress),
              _MediaType.video => s.copyWith(videoUploadProgress: progress),
            },
          );
        });

        await uploadTask;
        final downloadUrl = await refStorage.getDownloadURL();
        uploadSw.stop();
        appLogger.i(
          'media_upload firebase_put worker_profile_${type.name} '
          'ms=${uploadSw.elapsedMilliseconds} bytes=${uploadBytes.length} ok=true',
        );

        _update(
          (s) => switch (type) {
            _MediaType.photo => s.copyWith(
              photoUrl: downloadUrl,
              isUploadingPhoto: false,
              photoUploadProgress: 1,
            ),
            _MediaType.video => s.copyWith(
              videoUrl: downloadUrl,
              isUploadingVideo: false,
              videoUploadProgress: 1,
            ),
          },
        );
      } catch (e, st) {
        uploadStageFailureLogged = true;
        uploadSw.stop();
        appLogger.e(
          'media_upload firebase_put worker_profile_${type.name} '
          'ms=${uploadSw.elapsedMilliseconds} bytes=${uploadBytes.length}',
          error: e,
          stackTrace: st,
        );
        rethrow;
      }
    } on MediaUploadRejectedException catch (e) {
      _update(
        (s) => switch (type) {
          _MediaType.photo => s.copyWith(
            isUploadingPhoto: false,
            photoUploadProgress: 0,
            mediaErrorMessage: e.message,
          ),
          _MediaType.video => s.copyWith(
            isUploadingVideo: false,
            videoUploadProgress: 0,
            mediaErrorMessage: e.message,
          ),
        },
      );
    } catch (error, stackTrace) {
      if (!uploadStageFailureLogged) {
        appLogger.e(
          'media_upload worker_profile_${type.name} failed',
          error: error,
          stackTrace: stackTrace,
        );
      }
      _update(
        (s) => switch (type) {
          _MediaType.photo => s.copyWith(
            isUploadingPhoto: false,
            photoUploadProgress: 0,
            mediaErrorMessage: userSafeErrorMessage(
              fallbackMessage: 'Photo upload failed. Please try again.',
              context: 'worker_profile_photo_upload',
              error: error,
              stackTrace: stackTrace,
            ),
          ),
          _MediaType.video => s.copyWith(
            isUploadingVideo: false,
            videoUploadProgress: 0,
            mediaErrorMessage: userSafeErrorMessage(
              fallbackMessage: 'Video upload failed. Please try again.',
              context: 'worker_profile_video_upload',
              error: error,
              stackTrace: stackTrace,
            ),
          ),
        },
      );
    }
  }

  Future<void> _removeMedia(_MediaType type) async {
    final current = state.valueOrNull;
    if (current == null) {
      return;
    }

    final targetUrl = type == _MediaType.photo
        ? current.photoUrl
        : current.videoUrl;
    if (targetUrl.trim().isNotEmpty) {
      try {
        await ref.read(firebaseStorageProvider).refFromURL(targetUrl).delete();
      } catch (_) {
        // Best-effort delete; keep UX responsive even if file no longer exists.
      }
    }

    _update(
      (s) => switch (type) {
        _MediaType.photo => s.copyWith(
          photoUrl: '',
          photoUploadProgress: 0,
          clearMediaErrorMessage: true,
        ),
        _MediaType.video => s.copyWith(
          videoUrl: '',
          videoUploadProgress: 0,
          clearMediaErrorMessage: true,
        ),
      },
    );
  }

  String _fileExtension(String fileName, {required String fallback}) {
    final idx = fileName.lastIndexOf('.');
    if (idx == -1 || idx == fileName.length - 1) {
      return fallback;
    }
    return fileName.substring(idx + 1).toLowerCase();
  }
}

enum _MediaType { photo, video }

