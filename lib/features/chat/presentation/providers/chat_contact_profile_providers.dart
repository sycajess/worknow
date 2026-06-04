import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../employer_profile/domain/models/employer_profile.dart';
import '../../../employer_profile/presentation/providers/employer_profile_providers.dart';
import '../../../job_posting/domain/models/job_posting.dart';
import '../../../job_posting/presentation/providers/job_posting_providers.dart';
import '../../../worker_profile/domain/models/worker_profile.dart';
import '../../../worker_profile/presentation/providers/worker_profile_providers.dart';

@immutable
class ChatContactDetailsKey {
  const ChatContactDetailsKey({
    required this.matchId,
    required this.workerUid,
    required this.employerUid,
  });

  final String matchId;
  final String workerUid;
  final String employerUid;

  @override
  bool operator ==(Object other) {
    return other is ChatContactDetailsKey &&
        other.matchId == matchId &&
        other.workerUid == workerUid &&
        other.employerUid == employerUid;
  }

  @override
  int get hashCode => Object.hash(matchId, workerUid, employerUid);
}

class ChatContactDetails {
  const ChatContactDetails({
    this.worker,
    this.employer,
    this.job,
  });

  final WorkerProfile? worker;
  final EmployerProfile? employer;
  final JobPosting? job;
}

final chatContactDetailsProvider =
    FutureProvider.family<ChatContactDetails, ChatContactDetailsKey>(
  (ref, key) async {
    var workerUid = key.workerUid.trim();
    var employerUid = key.employerUid.trim();
    var jobId = '';

    final matchId = key.matchId.trim();
    if (matchId.isNotEmpty) {
      final snap = await ref
          .read(firebaseFirestoreProvider)
          .collection('matches')
          .doc(matchId)
          .get();
      final data = snap.data();
      if (data != null) {
        if (workerUid.isEmpty) {
          workerUid = (data['workerUid'] as String? ?? '').trim();
        }
        if (employerUid.isEmpty) {
          employerUid = (data['employerUid'] as String? ?? '').trim();
        }
        jobId = (data['jobId'] as String? ?? '').trim();
      }
    }

    WorkerProfile? worker;
    EmployerProfile? employer;
    JobPosting? job;

    if (workerUid.isNotEmpty) {
      worker = await ref
          .read(workerProfileRepositoryProvider)
          .fetchByUid(workerUid);
    }
    if (employerUid.isNotEmpty) {
      employer = await ref
          .read(employerProfileRepositoryProvider)
          .fetchByUid(employerUid);
    }
    if (jobId.isNotEmpty) {
      job = await ref.read(jobPostingRepositoryProvider).fetchById(jobId);
    }

    return ChatContactDetails(worker: worker, employer: employer, job: job);
  },
);
