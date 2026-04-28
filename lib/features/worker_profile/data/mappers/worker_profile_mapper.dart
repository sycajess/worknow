import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/models/worker_profile.dart';

class WorkerProfileMapper {
  const WorkerProfileMapper._();

  static Map<String, dynamic> toMap(WorkerProfile profile) {
    return <String, dynamic>{
      'uid': profile.uid,
      'name': profile.name,
      'roleInterests': profile.roleInterests,
      'skills': profile.skills,
      'availability': profile.availability,
      'location': profile.location,
      'photoUrl': profile.photoUrl,
      'videoUrl': profile.videoUrl,
      'createdAt': Timestamp.fromDate(profile.createdAt),
      'updatedAt': Timestamp.fromDate(profile.updatedAt),
    };
  }

  static WorkerProfile fromMap(Map<String, dynamic> map) {
    return WorkerProfile(
      uid: map['uid'] as String? ?? '',
      name: map['name'] as String? ?? '',
      roleInterests: _toStringList(map['roleInterests']),
      skills: _toStringList(map['skills']),
      availability: map['availability'] as String? ?? '',
      location: map['location'] as String? ?? '',
      photoUrl: map['photoUrl'] as String?,
      videoUrl: map['videoUrl'] as String?,
      createdAt: _toDateTime(map['createdAt']),
      updatedAt: _toDateTime(map['updatedAt']),
    );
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
}
