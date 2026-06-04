import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/firestore/firestore_get.dart';
import '../presentation/models/swipe_discovery_mode.dart';
import '../presentation/models/swipe_feed_batch.dart';
import '../presentation/models/swipe_profile_card_item.dart';
import 'swipe_feed_item_mapper.dart';

/// Read-only swipe deck source: `swipe_feed/{userId}/items` (full cards, no joins).
class PrecomputedSwipeFeedRepository {
  PrecomputedSwipeFeedRepository(this._firestore);

  final FirebaseFirestore _firestore;

  static const int slowQueryThresholdMs = 120;

  CollectionReference<Map<String, dynamic>> _items(String userId) =>
      _firestore.collection('swipe_feed').doc(userId).collection('items');

  Future<SwipeFeedBatch> fetchBatch({
    required String userId,
    required SwipeDiscoveryMode mode,
    required int limit,
    DocumentSnapshot<Map<String, dynamic>>? startAfter,
    bool preferCache = true,
  }) async {
    final stopwatch = Stopwatch()..start();
    final uid = userId.trim();
    if (uid.isEmpty) {
      stopwatch.stop();
      return SwipeFeedBatch(
        items: const <SwipeProfileCardItem>[],
        lastDocument: null,
        hasMore: false,
        queryDurationMs: stopwatch.elapsedMilliseconds,
      );
    }

    Query<Map<String, dynamic>> query = _items(uid)
        .where('discoveryMode', isEqualTo: mode.name)
        .orderBy('precomputedScore', descending: true)
        .limit(limit);

    if (startAfter != null) {
      query = query.startAfterDocument(startAfter);
    }

    QuerySnapshot<Map<String, dynamic>> snapshot;
    try {
      snapshot = await firestoreQueryOnce(query, preferCache: preferCache);
    } on FirebaseException catch (e) {
      if (e.code != 'failed-precondition') rethrow;
      // Missing composite index — fall back to score-only ordering.
      Query<Map<String, dynamic>> fallback = _items(uid)
          .orderBy('precomputedScore', descending: true)
          .limit(limit);
      if (startAfter != null) {
        fallback = fallback.startAfterDocument(startAfter);
      }
      snapshot = await firestoreQueryOnce(fallback, preferCache: preferCache);
    }

    final items = snapshot.docs
        .where(
          (doc) =>
              (doc.data()['discoveryMode'] as String? ?? mode.name) == mode.name,
        )
        .map(
          (doc) => SwipeFeedItemMapper.fromMap(doc.data(), documentId: doc.id),
        )
        .toList(growable: false);

    stopwatch.stop();
    final lastDoc = snapshot.docs.isEmpty ? null : snapshot.docs.last;
    return SwipeFeedBatch(
      items: items,
      lastDocument: lastDoc,
      hasMore: snapshot.docs.length >= limit,
      queryDurationMs: stopwatch.elapsedMilliseconds,
    );
  }

  /// Non-blocking hint for backend feed rebuild (swipe screen stays read-only).
  Future<void> requestBackgroundSync({
    required String userId,
    required SwipeDiscoveryMode mode,
  }) async {
    final uid = userId.trim();
    if (uid.isEmpty) return;
    try {
      await _firestore.collection('swipe_feed').doc(uid).set(
        <String, dynamic>{
          'syncRequestedAt': FieldValue.serverTimestamp(),
          'syncMode': mode.name,
        },
        SetOptions(merge: true),
      );
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        return;
      }
      rethrow;
    }
  }
}
