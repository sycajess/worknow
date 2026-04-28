class WorkerProfileFormState {
  const WorkerProfileFormState({
    required this.hasExistingProfile,
    required this.name,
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
  });

  factory WorkerProfileFormState.initial() {
    return const WorkerProfileFormState(
      hasExistingProfile: false,
      name: '',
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
    );
  }

  final bool hasExistingProfile;
  final String name;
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

  bool get hasRequiredFields {
    return name.trim().isNotEmpty &&
        roleInterestsInput.trim().isNotEmpty &&
        skillsInput.trim().isNotEmpty &&
        availability.trim().isNotEmpty &&
        location.trim().isNotEmpty;
  }

  int get completenessScore {
    var score = 0;
    if (name.trim().isNotEmpty) score += 20;
    if (roleInterestsInput.trim().isNotEmpty) score += 20;
    if (skillsInput.trim().isNotEmpty) score += 20;
    if (availability.trim().isNotEmpty) score += 15;
    if (location.trim().isNotEmpty) score += 15;
    if (photoUrl.trim().isNotEmpty) score += 5;
    if (videoUrl.trim().isNotEmpty) score += 5;
    return score;
  }

  bool get canSubmit {
    return hasRequiredFields && !isUploadingPhoto && !isUploadingVideo;
  }

  WorkerProfileFormState copyWith({
    bool? hasExistingProfile,
    String? name,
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
    bool clearMediaErrorMessage = false,
  }) {
    return WorkerProfileFormState(
      hasExistingProfile: hasExistingProfile ?? this.hasExistingProfile,
      name: name ?? this.name,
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
    );
  }
}
