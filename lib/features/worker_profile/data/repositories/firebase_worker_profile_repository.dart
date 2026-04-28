import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/models/worker_profile.dart';
import '../../domain/repositories/worker_profile_repository.dart';
import '../mappers/worker_profile_mapper.dart';

class FirebaseWorkerProfileRepository implements WorkerProfileRepository {
  FirebaseWorkerProfileRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection('worker_profiles');

  @override
  Future<WorkerProfile?> fetchByUid(String uid) async {
    final snapshot = await _collection.doc(uid).get();
    final data = snapshot.data();
    if (data == null) {
      return null;
    }
    return WorkerProfileMapper.fromMap(data);
  }

  @override
  Future<void> upsert(WorkerProfile profile) {
    return _collection.doc(profile.uid).set(
          WorkerProfileMapper.toMap(profile),
          SetOptions(merge: true),
        );
  }
}
