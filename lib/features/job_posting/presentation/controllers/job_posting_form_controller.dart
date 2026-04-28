import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_providers.dart';
import '../../domain/models/job_posting.dart';
import '../../domain/models/job_posting_status.dart';
import '../models/job_posting_form_state.dart';
import '../providers/job_posting_providers.dart';

final jobPostingFormControllerProvider = AutoDisposeAsyncNotifierProviderFamily<
    JobPostingFormController, JobPostingFormState, String?>(
  JobPostingFormController.new,
);

class JobPostingFormController
    extends AutoDisposeFamilyAsyncNotifier<JobPostingFormState, String?> {
  @override
  Future<JobPostingFormState> build(String? jobId) async {
    if (jobId == null || jobId.trim().isEmpty) {
      return JobPostingFormState.initial();
    }
    final posting = await ref.read(jobPostingRepositoryProvider).fetchById(jobId);
    if (posting == null) {
      return JobPostingFormState.initial(jobId: jobId);
    }
    return JobPostingFormState(
      jobId: posting.id,
      isExisting: true,
      title: posting.title,
      role: posting.role,
      pay: posting.pay,
      schedule: posting.schedule,
      location: posting.location,
      description: posting.description,
      status: posting.status,
    );
  }

  void updateTitle(String value) => _u((s) => s.copyWith(title: value));
  void updateRole(String value) => _u((s) => s.copyWith(role: value));
  void updatePay(String value) => _u((s) => s.copyWith(pay: value));
  void updateSchedule(String value) => _u((s) => s.copyWith(schedule: value));
  void updateLocation(String value) => _u((s) => s.copyWith(location: value));
  void updateDescription(String value) => _u((s) => s.copyWith(description: value));

  Future<bool> save() async {
    final current = state.valueOrNull;
    if (current == null) return false;

    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final user = ref.read(authRepositoryProvider).getCurrentUser();
      if (user == null) throw StateError('No authenticated employer user.');
      final now = DateTime.now();
      final jobId =
          current.jobId ?? ref.read(firebaseFirestoreProvider).collection('job_postings').doc().id;

      final existing =
          current.isExisting ? await ref.read(jobPostingRepositoryProvider).fetchById(jobId) : null;

      final posting = JobPosting(
        id: jobId,
        employerUid: user.uid,
        title: current.title.trim(),
        role: current.role.trim(),
        pay: current.pay.trim(),
        schedule: current.schedule.trim(),
        location: current.location.trim(),
        description: current.description.trim(),
        status: existing?.status ?? JobPostingStatus.active,
        createdAt: existing?.createdAt ?? now,
        updatedAt: now,
      );
      await ref.read(jobPostingServiceProvider).save(posting);
      return current.copyWith(
        jobId: jobId,
        isExisting: true,
        status: posting.status,
      );
    });
    return !state.hasError;
  }

  Future<bool> archive() async {
    final current = state.valueOrNull;
    final jobId = current?.jobId;
    if (jobId == null) return false;

    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(jobPostingServiceProvider).archive(jobId);
      return current!.copyWith(status: JobPostingStatus.archived);
    });
    return !state.hasError;
  }

  Future<bool> unarchive() async {
    final current = state.valueOrNull;
    final jobId = current?.jobId;
    if (jobId == null) return false;

    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(jobPostingServiceProvider).unarchive(jobId);
      return current!.copyWith(status: JobPostingStatus.active);
    });
    return !state.hasError;
  }

  void _u(JobPostingFormState Function(JobPostingFormState s) mutate) {
    final current = state.valueOrNull ?? JobPostingFormState.initial();
    state = AsyncData(mutate(current));
  }
}
