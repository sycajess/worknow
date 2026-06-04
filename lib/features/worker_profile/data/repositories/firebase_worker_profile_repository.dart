import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/cache/worker_profile_memory_cache.dart';
import '../../../../core/firestore/firestore_get.dart';
import '../../domain/models/worker_profile.dart';
import '../../domain/ready_now_policy.dart';
import '../../domain/repositories/worker_profile_repository.dart';
import '../mappers/worker_profile_mapper.dart';

class FirebaseWorkerProfileRepository implements WorkerProfileRepository {
  FirebaseWorkerProfileRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection('worker_profiles');

  @override
  Future<WorkerProfile?> fetchByUid(String uid) async {
    final docRef = _collection.doc(uid);
    try {
      final snapshot = await firestoreGetOnce(
        docRef,
        preferCache: !kIsWeb,
      );
      final data = snapshot.data();
      if (data == null) {
        return WorkerProfileMemoryCache.instance.get(uid);
      }
      final profile = WorkerProfileMapper.fromMap(data);
      final normalized = await _expireIfStale(profile: profile, docRef: docRef);
      WorkerProfileMemoryCache.instance.put(uid, normalized);
      return normalized;
    } catch (_) {
      return WorkerProfileMemoryCache.instance.get(uid);
    }
  }

  @override
  Future<void> upsert(WorkerProfile profile) {
    return _collection
        .doc(profile.uid)
        .set(WorkerProfileMapper.toMap(profile), SetOptions(merge: true));
  }

  @override
  Future<void> updatePhotoUrl({
    required String uid,
    required String? photoUrl,
    WorkerProfile? knownProfile,
  }) async {
    final existing = knownProfile ?? await fetchByUid(uid);
    final now = DateTime.now();
    if (existing != null) {
      final updated = existing.copyWith(
        photoUrl: photoUrl,
        updatedAt: now,
        clearPhotoUrl: photoUrl == null || photoUrl.trim().isEmpty,
      );
      WorkerProfileMemoryCache.instance.put(uid, updated);
      await upsert(updated);
      return;
    }

    await _collection.doc(uid).set(<String, dynamic>{
      'uid': uid,
      'firstName': '',
      'middleName': '',
      'lastName': '',
      'name': '',
      'roleInterests': <String>[],
      'skills': <String>[],
      'availability': '',
      'location': '',
      'photoUrl': photoUrl,
      'createdAt': Timestamp.fromDate(now),
      'updatedAt': Timestamp.fromDate(now),
      'isReadyNow': false,
    }, SetOptions(merge: true));
  }

  @override
  Future<void> setReadyNowStatus({
    required String uid,
    required bool enabled,
  }) async {
    final docRef = _collection.doc(uid);
    if (enabled) {
      await docRef.set(<String, dynamic>{
        'isReadyNow': true,
        // Server timestamp becomes the source of truth for activation time.
        'activatedAt': FieldValue.serverTimestamp(),
        'expiresAt': null,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      return;
    }

    await docRef.set(<String, dynamic>{
      'isReadyNow': false,
      'activatedAt': null,
      'expiresAt': null,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<WorkerProfile> _expireIfStale({
    required WorkerProfile profile,
    required DocumentReference<Map<String, dynamic>> docRef,
  }) async {
    if (!profile.isReadyNow || profile.activatedAt == null) {
      return profile;
    }

    final activatedAt = profile.activatedAt!;
    final calculatedExpiry = ReadyNowPolicy.calculatedExpiry(
      activatedAt: activatedAt,
    );
    final now = DateTime.now();
    if (!ReadyNowPolicy.isExpired(now: now, activatedAt: activatedAt)) {
      return profile.copyWith(expiresAt: calculatedExpiry);
    }

    await docRef.set(<String, dynamic>{
      'isReadyNow': false,
      'expiresAt': calculatedExpiry,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    return profile.copyWith(isReadyNow: false, expiresAt: calculatedExpiry);
  }
}

