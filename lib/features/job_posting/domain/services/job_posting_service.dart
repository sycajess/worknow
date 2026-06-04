import '../models/job_posting.dart';

abstract class JobPostingService {
  Future<void> save(JobPosting posting);

  Future<void> archive(String jobId);

  Future<void> unarchive(String jobId);
}

