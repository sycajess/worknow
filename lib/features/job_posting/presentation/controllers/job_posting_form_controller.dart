import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/geo/models/app_geo_point.dart';
import '../../../../core/geo/utils/geo_point_parser.dart';
import '../../../../core/media/listing_image_storage_service.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../geolocation/presentation/providers/geo_discovery_providers.dart';
import '../../data/employer_job_postings_list_cache.dart';
import '../../domain/models/job_posting.dart';
import '../../domain/models/job_posting_status.dart';
import '../models/job_posting_form_state.dart';
import '../providers/job_posting_providers.dart';

final jobPostingFormControllerProvider =
    AutoDisposeAsyncNotifierProviderFamily<
      JobPostingFormController,
      JobPostingFormState,
      String?
    >(JobPostingFormController.new);

class JobPostingFormController
    extends AutoDisposeFamilyAsyncNotifier<JobPostingFormState, String?> {
  @override
  Future<JobPostingFormState> build(String? jobId) async {
    if (jobId == null || jobId.trim().isEmpty) {
      final newId = ref
          .read(firebaseFirestoreProvider)
          .collection('job_postings')
          .doc()
          .id;
      return JobPostingFormState.initial(jobId: newId);
    }
    final posting = await ref
        .read(jobPostingRepositoryProvider)
        .fetchById(jobId);
    if (posting == null) {
      return JobPostingFormState.initial(jobId: jobId);
    }
    return JobPostingFormState(
      jobId: posting.id,
      isExisting: true,
      createdAt: posting.createdAt,
      title: posting.title,
      role: posting.role,
      pay: posting.pay,
      schedule: posting.schedule,
      location: posting.location,
      description: posting.description,
      requiredSkills: posting.requiredSkills,
      status: posting.status,
      sector: posting.sector,
      imageUrl: posting.imageUrl ?? '',
    );
  }

  void updateTitle(String value) => _u((s) => s.copyWith(title: value));
  void updateRole(String value) => _u((s) => s.copyWith(role: value));
  void updatePay(String value) => _u((s) => s.copyWith(pay: value));
  void updateSchedule(String value) => _u((s) => s.copyWith(schedule: value));
  void updateLocation(String value) => _u((s) => s.copyWith(location: value));
  void updateDescription(String value) =>
      _u((s) => s.copyWith(description: value));
  void updateRequiredSkills(String value) =>
      _u((s) => s.copyWith(requiredSkills: value));
  Future<void> uploadJobImage(ImageSource source) async {
    final current = state.valueOrNull;
    if (current == null) return;

    final user = ref.read(authRepositoryProvider).getCurrentUser();
    if (user == null) return;
    final jobId = current.jobId?.trim();
    if (jobId == null || jobId.isEmpty) return;

    _u(
      (s) => s.copyWith(
        isUploadingImage: true,
        imageUploadProgress: 0,
        clearImageErrorMessage: true,
      ),
    );

    try {
      final storage = ref.read(listingImageStorageServiceProvider);
      final previousUrl = current.imageUrl.trim();
      final url = await storage.pickCompressAndUpload(
        storagePathPrefix: 'job_postings/${user.uid}/jobs/$jobId/images',
        source: source,
        onProgress: (progress) =>
            _u((s) => s.copyWith(imageUploadProgress: progress)),
      );
      _u(
        (s) => s.copyWith(
          imageUrl: url,
          isUploadingImage: false,
          imageUploadProgress: 1,
        ),
      );
      if (previousUrl.isNotEmpty && previousUrl != url) {
        await storage.deleteStorageUrlIfPresent(previousUrl);
      }
    } on ListingImageUploadCancelledException {
      _u((s) => s.copyWith(isUploadingImage: false, imageUploadProgress: 0));
    } catch (error) {
      _u(
        (s) => s.copyWith(
          isUploadingImage: false,
          imageUploadProgress: 0,
          imageErrorMessage: 'Job photo upload failed. Please try again.',
        ),
      );
    }
  }

  Future<void> removeJobImage() async {
    final current = state.valueOrNull;
    if (current == null) return;
    final previousUrl = current.imageUrl.trim();
    _u((s) => s.copyWith(imageUrl: '', clearImageErrorMessage: true));
    if (previousUrl.isNotEmpty) {
      await ref
          .read(listingImageStorageServiceProvider)
          .deleteStorageUrlIfPresent(previousUrl);
    }
  }

  void updateSector(String? value) {
    final trimmed = value?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      _u((s) => s.copyWith(clearSector: true));
    } else {
      _u((s) => s.copyWith(sector: trimmed));
    }
  }

  Future<bool> save() async {
    final current = state.valueOrNull;
    if (current == null || current.isSaving) return false;

    _u((s) => s.copyWith(isSaving: true));

    try {
      final user = ref.read(authRepositoryProvider).getCurrentUser();
      if (user == null) throw StateError('No authenticated employer user.');
      final now = DateTime.now();
      final jobId =
          current.jobId ??
          ref
              .read(firebaseFirestoreProvider)
              .collection('job_postings')
              .doc()
              .id;

      final posting = JobPosting(
        id: jobId,
        employerUid: user.uid,
        title: current.title.trim(),
        role: current.role.trim(),
        pay: current.pay.trim(),
        schedule: current.schedule.trim(),
        location: current.location.trim(),
        description: current.description.trim(),
        requiredSkills: current.requiredSkills.trim(),
        status: current.status,
        createdAt: current.createdAt ?? now,
        updatedAt: now,
        sector: current.sector,
        imageUrl: _nullableTrimmed(current.imageUrl),
      );

      await ref.read(jobPostingServiceProvider).save(posting);
      _refreshEmployerJobsListCache(employerUid: user.uid, posting: posting);
      _persistJobGeoPointInBackground(
        jobId: posting.id,
        employerUid: user.uid,
        locationLabel: posting.location,
      );

      state = AsyncData(
        current.copyWith(
          jobId: jobId,
          isExisting: true,
          createdAt: posting.createdAt,
          status: posting.status,
          isSaving: false,
        ),
      );
      return true;
    } catch (error, stackTrace) {
      _u((s) => s.copyWith(isSaving: false));
      state = AsyncError(error, stackTrace);
      return false;
    }
  }

  void _persistJobGeoPointInBackground({
    required String jobId,
    required String employerUid,
    required String locationLabel,
  }) {
    final geoPoint = _geoPointFromLocationLabel(locationLabel);
    if (geoPoint == null) return;
    unawaited(
      ref
          .read(geoDiscoveryRepositoryProvider)
          .saveJobGeoPoint(
            jobId: jobId,
            employerUid: employerUid,
            point: geoPoint,
          )
          .catchError((_) {}),
    );
  }

  Future<bool> archive() async {
    final current = state.valueOrNull;
    final jobId = current?.jobId;
    if (jobId == null) return false;

    _u((s) => s.copyWith(isSaving: true));
    try {
      await ref.read(jobPostingServiceProvider).archive(jobId);
      final user = ref.read(authRepositoryProvider).getCurrentUser();
      if (user != null) {
        EmployerJobPostingsListCache.instance.patchJobStatus(
          user.uid,
          jobId,
          JobPostingStatus.archived,
        );
        ref.invalidate(employerJobPostingsProvider);
      }
      state = AsyncData(
        current!.copyWith(
          status: JobPostingStatus.archived,
          isSaving: false,
        ),
      );
      return true;
    } catch (error, stackTrace) {
      _u((s) => s.copyWith(isSaving: false));
      state = AsyncError(error, stackTrace);
      return false;
    }
  }

  Future<bool> unarchive() async {
    final current = state.valueOrNull;
    final jobId = current?.jobId;
    if (jobId == null) return false;

    _u((s) => s.copyWith(isSaving: true));
    try {
      await ref.read(jobPostingServiceProvider).unarchive(jobId);
      final user = ref.read(authRepositoryProvider).getCurrentUser();
      if (user != null) {
        EmployerJobPostingsListCache.instance.patchJobStatus(
          user.uid,
          jobId,
          JobPostingStatus.active,
        );
        ref.invalidate(employerJobPostingsProvider);
      }
      state = AsyncData(
        current!.copyWith(
          status: JobPostingStatus.active,
          isSaving: false,
        ),
      );
      return true;
    } catch (error, stackTrace) {
      _u((s) => s.copyWith(isSaving: false));
      state = AsyncError(error, stackTrace);
      return false;
    }
  }

  AppGeoPoint? _geoPointFromLocationLabel(String locationLabel) {
    final normalized = locationLabel.trim().toLowerCase();
    if (normalized.isEmpty) return null;
    final parsed = GeoPointParser.tryParseLatLng(locationLabel);
    if (parsed != null) return parsed;
    return _fallbackPointFromText(normalized);
  }

  AppGeoPoint _fallbackPointFromText(String normalized) {
    var hash = 0;
    for (final code in normalized.codeUnits) {
      hash = (hash * 31 + code) & 0x7fffffff;
    }
    final lat = -50 + ((hash % 10000) / 10000.0) * 100.0;
    final lon = -170 + (((hash ~/ 10000) % 10000) / 10000.0) * 340.0;
    return AppGeoPoint(latitude: lat, longitude: lon);
  }

  String? _nullableTrimmed(String value) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  void _refreshEmployerJobsListCache({
    required String employerUid,
    required JobPosting posting,
  }) {
    final uid = employerUid.trim();
    if (uid.isEmpty) return;
    final cached = EmployerJobPostingsListCache.instance.get(uid) ?? const <JobPosting>[];
    final withoutDuplicate = cached.where((j) => j.id != posting.id).toList();
    EmployerJobPostingsListCache.instance.put(
      uid,
      [posting, ...withoutDuplicate],
    );
    ref.invalidate(employerJobPostingsProvider);
  }

  void _u(JobPostingFormState Function(JobPostingFormState s) mutate) {
    final current = state.valueOrNull ?? JobPostingFormState.initial();
    state = AsyncData(mutate(current));
  }
}
