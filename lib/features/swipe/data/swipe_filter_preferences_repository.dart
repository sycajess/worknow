import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/firestore/firestore_get.dart';
import '../presentation/models/swipe_discovery_filters.dart';

class SwipeFilterPreferencesRepository {
  SwipeFilterPreferencesRepository(this._firestore);

  final FirebaseFirestore _firestore;

  Future<SwipeDiscoveryFilters> loadFilters({
    required String uid,
    required String contextKey,
  }) async {
    final snapshot =
        await firestoreGetOnce(_firestore.collection('users').doc(uid), preferCache: true);
    final data = snapshot.data();
    final prefs = data?['discoveryFilters'] as Map<String, dynamic>?;
    if (prefs == null) {
      return SwipeDiscoveryFilters.defaults();
    }
    final contextMap = prefs[contextKey] as Map<String, dynamic>?;
    if (contextMap == null) {
      return SwipeDiscoveryFilters.defaults();
    }
    return SwipeDiscoveryFilters.fromMap(contextMap);
  }

  Future<void> saveFilters({
    required String uid,
    required String contextKey,
    required SwipeDiscoveryFilters filters,
  }) {
    return _firestore.collection('users').doc(uid).set(
          <String, dynamic>{
            'discoveryFilters': <String, dynamic>{
              contextKey: filters.toMap(),
            },
            'updatedAt': FieldValue.serverTimestamp(),
          },
          SetOptions(merge: true),
        );
  }
}

