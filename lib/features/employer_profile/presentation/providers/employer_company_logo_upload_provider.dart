import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/cache/employer_profile_memory_cache.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../../core/media/listing_image_storage_service.dart';
import 'employer_profile_providers.dart';

class EmployerCompanyLogoUploadState {
  const EmployerCompanyLogoUploadState({this.isUploading = false});

  final bool isUploading;

  EmployerCompanyLogoUploadState copyWith({bool? isUploading}) {
    return EmployerCompanyLogoUploadState(
      isUploading: isUploading ?? this.isUploading,
    );
  }
}

final employerCompanyLogoUploadProvider =
    NotifierProvider<EmployerCompanyLogoUploadNotifier,
        EmployerCompanyLogoUploadState>(
  EmployerCompanyLogoUploadNotifier.new,
);

class EmployerCompanyLogoUploadNotifier
    extends Notifier<EmployerCompanyLogoUploadState> {
  @override
  EmployerCompanyLogoUploadState build() => const EmployerCompanyLogoUploadState();

  Future<bool> uploadLogo(ImageSource source) async {
    final user = ref.read(authRepositoryProvider).getCurrentUser();
    if (user == null) return false;

    final repo = ref.read(employerProfileRepositoryProvider);
    var profile = EmployerProfileMemoryCache.instance.get(user.uid) ??
        await repo.fetchByUid(user.uid);
    if (profile == null) return false;

    state = state.copyWith(isUploading: true);
    try {
      final storage = ref.read(listingImageStorageServiceProvider);
      final previous = profile.logoUrl?.trim() ?? '';
      final url = await storage.pickCompressAndUpload(
        storagePathPrefix: 'employer_profiles/${user.uid}/logo',
        source: source,
      );
      profile = profile.copyWith(
        logoUrl: url,
        updatedAt: DateTime.now(),
      );
      EmployerProfileMemoryCache.instance.put(user.uid, profile);
      await repo.upsert(profile);
      ref.invalidate(employerProfileByCurrentUserProvider);
      if (previous.isNotEmpty && previous != url) {
        await storage.deleteStorageUrlIfPresent(previous);
      }
      return true;
    } on ListingImageUploadCancelledException {
      return false;
    } catch (_) {
      return false;
    } finally {
      state = state.copyWith(isUploading: false);
    }
  }
}
