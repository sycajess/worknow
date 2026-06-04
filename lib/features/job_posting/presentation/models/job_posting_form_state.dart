import '../../domain/models/job_posting_status.dart';

class JobPostingFormState {
  const JobPostingFormState({
    required this.jobId,
    required this.isExisting,
    this.createdAt,
    this.isSaving = false,
    required this.title,
    required this.role,
    required this.pay,
    required this.schedule,
    required this.location,
    required this.description,
    required this.requiredSkills,
    required this.status,
    this.sector,
    this.imageUrl = '',
    this.isUploadingImage = false,
    this.imageUploadProgress = 0,
    this.imageErrorMessage,
  });

  factory JobPostingFormState.initial({String? jobId}) {
    return JobPostingFormState(
      jobId: jobId,
      isExisting: false,
      createdAt: null,
      isSaving: false,
      title: '',
      role: '',
      pay: '',
      schedule: '',
      location: '',
      description: '',
      requiredSkills: '',
      status: JobPostingStatus.active,
      sector: null,
      imageUrl: '',
      isUploadingImage: false,
      imageUploadProgress: 0,
      imageErrorMessage: null,
    );
  }

  final String? jobId;
  final bool isExisting;
  final DateTime? createdAt;
  final bool isSaving;
  final String title;
  final String role;
  final String pay;
  final String schedule;
  final String location;
  final String description;
  final String requiredSkills;
  final JobPostingStatus status;
  final String? sector;
  final String imageUrl;
  final bool isUploadingImage;
  final double imageUploadProgress;
  final String? imageErrorMessage;

  JobPostingFormState copyWith({
    String? jobId,
    bool? isExisting,
    DateTime? createdAt,
    bool? isSaving,
    String? title,
    String? role,
    String? pay,
    String? schedule,
    String? location,
    String? description,
    String? requiredSkills,
    JobPostingStatus? status,
    String? sector,
    bool clearSector = false,
    String? imageUrl,
    bool? isUploadingImage,
    double? imageUploadProgress,
    String? imageErrorMessage,
    bool clearImageErrorMessage = false,
  }) {
    return JobPostingFormState(
      jobId: jobId ?? this.jobId,
      isExisting: isExisting ?? this.isExisting,
      createdAt: createdAt ?? this.createdAt,
      isSaving: isSaving ?? this.isSaving,
      title: title ?? this.title,
      role: role ?? this.role,
      pay: pay ?? this.pay,
      schedule: schedule ?? this.schedule,
      location: location ?? this.location,
      description: description ?? this.description,
      requiredSkills: requiredSkills ?? this.requiredSkills,
      status: status ?? this.status,
      sector: clearSector ? null : (sector ?? this.sector),
      imageUrl: imageUrl ?? this.imageUrl,
      isUploadingImage: isUploadingImage ?? this.isUploadingImage,
      imageUploadProgress: imageUploadProgress ?? this.imageUploadProgress,
      imageErrorMessage: clearImageErrorMessage
          ? null
          : (imageErrorMessage ?? this.imageErrorMessage),
    );
  }
}
