import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/models/job_posting.dart';
import '../../domain/models/job_posting_status.dart';
import '../../domain/repositories/job_posting_repository.dart';
import '../mappers/job_posting_mapper.dart';

class FirebaseJobPostingRepository implements JobPostingRepository {
  FirebaseJobPostingRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection('job_postings');

  @override
  Stream<List<JobPosting>> watchByEmployerUid(String employerUid) {
    return _collection
        .where('employerUid', isEqualTo: employerUid)
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => JobPostingMapper.fromMap(doc.data(), id: doc.id))
              .toList(growable: false),
        );
  }

  @override
  Future<JobPosting?> fetchById(String jobId) async {
    final snapshot = await _collection.doc(jobId).get();
    final data = snapshot.data();
    if (data == null) return null;
    return JobPostingMapper.fromMap(data, id: snapshot.id);
  }

  @override
  Future<void> upsert(JobPosting posting) {
    return _collection.doc(posting.id).set(
          JobPostingMapper.toMap(posting),
          SetOptions(merge: true),
        );
  }

  @override
  Future<void> updateStatus({
    required String jobId,
    required JobPostingStatus status,
  }) {
    return _collection.doc(jobId).update(
      <String, dynamic>{
        'status': status.value,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      },
    );
  }
}
