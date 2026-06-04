import 'dart:async';
import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/media/media_upload_limits.dart';
import '../../presentation/providers/worker_profile_providers.dart';

/// Uploads worker profile documents (CV, etc.) to Firebase Storage.
class WorkerProfileDocumentUploadService {
  WorkerProfileDocumentUploadService(this._ref);

  final Ref _ref;

  Future<Map<String, dynamic>> uploadDocument({
    required String uid,
    required Uint8List bytes,
    required String fileName,
    void Function(double progress)? onProgress,
  }) async {
    if (bytes.length > MediaUploadLimits.maxChatDocumentBytes) {
      throw WorkerProfileDocumentTooLargeException(
        maxBytes: MediaUploadLimits.maxChatDocumentBytes,
      );
    }

    final storage = _ref.read(firebaseStorageProvider);
    final safeName = fileName.trim().isEmpty ? 'resume' : fileName.trim();
    final ext = _extension(safeName);
    final path =
        'worker_profiles/$uid/documents/${DateTime.now().millisecondsSinceEpoch}.$ext';
    final refStorage = storage.ref().child(path);
    final task = refStorage.putData(
      bytes,
      SettableMetadata(contentType: _contentTypeForExtension(ext)),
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
      final url = await refStorage.getDownloadURL();
      return <String, dynamic>{
        'url': url,
        'name': safeName,
        'sizeBytes': bytes.length,
        'uploadedAtMs': DateTime.now().millisecondsSinceEpoch,
      };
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
    if (idx == -1 || idx == fileName.length - 1) return 'pdf';
    final ext = fileName.substring(idx + 1).toLowerCase();
    const allowed = {'pdf', 'doc', 'docx', 'txt'};
    return allowed.contains(ext) ? ext : 'pdf';
  }

  String _contentTypeForExtension(String extension) {
    switch (extension) {
      case 'doc':
        return 'application/msword';
      case 'docx':
        return 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
      case 'txt':
        return 'text/plain';
      case 'pdf':
      default:
        return 'application/pdf';
    }
  }
}

class WorkerProfileDocumentTooLargeException implements Exception {
  WorkerProfileDocumentTooLargeException({required this.maxBytes});

  final int maxBytes;
}

final workerProfileDocumentUploadServiceProvider =
    Provider<WorkerProfileDocumentUploadService>(
  WorkerProfileDocumentUploadService.new,
);
