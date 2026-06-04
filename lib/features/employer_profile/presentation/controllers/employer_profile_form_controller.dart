import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/logging/app_logger.dart';
import '../../../../core/errors/user_safe_error.dart';
import '../../../../core/media/listing_image_storage_service.dart';
import '../../../../core/media/media_upload_limits.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../auth/presentation/providers/pending_sign_up_name_provider.dart';
import '../../../worker_profile/presentation/providers/worker_profile_providers.dart';
import '../../domain/models/employer_profile.dart';
import '../models/employer_profile_form_state.dart';
import '../providers/employer_profile_providers.dart';

final employerProfileFormControllerProvider = AutoDisposeAsyncNotifierProvider<
    EmployerProfileFormController, EmployerProfileFormState>(
  EmployerProfileFormController.new,
);

class EmployerProfileFormController
    extends AutoDisposeAsyncNotifier<EmployerProfileFormState> {
  @override
  Future<EmployerProfileFormState> build() async {
    final user = ref.read(authRepositoryProvider).getCurrentUser();
    if (user == null) throw StateError('No authenticated employer user.');
    final profile =
        await ref.read(employerProfileRepositoryProvider).fetchByUid(user.uid);
    if (profile == null) {
      final pending = ref.read(pendingSignUpNamePartsProvider);
      final contactName = pending == null
          ? ''
          : [
              pending.firstName,
              pending.middleName,
              pending.lastName,
            ].where((part) => part.trim().isNotEmpty).join(' ');
      return EmployerProfileFormState.initial().copyWith(
        contactEmail: user.email ?? '',
        contactName: contactName,
      );
    }
    return EmployerProfileFormState(
      hasExistingProfile: true,
      companyName: profile.companyName,
      location: profile.location,
      contactName: profile.contactName,
      contactEmail: profile.contactEmail,
      contactPhone: profile.contactPhone,
      description: profile.description,
      documents: List<Map<String, dynamic>>.from(profile.documents),
      logoUrl: profile.logoUrl ?? '',
    );
  }

  void updateCompanyName(String value) => _u((s) => s.copyWith(companyName: value));
  void updateLocation(String value) => _u((s) => s.copyWith(location: value));
  void updateContactName(String value) => _u((s) => s.copyWith(contactName: value));
  void updateContactEmail(String value) => _u((s) => s.copyWith(contactEmail: value));
  void updateContactPhone(String value) => _u((s) => s.copyWith(contactPhone: value));
  void updateDescription(String value) => _u((s) => s.copyWith(description: value));

  Future<void> uploadLogo(ImageSource source) async {
    final current = state.valueOrNull;
    if (current == null) return;

    final user = ref.read(authRepositoryProvider).getCurrentUser();
    if (user == null) return;

    _u(
      (s) => s.copyWith(
        isUploadingLogo: true,
        logoUploadProgress: 0,
        clearLogoErrorMessage: true,
      ),
    );

    try {
      final storage = ref.read(listingImageStorageServiceProvider);
      final previousUrl = current.logoUrl.trim();
      final url = await storage.pickCompressAndUpload(
        storagePathPrefix: 'employer_profiles/${user.uid}/logo',
        source: source,
        onProgress: (progress) =>
            _u((s) => s.copyWith(logoUploadProgress: progress)),
      );
      _u(
        (s) => s.copyWith(
          logoUrl: url,
          isUploadingLogo: false,
          logoUploadProgress: 1,
        ),
      );
      if (previousUrl.isNotEmpty && previousUrl != url) {
        await storage.deleteStorageUrlIfPresent(previousUrl);
      }
    } on ListingImageUploadCancelledException {
      _u((s) => s.copyWith(isUploadingLogo: false, logoUploadProgress: 0));
    } catch (error, stackTrace) {
      appLogger.e(
        'employer_profile logo upload failed',
        error: error,
        stackTrace: stackTrace,
      );
      _u(
        (s) => s.copyWith(
          isUploadingLogo: false,
          logoUploadProgress: 0,
          logoErrorMessage: userSafeErrorMessage(
            fallbackMessage: 'Logo upload failed. Please try again.',
            context: 'employer_profile_logo_upload',
            error: error,
            stackTrace: stackTrace,
          ),
        ),
      );
    }
  }

  Future<void> removeLogo() async {
    final current = state.valueOrNull;
    if (current == null) return;
    final previousUrl = current.logoUrl.trim();
    _u((s) => s.copyWith(logoUrl: '', clearLogoErrorMessage: true));
    if (previousUrl.isNotEmpty) {
      await ref
          .read(listingImageStorageServiceProvider)
          .deleteStorageUrlIfPresent(previousUrl);
    }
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
        _u(
          (s) => s.copyWith(
            documentErrorMessage:
                'This document is too large (max ${MediaUploadLimits.formatMegabytes(MediaUploadLimits.maxChatDocumentBytes)} MB).',
          ),
        );
        return;
      }

      _u(
        (s) => s.copyWith(
          isUploadingDocument: true,
          documentUploadProgress: 0,
          clearDocumentErrorMessage: true,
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
          'employer_profiles/${user.uid}/documents/${DateTime.now().millisecondsSinceEpoch}.$ext';
      final refStorage = storage.ref().child(path);
      final uploadTask = refStorage.putData(bytes);
      uploadTask.snapshotEvents.listen((snapshot) {
        final total = snapshot.totalBytes == 0 ? 1 : snapshot.totalBytes;
        _u(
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
      _u(
        (s) => s.copyWith(
          documents: [...s.documents, entry],
          isUploadingDocument: false,
          documentUploadProgress: 1,
        ),
      );
    } catch (error, stackTrace) {
      appLogger.e(
        'media_upload employer_profile_document failed',
        error: error,
        stackTrace: stackTrace,
      );
      _u(
        (s) => s.copyWith(
          isUploadingDocument: false,
          documentUploadProgress: 0,
          documentErrorMessage: userSafeErrorMessage(
            fallbackMessage: 'Document upload failed. Please try again.',
            context: 'employer_profile_document_upload',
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
        // Best-effort delete.
      }
    }
    final next = [...current.documents]..removeAt(index);
    _u((s) => s.copyWith(documents: next));
  }

  Future<bool> saveOrUpdate() async {
    final current = state.valueOrNull;
    if (current == null) return false;

    try {
      final user = ref.read(authRepositoryProvider).getCurrentUser();
      if (user == null) throw StateError('No authenticated employer user.');
      final repository = ref.read(employerProfileRepositoryProvider);
      final existing = await repository.fetchByUid(user.uid);
      final now = DateTime.now();
      await repository.upsert(
        EmployerProfile(
          uid: user.uid,
          companyName: current.companyName.trim(),
          location: current.location.trim(),
          contactName: current.contactName.trim(),
          contactEmail: current.contactEmail.trim(),
          contactPhone: current.contactPhone.trim(),
          description: current.description.trim(),
          createdAt: existing?.createdAt ?? now,
          updatedAt: now,
          documents: List<Map<String, dynamic>>.from(current.documents),
          logoUrl: _nullableTrimmed(current.logoUrl),
          showcasePhotoUrls: existing?.showcasePhotoUrls ?? const <String>[],
          showcaseVideoUrls: existing?.showcaseVideoUrls ?? const <String>[],
        ),
      );
      ref.invalidate(employerProfileByCurrentUserProvider);
      state = AsyncData(current.copyWith(hasExistingProfile: true));
      return true;
    } catch (error, stackTrace) {
      appLogger.e(
        'employer_profile save failed',
        error: error,
        stackTrace: stackTrace,
      );
      state = AsyncData(current);
      return false;
    }
  }

  String? _nullableTrimmed(String value) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  String _fileExtension(String fileName, {required String fallback}) {
    final idx = fileName.lastIndexOf('.');
    if (idx == -1 || idx == fileName.length - 1) {
      return fallback;
    }
    return fileName.substring(idx + 1).toLowerCase();
  }

  void _u(EmployerProfileFormState Function(EmployerProfileFormState s) mutate) {
    final current = state.valueOrNull ?? EmployerProfileFormState.initial();
    state = AsyncData(mutate(current));
  }
}

