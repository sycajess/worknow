class EmployerProfileFormState {
  const EmployerProfileFormState({
    required this.hasExistingProfile,
    required this.companyName,
    required this.location,
    required this.contactName,
    required this.contactEmail,
    required this.contactPhone,
    required this.description,
    this.documents = const <Map<String, dynamic>>[],
    this.isUploadingDocument = false,
    this.documentUploadProgress = 0,
    this.documentErrorMessage,
    this.logoUrl = '',
    this.isUploadingLogo = false,
    this.logoUploadProgress = 0,
    this.logoErrorMessage,
  });

  factory EmployerProfileFormState.initial() {
    return const EmployerProfileFormState(
      hasExistingProfile: false,
      companyName: '',
      location: '',
      contactName: '',
      contactEmail: '',
      contactPhone: '',
      description: '',
      documents: <Map<String, dynamic>>[],
      isUploadingDocument: false,
      documentUploadProgress: 0,
      documentErrorMessage: null,
      logoUrl: '',
      isUploadingLogo: false,
      logoUploadProgress: 0,
      logoErrorMessage: null,
    );
  }

  final bool hasExistingProfile;
  final String companyName;
  final String location;
  final String contactName;
  final String contactEmail;
  final String contactPhone;
  final String description;
  final List<Map<String, dynamic>> documents;
  final bool isUploadingDocument;
  final double documentUploadProgress;
  final String? documentErrorMessage;
  final String logoUrl;
  final bool isUploadingLogo;
  final double logoUploadProgress;
  final String? logoErrorMessage;

  EmployerProfileFormState copyWith({
    bool? hasExistingProfile,
    String? companyName,
    String? location,
    String? contactName,
    String? contactEmail,
    String? contactPhone,
    String? description,
    List<Map<String, dynamic>>? documents,
    bool? isUploadingDocument,
    double? documentUploadProgress,
    String? documentErrorMessage,
    bool clearDocumentErrorMessage = false,
    String? logoUrl,
    bool? isUploadingLogo,
    double? logoUploadProgress,
    String? logoErrorMessage,
    bool clearLogoErrorMessage = false,
  }) {
    return EmployerProfileFormState(
      hasExistingProfile: hasExistingProfile ?? this.hasExistingProfile,
      companyName: companyName ?? this.companyName,
      location: location ?? this.location,
      contactName: contactName ?? this.contactName,
      contactEmail: contactEmail ?? this.contactEmail,
      contactPhone: contactPhone ?? this.contactPhone,
      description: description ?? this.description,
      documents: documents ?? this.documents,
      isUploadingDocument: isUploadingDocument ?? this.isUploadingDocument,
      documentUploadProgress:
          documentUploadProgress ?? this.documentUploadProgress,
      documentErrorMessage: clearDocumentErrorMessage
          ? null
          : (documentErrorMessage ?? this.documentErrorMessage),
      logoUrl: logoUrl ?? this.logoUrl,
      isUploadingLogo: isUploadingLogo ?? this.isUploadingLogo,
      logoUploadProgress: logoUploadProgress ?? this.logoUploadProgress,
      logoErrorMessage: clearLogoErrorMessage
          ? null
          : (logoErrorMessage ?? this.logoErrorMessage),
    );
  }
}

