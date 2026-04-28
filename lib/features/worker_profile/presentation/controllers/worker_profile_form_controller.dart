import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../auth/presentation/providers/auth_providers.dart';
import '../../domain/models/worker_profile.dart';
import '../models/worker_profile_form_state.dart';
import '../providers/worker_profile_providers.dart';

final workerProfileFormControllerProvider = AutoDisposeAsyncNotifierProvider<
    WorkerProfileFormController, WorkerProfileFormState>(
  WorkerProfileFormController.new,
);

class WorkerProfileFormController
    extends AutoDisposeAsyncNotifier<WorkerProfileFormState> {
  @override
  Future<WorkerProfileFormState> build() async {
    final user = ref.read(authRepositoryProvider).getCurrentUser();
    if (user == null) {
      throw StateError('No authenticated user for worker profile.');
    }

    final profile =
        await ref.read(workerProfileRepositoryProvider).fetchByUid(user.uid);
    if (profile == null) {
      return WorkerProfileFormState.initial();
    }
    return WorkerProfileFormState(
      hasExistingProfile: true,
      name: profile.name,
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
    );
  }

  void updateName(String value) => _update((s) => s.copyWith(name: value));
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

  Future<void> pickAndUploadPhoto() async {
    await _pickAndUploadMedia(_MediaType.photo);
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
    if (current.isUploadingPhoto || current.isUploadingVideo) {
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
        name: current.name.trim(),
        roleInterests: _parseList(current.roleInterestsInput),
        skills: _parseList(current.skillsInput),
        availability: current.availability.trim(),
        location: current.location.trim(),
        photoUrl: _nullable(current.photoUrl),
        videoUrl: _nullable(current.videoUrl),
        createdAt: existing?.createdAt ?? now,
        updatedAt: now,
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

  Future<void> _pickAndUploadMedia(_MediaType type) async {
    final current = state.valueOrNull;
    if (current == null) {
      return;
    }

    try {
      final picker = ref.read(imagePickerProvider);
      final user = ref.read(authRepositoryProvider).getCurrentUser();
      if (user == null) {
        throw StateError('No authenticated user for media upload.');
      }

      final XFile? file = switch (type) {
        _MediaType.photo => await picker.pickImage(
            source: ImageSource.gallery,
            imageQuality: 80,
          ),
        _MediaType.video => await picker.pickVideo(
            source: ImageSource.gallery,
          ),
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

      final storage = ref.read(firebaseStorageProvider);
      final folder = type == _MediaType.photo ? 'photos' : 'videos';
      final ext = _fileExtension(file.name, fallback: type == _MediaType.photo ? 'jpg' : 'mp4');
      final path = 'worker_profiles/${user.uid}/$folder/${DateTime.now().millisecondsSinceEpoch}.$ext';
      final refStorage = storage.ref().child(path);
      final uploadTask = refStorage.putData(await file.readAsBytes());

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
    } catch (error) {
      _update(
        (s) => switch (type) {
          _MediaType.photo => s.copyWith(
              isUploadingPhoto: false,
              photoUploadProgress: 0,
              mediaErrorMessage: 'Photo upload failed: $error',
            ),
          _MediaType.video => s.copyWith(
              isUploadingVideo: false,
              videoUploadProgress: 0,
              mediaErrorMessage: 'Video upload failed: $error',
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

    final targetUrl = type == _MediaType.photo ? current.photoUrl : current.videoUrl;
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

enum _MediaType {
  photo,
  video,
}
