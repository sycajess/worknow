class EmployerProfile {
  const EmployerProfile({
    required this.uid,
    required this.companyName,
    required this.location,
    required this.contactName,
    required this.contactEmail,
    required this.contactPhone,
    required this.description,
    required this.createdAt,
    required this.updatedAt,
    this.documents = const <Map<String, dynamic>>[],
    this.logoUrl,
    this.showcasePhotoUrls = const <String>[],
    this.showcaseVideoUrls = const <String>[],
  });

  final String uid;
  final String companyName;
  final String location;
  final String contactName;
  final String contactEmail;
  final String contactPhone;
  final String description;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Company documents (e.g. business license, insurance, contracts).
  /// Each entry: { url, name, sizeBytes, uploadedAtMs }.
  final List<Map<String, dynamic>> documents;

  /// Company logo shown on job cards when a job has no custom image.
  final String? logoUrl;

  /// Venue gallery photos (`employer_profiles/{uid}/photos/showcase_*`).
  final List<String> showcasePhotoUrls;
  final List<String> showcaseVideoUrls;

  EmployerProfile copyWith({
    String? uid,
    String? companyName,
    String? location,
    String? contactName,
    String? contactEmail,
    String? contactPhone,
    String? description,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<Map<String, dynamic>>? documents,
    String? logoUrl,
    List<String>? showcasePhotoUrls,
    List<String>? showcaseVideoUrls,
    bool clearLogoUrl = false,
  }) {
    return EmployerProfile(
      uid: uid ?? this.uid,
      companyName: companyName ?? this.companyName,
      location: location ?? this.location,
      contactName: contactName ?? this.contactName,
      contactEmail: contactEmail ?? this.contactEmail,
      contactPhone: contactPhone ?? this.contactPhone,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      documents: documents ?? this.documents,
      logoUrl: clearLogoUrl ? null : (logoUrl ?? this.logoUrl),
      showcasePhotoUrls: showcasePhotoUrls ?? this.showcasePhotoUrls,
      showcaseVideoUrls: showcaseVideoUrls ?? this.showcaseVideoUrls,
    );
  }
}

