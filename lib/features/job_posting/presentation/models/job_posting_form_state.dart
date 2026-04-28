import '../../domain/models/job_posting_status.dart';

class JobPostingFormState {
  const JobPostingFormState({
    required this.jobId,
    required this.isExisting,
    required this.title,
    required this.role,
    required this.pay,
    required this.schedule,
    required this.location,
    required this.description,
    required this.status,
  });

  factory JobPostingFormState.initial({String? jobId}) {
    return JobPostingFormState(
      jobId: jobId,
      isExisting: false,
      title: '',
      role: '',
      pay: '',
      schedule: '',
      location: '',
      description: '',
      status: JobPostingStatus.active,
    );
  }

  final String? jobId;
  final bool isExisting;
  final String title;
  final String role;
  final String pay;
  final String schedule;
  final String location;
  final String description;
  final JobPostingStatus status;

  JobPostingFormState copyWith({
    String? jobId,
    bool? isExisting,
    String? title,
    String? role,
    String? pay,
    String? schedule,
    String? location,
    String? description,
    JobPostingStatus? status,
  }) {
    return JobPostingFormState(
      jobId: jobId ?? this.jobId,
      isExisting: isExisting ?? this.isExisting,
      title: title ?? this.title,
      role: role ?? this.role,
      pay: pay ?? this.pay,
      schedule: schedule ?? this.schedule,
      location: location ?? this.location,
      description: description ?? this.description,
      status: status ?? this.status,
    );
  }
}
