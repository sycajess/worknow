import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/cache/employer_profile_memory_cache.dart';
import '../../../../core/firestore/firestore_get.dart';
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
    final snapshot = await firestoreGetOnce(
      _collection.doc(uid),
      preferCache: true,
    );
    final data = snapshot.data();
    if (data == null) {
      EmployerProfileMemoryCache.instance.remove(uid);
      return null;
    }
    final profile = EmployerProfileMapper.fromMap(data);
    EmployerProfileMemoryCache.instance.put(uid, profile);
    return profile;
  }

  @override
  Future<void> upsert(EmployerProfile profile) {
    return _collection.doc(profile.uid).set(EmployerProfileMapper.toMap(profile));
  }
}

