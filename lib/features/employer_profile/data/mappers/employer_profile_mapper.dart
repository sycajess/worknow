import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/models/employer_profile.dart';

class EmployerProfileMapper {
  const EmployerProfileMapper._();

  static Map<String, dynamic> toMap(EmployerProfile profile) {
    return <String, dynamic>{
      'uid': profile.uid,
      'companyName': profile.companyName,
      'location': profile.location,
      'contactName': profile.contactName,
      'contactEmail': profile.contactEmail,
      'contactPhone': profile.contactPhone,
      'description': profile.description,
      'createdAt': Timestamp.fromDate(profile.createdAt),
      'updatedAt': Timestamp.fromDate(profile.updatedAt),
    };
  }

  static EmployerProfile fromMap(Map<String, dynamic> map) {
    return EmployerProfile(
      uid: map['uid'] as String? ?? '',
      companyName: map['companyName'] as String? ?? '',
      location: map['location'] as String? ?? '',
      contactName: map['contactName'] as String? ?? '',
      contactEmail: map['contactEmail'] as String? ?? '',
      contactPhone: map['contactPhone'] as String? ?? '',
      description: map['description'] as String? ?? '',
      createdAt: _toDateTime(map['createdAt']),
      updatedAt: _toDateTime(map['updatedAt']),
    );
  }

  static DateTime _toDateTime(Object? raw) {
    if (raw is Timestamp) return raw.toDate();
    if (raw is DateTime) return raw;
    return DateTime.now();
  }
}
