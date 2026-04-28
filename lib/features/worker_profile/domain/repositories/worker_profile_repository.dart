import '../models/worker_profile.dart';

abstract class WorkerProfileRepository {
  Future<WorkerProfile?> fetchByUid(String uid);

  Future<void> upsert(WorkerProfile profile);
}
