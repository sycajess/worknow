import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/firestore/firestore_snapshot_watch.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/mappers/job_posting_mapper.dart';
import '../../data/repositories/firebase_job_posting_repository.dart';
import '../../data/services/default_job_posting_service.dart';
import '../../data/employer_job_postings_list_cache.dart';
import '../../data/watch_employer_job_postings.dart';
import '../../domain/models/job_posting.dart';
import '../../domain/models/job_posting_status.dart';
import '../../domain/repositories/job_posting_repository.dart';
import '../../domain/services/job_posting_service.dart';

class JobEngagementInfo {
  const JobEngagementInfo({
    required this.likesCount,
    required this.matchesCount,
  });

  final int likesCount;
  final int matchesCount;
}

final jobPostingRepositoryProvider = Provider<JobPostingRepository>(
  (ref) => FirebaseJobPostingRepository(ref.watch(firebaseFirestoreProvider)),
);

final jobPostingServiceProvider = Provider<JobPostingService>(
  (ref) => DefaultJobPostingService(ref.watch(jobPostingRepositoryProvider)),
);

final employerJobPostingsProvider = StreamProvider<List<JobPosting>>((ref) {
  final auth = ref.watch(authStateChangesProvider);
  final user = auth.valueOrNull;
  if (user == null) {
    // Do not emit [] on logout — that stale value was sticking after re-login.
    return const Stream.empty();
  }

  ref.listen(authStateChangesProvider, (previous, next) {
    final prevUid = previous?.valueOrNull?.uid;
    final nextUid = next.valueOrNull?.uid;
    if (prevUid != nextUid) {
      if (prevUid != null && prevUid.isNotEmpty) {
        EmployerJobPostingsListCache.instance.clearForEmployer(prevUid);
      }
      if (nextUid != null && nextUid.isNotEmpty) {
        EmployerJobPostingsListCache.instance.clearForEmployer(nextUid);
      }
      ref.invalidateSelf();
    }
  });

  return watchEmployerJobPostingsWithCache(
    repository: ref.watch(jobPostingRepositoryProvider),
    employerUid: user.uid,
  );
});

/// Streams all active job postings, ordered by most recently updated.
/// Used by worker-side discovery surfaces.
final activeJobPostingsProvider = StreamProvider<List<JobPosting>>((ref) {
  final firestore = ref.watch(firebaseFirestoreProvider);
  return firestoreMapQuery<List<JobPosting>>(
    query: firestore
        .collection('job_postings')
        .where('status', isEqualTo: JobPostingStatus.active.value)
        .orderBy('updatedAt', descending: true),
    mapper: (snapshot) => snapshot.docs
        .map((doc) => JobPostingMapper.fromMap(doc.data(), id: doc.id))
        .toList(growable: false),
  );
});

final jobPostingByIdProvider = FutureProvider.family<JobPosting?, String>(
  (ref, jobId) => ref.watch(jobPostingRepositoryProvider).fetchById(jobId),
);

final jobEngagementInfoProvider =
    StreamProvider.family<JobEngagementInfo, String>((ref, jobId) {
  final firestore = ref.watch(firebaseFirestoreProvider);
  final trimmedJobId = jobId.trim();
  if (trimmedJobId.isEmpty) {
    return Stream.value(
      const JobEngagementInfo(likesCount: 0, matchesCount: 0),
    );
  }

  final likesQuery = firestore
      .collection('swipe_actions')
      .where('jobId', isEqualTo: trimmedJobId)
      .where('action', isEqualTo: 'like');
  final matchesQuery = firestore
      .collection('matches')
      .where('jobId', isEqualTo: trimmedJobId);

  return Stream.multi((controller) {
    var likesCount = 0;
    var matchesCount = 0;

    void emit() {
      if (controller.isClosed) return;
      controller.add(
        JobEngagementInfo(
          likesCount: likesCount,
          matchesCount: matchesCount,
        ),
      );
    }

    final likesSub = likesQuery.snapshots().listen(
      (snapshot) {
        likesCount = snapshot.docs.length;
        emit();
      },
      onError: controller.addError,
    );
    final matchesSub = matchesQuery.snapshots().listen(
      (snapshot) {
        matchesCount = snapshot.docs.length;
        emit();
      },
      onError: controller.addError,
    );

    controller.onCancel = () {
      likesSub.cancel();
      matchesSub.cancel();
    };
  });
});
