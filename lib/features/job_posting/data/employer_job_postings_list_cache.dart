import '../domain/models/job_posting.dart';
import '../domain/models/job_posting_status.dart';

/// In-memory cache of an employer's job list for fast Jobs tab reopen.
final class EmployerJobPostingsListCache {
  EmployerJobPostingsListCache._();

  static final EmployerJobPostingsListCache instance =
      EmployerJobPostingsListCache._();

  static const Duration ttl = Duration(minutes: 15);

  final Map<String, _Entry> _entries = <String, _Entry>{};

  List<JobPosting>? get(String employerUid) {
    final entry = _entries[employerUid.trim()];
    if (entry == null) return null;
    if (DateTime.now().difference(entry.insertedAt) > ttl) {
      _entries.remove(employerUid.trim());
      return null;
    }
    return List<JobPosting>.from(entry.jobs);
  }

  void put(String employerUid, List<JobPosting> jobs) {
    final uid = employerUid.trim();
    if (uid.isEmpty) return;
    _entries[uid] = _Entry(
      jobs: List<JobPosting>.from(jobs),
      insertedAt: DateTime.now(),
    );
  }

  void clearForEmployer(String employerUid) {
    _entries.remove(employerUid.trim());
  }

  /// Keeps closed jobs visible in the Jobs tab while Firestore catches up.
  void patchJobStatus(
    String employerUid,
    String jobId,
    JobPostingStatus status,
  ) {
    final uid = employerUid.trim();
    final id = jobId.trim();
    if (uid.isEmpty || id.isEmpty) return;
    final cached = get(uid);
    if (cached == null) return;
    final now = DateTime.now();
    put(
      uid,
      cached
          .map(
            (job) => job.id == id
                ? job.copyWith(status: status, updatedAt: now)
                : job,
          )
          .toList(growable: false),
    );
  }
}

class _Entry {
  _Entry({required this.jobs, required this.insertedAt});

  final List<JobPosting> jobs;
  final DateTime insertedAt;
}
