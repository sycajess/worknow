import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../features/worker_profile/presentation/providers/worker_profile_providers.dart';
import 'media_image_compress.dart';

/// Uploads listing images (company logos, job photos) to Firebase Storage.
class ListingImageStorageService {
  ListingImageStorageService(this._ref);

  final Ref _ref;

  Future<String> uploadBytes({
    required String storagePath,
    required Uint8List bytes,
    String extension = 'jpg',
  }) async {
    final storage = _ref.read(firebaseStorageProvider);
    final refStorage = storage.ref().child(storagePath);
    await refStorage.putData(
      bytes,
      SettableMetadata(contentType: _contentTypeForExtension(extension)),
    );
    return refStorage.getDownloadURL();
  }

  Future<String> pickCompressAndUpload({
    required String storagePathPrefix,
    required ImageSource source,
    void Function(double progress)? onProgress,
  }) async {
    final picker = _ref.read(imagePickerProvider);
    final file = await picker.pickImage(source: source, imageQuality: 95);
    if (file == null) {
      throw const ListingImageUploadCancelledException();
    }

    onProgress?.call(0.15);
    final compressed = await compressProfilePhotoForUpload(
      await file.readAsBytes(),
    );
    onProgress?.call(0.4);

    // Compression always outputs JPEG; keep path extension aligned for Storage rules.
    const ext = 'jpg';
    final path =
        '$storagePathPrefix/${DateTime.now().millisecondsSinceEpoch}.$ext';
    final url = await uploadBytes(
      storagePath: path,
      bytes: compressed,
      extension: ext,
    );
    onProgress?.call(1);
    return url;
  }

  Future<void> deleteStorageUrlIfPresent(String? url) async {
    final trimmed = url?.trim() ?? '';
    if (trimmed.isEmpty) return;
    try {
      await _ref.read(firebaseStorageProvider).refFromURL(trimmed).delete();
    } catch (_) {
      // Best-effort cleanup.
    }
  }

  String _contentTypeForExtension(String extension) {
    switch (extension.toLowerCase()) {
      case 'png':
        return 'image/png';
      case 'webp':
        return 'image/webp';
      case 'jpeg':
      case 'jpg':
      default:
        return 'image/jpeg';
    }
  }
}

class ListingImageUploadCancelledException implements Exception {
  const ListingImageUploadCancelledException();
}

final listingImageStorageServiceProvider = Provider<ListingImageStorageService>(
  ListingImageStorageService.new,
);
