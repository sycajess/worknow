class WorkerProfileFormState {
  const WorkerProfileFormState({
    required this.hasExistingProfile,
    required this.hasOnboardingPrefill,
    required this.firstName,
    required this.middleName,
    required this.lastName,
    required this.roleInterestsInput,
    required this.skillsInput,
    required this.availability,
    required this.location,
    required this.photoUrl,
    required this.videoUrl,
    required this.isUploadingPhoto,
    required this.isUploadingVideo,
    required this.photoUploadProgress,
    required this.videoUploadProgress,
    required this.mediaErrorMessage,
    this.sector,
    this.visaStatus,
    this.documents = const <Map<String, dynamic>>[],
    this.isUploadingDocument = false,
    this.documentUploadProgress = 0,
  });

  factory WorkerProfileFormState.initial() {
    return const WorkerProfileFormState(
      hasExistingProfile: false,
      hasOnboardingPrefill: false,
      firstName: '',
      middleName: '',
      lastName: '',
      roleInterestsInput: '',
      skillsInput: '',
      availability: '',
      location: '',
      photoUrl: '',
      videoUrl: '',
      isUploadingPhoto: false,
      isUploadingVideo: false,
      photoUploadProgress: 0,
      videoUploadProgress: 0,
      mediaErrorMessage: null,
      sector: null,
      visaStatus: null,
      documents: <Map<String, dynamic>>[],
      isUploadingDocument: false,
      documentUploadProgress: 0,
    );
  }

  final bool hasExistingProfile;
  final bool hasOnboardingPrefill;
  final String firstName;
  final String middleName;
  final String lastName;
  final String roleInterestsInput;
  final String skillsInput;
  final String availability;
  final String location;
  final String photoUrl;
  final String videoUrl;
  final bool isUploadingPhoto;
  final bool isUploadingVideo;
  final double photoUploadProgress;
  final double videoUploadProgress;
  final String? mediaErrorMessage;
  final String? sector;
  final String? visaStatus;
  final List<Map<String, dynamic>> documents;
  final bool isUploadingDocument;
  final double documentUploadProgress;

  bool get hasRequiredFields {
    return firstName.trim().isNotEmpty &&
        lastName.trim().isNotEmpty &&
        roleInterestsInput.trim().isNotEmpty &&
        skillsInput.trim().isNotEmpty &&
        availability.trim().isNotEmpty &&
        location.trim().isNotEmpty;
  }

  bool get canSubmit {
    return hasRequiredFields &&
        !isUploadingPhoto &&
        !isUploadingVideo &&
        !isUploadingDocument;
  }

  WorkerProfileFormState copyWith({
    bool? hasExistingProfile,
    bool? hasOnboardingPrefill,
    String? firstName,
    String? middleName,
    String? lastName,
    String? roleInterestsInput,
    String? skillsInput,
    String? availability,
    String? location,
    String? photoUrl,
    String? videoUrl,
    bool? isUploadingPhoto,
    bool? isUploadingVideo,
    double? photoUploadProgress,
    double? videoUploadProgress,
    String? mediaErrorMessage,
    String? sector,
    String? visaStatus,
    List<Map<String, dynamic>>? documents,
    bool? isUploadingDocument,
    double? documentUploadProgress,
    bool clearMediaErrorMessage = false,
    bool clearSector = false,
    bool clearVisaStatus = false,
  }) {
    return WorkerProfileFormState(
      hasExistingProfile: hasExistingProfile ?? this.hasExistingProfile,
      hasOnboardingPrefill:
          hasOnboardingPrefill ?? this.hasOnboardingPrefill,
      firstName: firstName ?? this.firstName,
      middleName: middleName ?? this.middleName,
      lastName: lastName ?? this.lastName,
      roleInterestsInput: roleInterestsInput ?? this.roleInterestsInput,
      skillsInput: skillsInput ?? this.skillsInput,
      availability: availability ?? this.availability,
      location: location ?? this.location,
      photoUrl: photoUrl ?? this.photoUrl,
      videoUrl: videoUrl ?? this.videoUrl,
      isUploadingPhoto: isUploadingPhoto ?? this.isUploadingPhoto,
      isUploadingVideo: isUploadingVideo ?? this.isUploadingVideo,
      photoUploadProgress: photoUploadProgress ?? this.photoUploadProgress,
      videoUploadProgress: videoUploadProgress ?? this.videoUploadProgress,
      mediaErrorMessage: clearMediaErrorMessage
          ? null
          : (mediaErrorMessage ?? this.mediaErrorMessage),
      sector: clearSector ? null : (sector ?? this.sector),
      visaStatus: clearVisaStatus ? null : (visaStatus ?? this.visaStatus),
      documents: documents ?? this.documents,
      isUploadingDocument: isUploadingDocument ?? this.isUploadingDocument,
      documentUploadProgress:
          documentUploadProgress ?? this.documentUploadProgress,
    );
  }
}
