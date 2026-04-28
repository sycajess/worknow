import 'job_posting_status.dart';

class JobPosting {
  const JobPosting({
    required this.id,
    required this.employerUid,
    required this.title,
    required this.role,
    required this.pay,
    required this.schedule,
    required this.location,
    required this.description,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String employerUid;
  final String title;
  final String role;
  final String pay;
  final String schedule;
  final String location;
  final String description;
  final JobPostingStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
}
