import 'dart:async';

import '../domain/models/job_posting.dart';
import '../domain/repositories/job_posting_repository.dart';
import 'employer_job_postings_list_cache.dart';

/// Live employer jobs: cached emit → server seed when cold → Firestore updates.
Stream<List<JobPosting>> watchEmployerJobPostingsWithCache({
  required JobPostingRepository repository,
  required String employerUid,
}) {
  final uid = employerUid.trim();
  if (uid.isEmpty) {
    return Stream.value(const <JobPosting>[]);
  }

  final cached = EmployerJobPostingsListCache.instance.get(uid);

  Stream<List<JobPosting>> live() {
    return repository.watchByEmployerUid(uid).map((jobs) {
      EmployerJobPostingsListCache.instance.put(uid, jobs);
      return jobs;
    });
  }

  return Stream.multi((controller) {
    StreamSubscription<List<JobPosting>>? subscription;
    var liveStarted = false;

    void attachLive() {
      if (liveStarted || controller.isClosed) return;
      liveStarted = true;
      subscription = live().listen(
        controller.add,
        onError: controller.addError,
      );
    }

    Future<void> seedIfNeeded() async {
      if (cached != null && cached.isNotEmpty) {
        attachLive();
        return;
      }

      try {
        final jobs = await repository.fetchByEmployerUid(uid, forceServer: true);
        EmployerJobPostingsListCache.instance.put(uid, jobs);
        if (!controller.isClosed) {
          controller.add(jobs);
        }
      } catch (error, stackTrace) {
        if (!controller.isClosed) {
          controller.addError(error, stackTrace);
        }
      } finally {
        attachLive();
      }
    }

    controller.add(cached ?? const <JobPosting>[]);
    unawaited(seedIfNeeded());

    controller.onCancel = () {
      subscription?.cancel();
    };
  });
}

/// Forces a fresh employer jobs read (pull-to-refresh / after publish).
Future<List<JobPosting>> refreshEmployerJobPostings({
  required JobPostingRepository repository,
  required String employerUid,
}) async {
  final uid = employerUid.trim();
  final jobs = await repository.fetchByEmployerUid(uid, forceServer: true);
  EmployerJobPostingsListCache.instance.put(uid, jobs);
  return jobs;
}
