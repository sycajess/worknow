import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/models/job_posting.dart';
import '../../domain/models/job_posting_status.dart';

class JobPostingMapper {
  const JobPostingMapper._();

  static Map<String, dynamic> toMap(JobPosting posting) {
    return <String, dynamic>{
      'id': posting.id,
      'employerUid': posting.employerUid,
      'title': posting.title,
      'role': posting.role,
      'pay': posting.pay,
      'schedule': posting.schedule,
      'location': posting.location,
      'description': posting.description,
      'status': posting.status.value,
      'createdAt': Timestamp.fromDate(posting.createdAt),
      'updatedAt': Timestamp.fromDate(posting.updatedAt),
    };
  }

  static JobPosting fromMap(Map<String, dynamic> map, {required String id}) {
    return JobPosting(
      id: id,
      employerUid: map['employerUid'] as String? ?? '',
      title: map['title'] as String? ?? '',
      role: map['role'] as String? ?? '',
      pay: map['pay'] as String? ?? '',
      schedule: map['schedule'] as String? ?? '',
      location: map['location'] as String? ?? '',
      description: map['description'] as String? ?? '',
      status: JobPostingStatus.fromValue(map['status'] as String? ?? 'active'),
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
