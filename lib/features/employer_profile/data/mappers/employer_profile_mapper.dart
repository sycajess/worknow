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
      'documents': profile.documents,
      'logoUrl': profile.logoUrl?.trim() ?? '',
      'showcasePhotoUrls': profile.showcasePhotoUrls,
      'showcaseVideoUrls': profile.showcaseVideoUrls,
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
      documents: _toDocumentList(map['documents']),
      logoUrl: _nullableString(map['logoUrl']),
      showcasePhotoUrls: _toUrlList(map['showcasePhotoUrls']),
      showcaseVideoUrls: _toUrlList(map['showcaseVideoUrls']),
    );
  }

  static List<String> _toUrlList(Object? raw) {
    if (raw is! List) return const <String>[];
    return raw
        .map((e) => (e as String? ?? '').trim())
        .where((u) => u.isNotEmpty)
        .toList(growable: false);
  }

  static List<Map<String, dynamic>> _toDocumentList(Object? raw) {
    if (raw is! List) return const <Map<String, dynamic>>[];
    final out = <Map<String, dynamic>>[];
    for (final entry in raw) {
      if (entry is Map) {
        out.add(entry.map((k, v) => MapEntry(k.toString(), v)));
      }
    }
    return out;
  }

  static String? _nullableString(Object? raw) {
    final value = (raw as String? ?? '').trim();
    return value.isEmpty ? null : value;
  }

  static DateTime _toDateTime(Object? raw) {
    if (raw is Timestamp) return raw.toDate();
    if (raw is DateTime) return raw;
    return DateTime.now();
  }
}

