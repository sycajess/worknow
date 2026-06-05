class WorkerProfile {
  const WorkerProfile({
    required this.uid,
    required this.firstName,
    this.middleName = '',
    required this.lastName,
    required this.roleInterests,
    required this.skills,
    required this.availability,
    required this.location,
    required this.photoUrl,
    required this.videoUrl,
    required this.createdAt,
    required this.updatedAt,
    required this.isReadyNow,
    required this.activatedAt,
    required this.expiresAt,
    this.sector,
    this.visaStatus,
    this.documents = const <Map<String, dynamic>>[],
    this.showcasePhotoUrls = const <String>[],
    this.showcaseVideoUrls = const <String>[],
    this.showcaseVideoPosterUrls = const <String>[],
  });

  final String uid;
  final String firstName;
  final String middleName;
  final String lastName;
  final List<String> roleInterests;
  final List<String> skills;
  final String availability;
  final String location;
  final String? photoUrl;
  final String? videoUrl;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isReadyNow;
  final DateTime? activatedAt;
  final DateTime? expiresAt;

  /// Canonical sector id (e.g. 'hospitality', 'care', 'retail').
  /// Optional — used for sector-specific filtering in discovery.
  final String? sector;

  /// Worker work authorization status used by employer discovery filters.
  /// Suggested values: 'authorized', 'needs_sponsorship', 'citizen'.
  final String? visaStatus;

  /// Profile documents (CV, certifications, references).
  /// Each entry: { url, name, sizeBytes, uploadedAtMs }.
  final List<Map<String, dynamic>> documents;

  /// Hospitality gallery photos in Storage (`worker_profiles/{uid}/photos/showcase_*`).
  final List<String> showcasePhotoUrls;
  final List<String> showcaseVideoUrls;
  final List<String> showcaseVideoPosterUrls;

  /// Full display name (also stored as `name` in Firestore for legacy readers).
  String get displayName {
    final f = firstName.trim();
    final m = middleName.trim();
    final l = lastName.trim();
    final parts = <String>[];
    if (f.isNotEmpty) parts.add(f);
    if (m.isNotEmpty) parts.add(m);
    if (l.isNotEmpty) parts.add(l);
    return parts.join(' ');
  }

  WorkerProfile copyWith({
    String? uid,
    String? firstName,
    String? middleName,
    String? lastName,
    List<String>? roleInterests,
    List<String>? skills,
    String? availability,
    String? location,
    String? photoUrl,
    String? videoUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isReadyNow,
    DateTime? activatedAt,
    DateTime? expiresAt,
    String? sector,
    String? visaStatus,
    List<Map<String, dynamic>>? documents,
    List<String>? showcasePhotoUrls,
    List<String>? showcaseVideoUrls,
    List<String>? showcaseVideoPosterUrls,
    bool clearPhotoUrl = false,
    bool clearVideoUrl = false,
    bool clearActivatedAt = false,
    bool clearExpiresAt = false,
    bool clearSector = false,
    bool clearVisaStatus = false,
  }) {
    return WorkerProfile(
      uid: uid ?? this.uid,
      firstName: firstName ?? this.firstName,
      middleName: middleName ?? this.middleName,
      lastName: lastName ?? this.lastName,
      roleInterests: roleInterests ?? this.roleInterests,
      skills: skills ?? this.skills,
      availability: availability ?? this.availability,
      location: location ?? this.location,
      photoUrl: clearPhotoUrl ? null : (photoUrl ?? this.photoUrl),
      videoUrl: clearVideoUrl ? null : (videoUrl ?? this.videoUrl),
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isReadyNow: isReadyNow ?? this.isReadyNow,
      activatedAt: clearActivatedAt ? null : (activatedAt ?? this.activatedAt),
      expiresAt: clearExpiresAt ? null : (expiresAt ?? this.expiresAt),
      sector: clearSector ? null : (sector ?? this.sector),
      visaStatus: clearVisaStatus ? null : (visaStatus ?? this.visaStatus),
      documents: documents ?? this.documents,
      showcasePhotoUrls: showcasePhotoUrls ?? this.showcasePhotoUrls,
      showcaseVideoUrls: showcaseVideoUrls ?? this.showcaseVideoUrls,
      showcaseVideoPosterUrls:
          showcaseVideoPosterUrls ?? this.showcaseVideoPosterUrls,
    );
  }
}
