import 'dart:async';
import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/media/media_image_compress.dart';
import '../../../worker_profile/presentation/providers/worker_profile_providers.dart';

/// Uploads employer company media to Firebase Storage (`employer_profiles/{uid}/`).
class EmployerCompanyMediaStorageService {
  EmployerCompanyMediaStorageService(this._ref);

  final Ref _ref;

  Future<({Uint8List bytes, String extension})> _pickPhotoBytes({
    required ImageSource source,
  }) async {
    final picker = _ref.read(imagePickerProvider);
    final file = await picker.pickImage(source: source, imageQuality: 95);
    if (file == null) {
      throw const EmployerCompanyMediaCancelledException();
    }
    return (
      bytes: await file.readAsBytes(),
      extension: _extension(file.name),
    );
  }

  Future<String> uploadShowcasePhoto({
    required String uid,
    required Uint8List bytes,
    String extension = 'jpg',
    void Function(double progress)? onProgress,
  }) async {
    final storage = _ref.read(firebaseStorageProvider);
    final path =
        'employer_profiles/$uid/photos/showcase_${DateTime.now().millisecondsSinceEpoch}.$extension';
    final refStorage = storage.ref().child(path);
    final task = refStorage.putData(
      bytes,
      SettableMetadata(contentType: _contentTypeForExtension(extension)),
    );

    StreamSubscription<TaskSnapshot>? subscription;
    subscription = task.snapshotEvents.listen((snapshot) {
      final total = snapshot.totalBytes;
      if (total > 0) {
        onProgress?.call(snapshot.bytesTransferred / total);
      }
    });

    try {
      await task;
      onProgress?.call(1);
      return refStorage.getDownloadURL();
    } finally {
      await subscription.cancel();
    }
  }

  Future<String> pickAndUploadShowcasePhoto({
    required String uid,
    required ImageSource source,
    void Function(double progress)? onProgress,
  }) async {
    onProgress?.call(0.05);
    final picked = await _pickPhotoBytes(source: source);
    onProgress?.call(0.15);
    final compressed = await compressProfilePhotoForUpload(picked.bytes);
    onProgress?.call(0.25);
    return uploadShowcasePhoto(
      uid: uid,
      bytes: compressed,
      extension: picked.extension,
      onProgress: (p) => onProgress?.call(0.25 + p * 0.75),
    );
  }

  Future<String> pickAndUploadShowcaseVideo({
    required String uid,
    required ImageSource source,
    void Function(double progress)? onProgress,
  }) async {
    final picker = _ref.read(imagePickerProvider);
    final file = await picker.pickVideo(source: source);
    if (file == null) {
      throw const EmployerCompanyMediaCancelledException();
    }
    onProgress?.call(0.1);
    final bytes = await file.readAsBytes();
    final ext = _videoStorageFileExtension(file.name);
    final storage = _ref.read(firebaseStorageProvider);
    final path =
        'employer_profiles/$uid/videos/${DateTime.now().millisecondsSinceEpoch}.$ext';
    final refStorage = storage.ref().child(path);
    final task = refStorage.putData(
      bytes,
      SettableMetadata(contentType: _contentTypeForVideoExtension(ext)),
    );
    StreamSubscription<TaskSnapshot>? subscription;
    subscription = task.snapshotEvents.listen((snapshot) {
      final total = snapshot.totalBytes;
      if (total > 0) {
        onProgress?.call(snapshot.bytesTransferred / total);
      }
    });
    try {
      await task;
      onProgress?.call(1);
      return refStorage.getDownloadURL();
    } finally {
      await subscription.cancel();
    }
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

  String _extension(String fileName) {
    final idx = fileName.lastIndexOf('.');
    if (idx == -1 || idx == fileName.length - 1) return 'jpg';
    final ext = fileName.substring(idx + 1).toLowerCase();
    return ext == 'jpeg' || ext == 'png' || ext == 'webp' ? ext : 'jpg';
  }

  String _videoStorageFileExtension(String fileName) {
    final idx = fileName.lastIndexOf('.');
    if (idx == -1 || idx == fileName.length - 1) {
      return 'mp4';
    }
    switch (fileName.substring(idx + 1).toLowerCase()) {
      case 'mov':
        return 'mov';
      case 'mp4':
      case 'm4v':
      case 'mpeg':
      case 'mpg':
        return 'mp4';
      default:
        return 'mp4';
    }
  }

  String _contentTypeForVideoExtension(String extension) {
    switch (extension.toLowerCase()) {
      case 'mov':
        return 'video/quicktime';
      case 'mp4':
      default:
        return 'video/mp4';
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

class EmployerCompanyMediaCancelledException implements Exception {
  const EmployerCompanyMediaCancelledException();
}

final employerCompanyMediaStorageServiceProvider =
    Provider<EmployerCompanyMediaStorageService>(
  EmployerCompanyMediaStorageService.new,
);
