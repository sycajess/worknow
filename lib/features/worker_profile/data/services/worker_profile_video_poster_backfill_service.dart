import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_providers.dart';
import '../../domain/models/worker_profile.dart';
import '../../presentation/providers/worker_profile_providers.dart';
import 'worker_profile_photo_storage_service.dart';

final workerProfileVideoPosterBackfillProvider =
    Provider<WorkerProfileVideoPosterBackfillService>(
  (ref) => WorkerProfileVideoPosterBackfillService(ref),
);

class WorkerProfileVideoPosterBackfillService {
  WorkerProfileVideoPosterBackfillService(this._ref);

  final Ref _ref;
  final Set<String> _inFlightProfileIds = <String>{};

  Future<void> backfillMissingPostersForProfile(WorkerProfile profile) async {
    final uid = profile.uid.trim();
    if (uid.isEmpty || _inFlightProfileIds.contains(uid)) return;

    final authUid = _ref.read(authRepositoryProvider).getCurrentUser()?.uid;
    if (authUid == null || authUid.trim() != uid) return;

    final videos = profile.showcaseVideoUrls.isNotEmpty
        ? profile.showcaseVideoUrls
        : (profile.videoUrl?.trim().isNotEmpty == true
            ? <String>[profile.videoUrl!.trim()]
            : const <String>[]);
    if (videos.isEmpty) return;

    final posters = List<String>.from(profile.showcaseVideoPosterUrls);
    final missingIndices = <int>[];
    for (var i = 0; i < videos.length; i++) {
      final video = videos[i].trim();
      if (video.isEmpty) continue;
      final poster = i < posters.length ? posters[i].trim() : '';
      if (poster.isEmpty) missingIndices.add(i);
    }
    if (missingIndices.isEmpty) return;

    _inFlightProfileIds.add(uid);
    try {
      final storage = _ref.read(workerProfilePhotoStorageServiceProvider);
      final firestore = _ref.read(firebaseFirestoreProvider);
      var changed = false;

      for (final index in missingIndices) {
        final videoUrl = videos[index].trim();
        final posterUrl = await storage.backfillPosterForVideoUrl(
          uid: uid,
          videoUrl: videoUrl,
        );
        if (posterUrl == null || posterUrl.trim().isEmpty) continue;
        while (posters.length <= index) {
          posters.add('');
        }
        posters[index] = posterUrl.trim();
        changed = true;
      }

      if (!changed) return;

      await firestore.collection('worker_profiles').doc(uid).set({
        'showcaseVideoPosterUrls': posters.take(videos.length).toList(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      _ref.invalidate(workerProfileByCurrentUserProvider);
    } finally {
      _inFlightProfileIds.remove(uid);
    }
  }
}
