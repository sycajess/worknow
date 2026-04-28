import '../models/job_posting.dart';
import '../models/job_posting_status.dart';

abstract class JobPostingRepository {
  Stream<List<JobPosting>> watchByEmployerUid(String employerUid);

  Future<JobPosting?> fetchById(String jobId);

  Future<void> upsert(JobPosting posting);

  Future<void> updateStatus({
    required String jobId,
    required JobPostingStatus status,
  });
}
