class EmployerProfileFormState {
  const EmployerProfileFormState({
    required this.hasExistingProfile,
    required this.companyName,
    required this.location,
    required this.contactName,
    required this.contactEmail,
    required this.contactPhone,
    required this.description,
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
    );
  }

  final bool hasExistingProfile;
  final String companyName;
  final String location;
  final String contactName;
  final String contactEmail;
  final String contactPhone;
  final String description;

  EmployerProfileFormState copyWith({
    bool? hasExistingProfile,
    String? companyName,
    String? location,
    String? contactName,
    String? contactEmail,
    String? contactPhone,
    String? description,
  }) {
    return EmployerProfileFormState(
      hasExistingProfile: hasExistingProfile ?? this.hasExistingProfile,
      companyName: companyName ?? this.companyName,
      location: location ?? this.location,
      contactName: contactName ?? this.contactName,
      contactEmail: contactEmail ?? this.contactEmail,
      contactPhone: contactPhone ?? this.contactPhone,
      description: description ?? this.description,
    );
  }
}
