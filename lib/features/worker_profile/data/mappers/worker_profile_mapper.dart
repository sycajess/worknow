import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/models/worker_profile.dart';

class WorkerProfileMapper {
  const WorkerProfileMapper._();

  static Map<String, dynamic> toMap(WorkerProfile profile) {
    return <String, dynamic>{
      'uid': profile.uid,
      'firstName': profile.firstName,
      'middleName': profile.middleName,
      'lastName': profile.lastName,
      'name': profile.displayName,
      'roleInterests': profile.roleInterests,
      'skills': profile.skills,
      'availability': profile.availability,
      'location': profile.location,
      'photoUrl': profile.photoUrl,
      'videoUrl': profile.showcaseVideoUrls.isNotEmpty
          ? profile.showcaseVideoUrls.first
          : profile.videoUrl,
      'showcaseVideoUrls': profile.showcaseVideoUrls,
      'createdAt': Timestamp.fromDate(profile.createdAt),
      'updatedAt': Timestamp.fromDate(profile.updatedAt),
      'isReadyNow': profile.isReadyNow,
      'activatedAt': profile.activatedAt == null
          ? null
          : Timestamp.fromDate(profile.activatedAt!),
      'expiresAt': profile.expiresAt == null
          ? null
          : Timestamp.fromDate(profile.expiresAt!),
      'sector': profile.sector,
      'visaStatus': profile.visaStatus,
      'documents': profile.documents,
      'showcasePhotoUrls': profile.showcasePhotoUrls,
      'showcaseVideoPosterUrls': profile.showcaseVideoPosterUrls,
    };
  }

  static List<String> _toUrlList(Object? raw) {
    if (raw is! List) return const <String>[];
    return raw.map((e) => e.toString().trim()).where((u) => u.isNotEmpty).toList();
  }

  static WorkerProfile fromMap(Map<String, dynamic> map) {
    final first = (map['firstName'] as String?)?.trim() ?? '';
    final middle = (map['middleName'] as String?)?.trim() ?? '';
    final last = (map['lastName'] as String?)?.trim() ?? '';
    final showcaseVideoUrls = _toUrlList(map['showcaseVideoUrls']);
    final showcaseVideoPosterUrls = _toUrlList(map['showcaseVideoPosterUrls']);
    final legacyVideoUrl = (map['videoUrl'] as String?)?.trim();
    final normalizedVideoUrls = showcaseVideoUrls.isNotEmpty
        ? showcaseVideoUrls
        : (legacyVideoUrl != null && legacyVideoUrl.isNotEmpty
              ? <String>[legacyVideoUrl]
              : const <String>[]);

    if (first.isNotEmpty && last.isNotEmpty) {
      return WorkerProfile(
        uid: map['uid'] as String? ?? '',
        firstName: first,
        middleName: middle,
        lastName: last,
        roleInterests: _toStringList(map['roleInterests']),
        skills: _toStringList(map['skills']),
        availability: map['availability'] as String? ?? '',
        location: map['location'] as String? ?? '',
        photoUrl: map['photoUrl'] as String?,
        videoUrl: normalizedVideoUrls.isEmpty ? null : normalizedVideoUrls.first,
        createdAt: _toDateTime(map['createdAt']),
        updatedAt: _toDateTime(map['updatedAt']),
        isReadyNow: map['isReadyNow'] as bool? ?? false,
        activatedAt: _toNullableDateTime(map['activatedAt']),
        expiresAt: _toNullableDateTime(map['expiresAt']),
        sector: (map['sector'] as String?)?.trim().isEmpty == true
            ? null
            : map['sector'] as String?,
        visaStatus: (map['visaStatus'] as String?)?.trim().isEmpty == true
            ? null
            : map['visaStatus'] as String?,
        documents: _toDocumentList(map['documents']),
        showcasePhotoUrls: _toUrlList(map['showcasePhotoUrls']),
        showcaseVideoUrls: normalizedVideoUrls,
        showcaseVideoPosterUrls: showcaseVideoPosterUrls,
      );
    }

    final legacy = (map['name'] as String?)?.trim() ?? '';
    final parts = _splitLegacyFullName(legacy);
    return WorkerProfile(
      uid: map['uid'] as String? ?? '',
      firstName: parts.$1,
      middleName: parts.$2,
      lastName: parts.$3,
      roleInterests: _toStringList(map['roleInterests']),
      skills: _toStringList(map['skills']),
      availability: map['availability'] as String? ?? '',
      location: map['location'] as String? ?? '',
      photoUrl: map['photoUrl'] as String?,
      videoUrl: normalizedVideoUrls.isEmpty ? null : normalizedVideoUrls.first,
      createdAt: _toDateTime(map['createdAt']),
      updatedAt: _toDateTime(map['updatedAt']),
      isReadyNow: map['isReadyNow'] as bool? ?? false,
      activatedAt: _toNullableDateTime(map['activatedAt']),
      expiresAt: _toNullableDateTime(map['expiresAt']),
      sector: (map['sector'] as String?)?.trim().isEmpty == true
          ? null
          : map['sector'] as String?,
      visaStatus: (map['visaStatus'] as String?)?.trim().isEmpty == true
          ? null
          : map['visaStatus'] as String?,
      documents: _toDocumentList(map['documents']),
      showcasePhotoUrls: _toUrlList(map['showcasePhotoUrls']),
      showcaseVideoUrls: normalizedVideoUrls,
      showcaseVideoPosterUrls: showcaseVideoPosterUrls,
    );
  }

  /// (firstName, middleName, lastName)
  static (String, String, String) _splitLegacyFullName(String raw) {
    final tokens =
        raw.trim().split(RegExp(r'\s+')).where((t) => t.isNotEmpty).toList();
    if (tokens.isEmpty) {
      return ('', '', '');
    }
    if (tokens.length == 1) {
      return (tokens.first, '', '');
    }
    if (tokens.length == 2) {
      return (tokens[0], '', tokens[1]);
    }
    return (
      tokens.first,
      tokens.sublist(1, tokens.length - 1).join(' '),
      tokens.last,
    );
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

  static List<String> _toStringList(Object? raw) {
    if (raw is List) {
      return raw.whereType<String>().toList();
    }
    return <String>[];
  }

  static DateTime _toDateTime(Object? value) {
    if (value is Timestamp) {
      return value.toDate();
    }
    if (value is DateTime) {
      return value;
    }
    return DateTime.now();
  }

  static DateTime? _toNullableDateTime(Object? value) {
    if (value is Timestamp) {
      return value.toDate();
    }
    if (value is DateTime) {
      return value;
    }
    return null;
  }
}
