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
    required this.requiredSkills,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.sector,
    this.imageUrl,
  });

  final String id;
  final String employerUid;
  final String title;
  final String role;
  final String pay;
  final String schedule;
  final String location;
  final String description;
  final String requiredSkills;
  final JobPostingStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Canonical sector id (e.g. 'hospitality', 'care', 'retail').
  /// Optional — used for sector-specific filtering in discovery.
  final String? sector;

  /// Optional cover image for this job. Falls back to employer [logoUrl].
  final String? imageUrl;

  JobPosting copyWith({
    JobPostingStatus? status,
    DateTime? updatedAt,
  }) {
    return JobPosting(
      id: id,
      employerUid: employerUid,
      title: title,
      role: role,
      pay: pay,
      schedule: schedule,
      location: location,
      description: description,
      requiredSkills: requiredSkills,
      status: status ?? this.status,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      sector: sector,
      imageUrl: imageUrl,
    );
  }
}
