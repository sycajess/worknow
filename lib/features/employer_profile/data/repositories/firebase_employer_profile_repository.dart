import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/models/employer_profile.dart';
import '../../domain/repositories/employer_profile_repository.dart';
import '../mappers/employer_profile_mapper.dart';

class FirebaseEmployerProfileRepository implements EmployerProfileRepository {
  FirebaseEmployerProfileRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection('employer_profiles');

  @override
  Future<EmployerProfile?> fetchByUid(String uid) async {
    final snapshot = await _collection.doc(uid).get();
    final data = snapshot.data();
    if (data == null) return null;
    return EmployerProfileMapper.fromMap(data);
  }

  @override
  Future<void> upsert(EmployerProfile profile) {
    return _collection.doc(profile.uid).set(
          EmployerProfileMapper.toMap(profile),
          SetOptions(merge: true),
        );
  }
}
