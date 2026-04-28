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
}
