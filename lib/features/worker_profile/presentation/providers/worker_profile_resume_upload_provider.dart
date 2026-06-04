import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/cache/worker_profile_memory_cache.dart';
import '../../../../core/errors/user_safe_error.dart';
import '../../../../core/media/media_upload_limits.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../onboarding/services/cv_resume_autofill_parser.dart';
import '../../../onboarding/services/cv_resume_text_extractor.dart'
    show CvResumeTextExtractor, kCvResumeMaxExtractBytes;
import '../../data/services/worker_profile_document_upload_service.dart';
import '../../domain/models/worker_profile.dart';
import '../services/worker_profile_cv_merge.dart';
import 'worker_profile_providers.dart';

class WorkerProfileResumeUploadState {
  const WorkerProfileResumeUploadState({
    this.isUploading = false,
    this.progress = 0,
    this.errorMessage,
  });

  final bool isUploading;
  final double progress;
  final String? errorMessage;

  WorkerProfileResumeUploadState copyWith({
    bool? isUploading,
    double? progress,
    String? errorMessage,
    bool clearError = false,
  }) {
    return WorkerProfileResumeUploadState(
      isUploading: isUploading ?? this.isUploading,
      progress: progress ?? this.progress,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class WorkerProfileResumePickResult {
  const WorkerProfileResumePickResult({
    required this.success,
    this.parsedFieldCount = 0,
    this.reparsedProfileFields = false,
  });

  final bool success;
  final int parsedFieldCount;
  final bool reparsedProfileFields;
}

final workerProfileResumeUploadProvider =
    NotifierProvider<WorkerProfileResumeUploadNotifier,
        WorkerProfileResumeUploadState>(
  WorkerProfileResumeUploadNotifier.new,
);

class WorkerProfileResumeUploadNotifier
    extends Notifier<WorkerProfileResumeUploadState> {
  @override
  WorkerProfileResumeUploadState build() =>
      const WorkerProfileResumeUploadState();

  Future<WorkerProfileResumePickResult> pickAndUploadResume({
    bool reparseProfileFields = false,
    List<String> suggestedSkills = const <String>[],
  }) async {
    final user = ref.read(authRepositoryProvider).getCurrentUser();
    if (user == null) {
      state = const WorkerProfileResumeUploadState(
        errorMessage: 'Sign in to upload a resume.',
      );
      return const WorkerProfileResumePickResult(success: false);
    }

    state = state.copyWith(isUploading: true, progress: 0.05, clearError: true);

    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['pdf', 'doc', 'docx', 'txt'],
        withData: true,
      );
      if (result == null || result.files.isEmpty) {
        state = const WorkerProfileResumeUploadState();
        return const WorkerProfileResumePickResult(success: false);
      }

      final picked = result.files.single;
      final bytes = picked.bytes;
      if (bytes == null || bytes.isEmpty) {
        state = const WorkerProfileResumeUploadState(
          errorMessage: 'Could not read that file. Try again or use PDF/DOCX.',
        );
        return const WorkerProfileResumePickResult(success: false);
      }

      CvResumeAutofillResult? parsed;
      var parsedFieldCount = 0;
      if (reparseProfileFields) {
        parsed = await _parseResumeBytes(
          bytes: bytes,
          fileName: picked.name,
          suggestedSkills: suggestedSkills,
        );
        if (parsed != null) {
          parsedFieldCount = _countParsedFields(parsed);
        }
      }

      state = state.copyWith(progress: 0.2);

      final ok = await _persistResumeBytes(
        uid: user.uid,
        bytes: bytes,
        fileName: picked.name,
        parsed: parsed,
        reparseProfileFields: reparseProfileFields && parsed != null,
      );

      state = const WorkerProfileResumeUploadState();
      return WorkerProfileResumePickResult(
        success: ok,
        parsedFieldCount: parsedFieldCount,
        reparsedProfileFields: reparseProfileFields && parsed != null && ok,
      );
    } on WorkerProfileDocumentTooLargeException catch (e) {
      state = WorkerProfileResumeUploadState(
        errorMessage:
            'This file is too large (max ${MediaUploadLimits.formatMegabytes(e.maxBytes)} MB).',
      );
      return const WorkerProfileResumePickResult(success: false);
    } catch (error, stackTrace) {
      state = WorkerProfileResumeUploadState(
        errorMessage: userSafeErrorMessage(
          fallbackMessage: 'Could not upload resume. Please try again.',
          context: 'worker_profile_resume_upload',
          error: error,
          stackTrace: stackTrace,
        ),
      );
      return const WorkerProfileResumePickResult(success: false);
    }
  }

  Future<bool> uploadResumeBytes({
    required Uint8List bytes,
    required String fileName,
  }) async {
    final user = ref.read(authRepositoryProvider).getCurrentUser();
    if (user == null) return false;

    state = state.copyWith(isUploading: true, progress: 0.1, clearError: true);
    try {
      final ok = await _persistResumeBytes(
        uid: user.uid,
        bytes: bytes,
        fileName: fileName,
      );
      state = const WorkerProfileResumeUploadState();
      return ok;
    } catch (error, stackTrace) {
      state = WorkerProfileResumeUploadState(
        errorMessage: userSafeErrorMessage(
          fallbackMessage: 'Could not upload resume. Please try again.',
          context: 'worker_profile_resume_upload',
          error: error,
          stackTrace: stackTrace,
        ),
      );
      return false;
    }
  }

  Future<bool> _persistResumeBytes({
    required String uid,
    required Uint8List bytes,
    required String fileName,
    CvResumeAutofillResult? parsed,
    bool reparseProfileFields = false,
  }) async {
    final uploadService = ref.read(workerProfileDocumentUploadServiceProvider);
    final entry = await uploadService.uploadDocument(
      uid: uid,
      bytes: bytes,
      fileName: fileName,
      onProgress: (p) => state = state.copyWith(progress: 0.2 + p * 0.75),
    );

    final repo = ref.read(workerProfileRepositoryProvider);
    final existing = WorkerProfileMemoryCache.instance.get(uid) ??
        await repo.fetchByUid(uid);
    final now = DateTime.now();

    for (final doc in existing?.documents ?? const <Map<String, dynamic>>[]) {
      await uploadService.deleteStorageUrlIfPresent(doc['url'] as String?);
    }

    WorkerProfile updated;
    if (existing != null) {
      updated = existing.copyWith(
        documents: [entry],
        updatedAt: now,
      );
      if (reparseProfileFields && parsed != null) {
        updated = mergeCvAutofillIntoWorkerProfile(updated, parsed);
      }
    } else {
      updated = WorkerProfile(
        uid: uid,
        firstName: parsed?.firstName?.trim() ?? '',
        middleName: parsed?.middleName?.trim() ?? '',
        lastName: parsed?.lastName?.trim() ?? '',
        roleInterests: const <String>[],
        skills: parsed != null
            ? <String>{
                ...parsed.matchedSuggestedSkills,
                ...parsed.extraSkillPhrases,
              }.toList(growable: false)
            : const <String>[],
        availability: parsed?.availability?.trim() ?? '',
        location: parsed?.location?.trim() ?? '',
        photoUrl: null,
        videoUrl: null,
        showcaseVideoUrls: const <String>[],
        createdAt: now,
        updatedAt: now,
        isReadyNow: false,
        activatedAt: null,
        expiresAt: null,
        documents: [entry],
      );
    }

    WorkerProfileMemoryCache.instance.put(uid, updated);
    await repo.upsert(updated);
    ref.invalidate(workerProfileByCurrentUserProvider);
    return true;
  }

  Future<CvResumeAutofillResult?> _parseResumeBytes({
    required Uint8List bytes,
    required String fileName,
    required List<String> suggestedSkills,
  }) async {
    if (bytes.length > kCvResumeMaxExtractBytes) {
      state = const WorkerProfileResumeUploadState(
        errorMessage: 'File is too large. Maximum size is 8 MB.',
      );
      return null;
    }
    final text = await CvResumeTextExtractor.extractPlainText(
      bytes: bytes,
      fileName: fileName,
    );
    if (text == null || text.trim().isEmpty) {
      state = const WorkerProfileResumeUploadState(
        errorMessage:
            'No readable text found. Resume was not used to update profile fields.',
      );
      return null;
    }
    return CvResumeAutofillParser.parse(
      text,
      suggestedSkills: suggestedSkills,
    );
  }

  int _countParsedFields(CvResumeAutofillResult result) {
    var count = 0;
    if (result.firstName?.trim().isNotEmpty == true) count++;
    if (result.middleName?.trim().isNotEmpty == true) count++;
    if (result.lastName?.trim().isNotEmpty == true) count++;
    if (result.location?.trim().isNotEmpty == true) count++;
    if (result.availability?.trim().isNotEmpty == true) count++;
    count += result.matchedSuggestedSkills.length;
    count += result.extraSkillPhrases.length;
    return count;
  }
}
