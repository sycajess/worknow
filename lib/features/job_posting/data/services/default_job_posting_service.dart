import '../../domain/models/job_posting.dart';
import '../../domain/models/job_posting_status.dart';
import '../../domain/repositories/job_posting_repository.dart';
import '../../domain/services/job_posting_service.dart';

class DefaultJobPostingService implements JobPostingService {
  DefaultJobPostingService(this._repository);

  final JobPostingRepository _repository;

  @override
  Future<void> save(JobPosting posting) => _repository.upsert(posting);

  @override
  Future<void> archive(String jobId) => _repository.updateStatus(
        jobId: jobId,
        status: JobPostingStatus.archived,
      );

  @override
  Future<void> unarchive(String jobId) => _repository.updateStatus(
        jobId: jobId,
        status: JobPostingStatus.active,
      );
}

