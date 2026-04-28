import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/repositories/firebase_job_posting_repository.dart';
import '../../data/services/default_job_posting_service.dart';
import '../../domain/models/job_posting.dart';
import '../../domain/repositories/job_posting_repository.dart';
import '../../domain/services/job_posting_service.dart';

final jobPostingRepositoryProvider = Provider<JobPostingRepository>(
  (ref) => FirebaseJobPostingRepository(ref.watch(firebaseFirestoreProvider)),
);

final jobPostingServiceProvider = Provider<JobPostingService>(
  (ref) => DefaultJobPostingService(ref.watch(jobPostingRepositoryProvider)),
);

final employerJobPostingsProvider = StreamProvider<List<JobPosting>>(
  (ref) {
    final user = ref.watch(authRepositoryProvider).getCurrentUser();
    if (user == null) {
      return const Stream<List<JobPosting>>.empty();
    }
    return ref.watch(jobPostingRepositoryProvider).watchByEmployerUid(user.uid);
  },
);

final jobPostingByIdProvider = FutureProvider.family<JobPosting?, String>(
  (ref, jobId) => ref.watch(jobPostingRepositoryProvider).fetchById(jobId),
);
