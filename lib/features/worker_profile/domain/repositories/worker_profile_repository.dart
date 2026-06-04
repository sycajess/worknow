import '../models/worker_profile.dart';

abstract class WorkerProfileRepository {
  Future<WorkerProfile?> fetchByUid(String uid);

  Future<void> upsert(WorkerProfile profile);

  /// Saves [photoUrl] to Firestore (creates a minimal profile if none exists).
  ///
  /// Pass [knownProfile] when already loaded to skip an extra Firestore read.
  Future<void> updatePhotoUrl({
    required String uid,
    required String? photoUrl,
    WorkerProfile? knownProfile,
  });

  Future<void> setReadyNowStatus({required String uid, required bool enabled});
}

