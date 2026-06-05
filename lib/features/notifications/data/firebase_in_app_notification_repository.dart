import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/firestore/firestore_snapshot_watch.dart';
import '../../../core/firestore/firestore_stream_helpers.dart';
import '../domain/models/in_app_notification.dart';
import 'in_app_notifications_list_cache.dart';

class FirebaseInAppNotificationRepository {
  FirebaseInAppNotificationRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _collection(String uid) {
    return _firestore
        .collection('users')
        .doc(uid)
        .collection('in_app_notifications');
  }

  Stream<List<InAppNotification>> watchForUid(String uid, {int limit = 50}) {
    final cached =
        InAppNotificationsListCache.instance.get(uid.trim()) ??
        const <InAppNotification>[];
    return firestoreStreamOrEmptyOnPermissionDenied(
      firestoreMapQuery<List<InAppNotification>>(
        query: _collection(uid)
            .orderBy('createdAt', descending: true)
            .limit(limit),
        mapper: (snapshot) => snapshot.docs
            .map((doc) => InAppNotification.fromMap(doc.data(), id: doc.id))
            .toList(growable: false),
        webImmediateValue: cached,
        webFirstFetchPreferCache: true,
        webPollInterval: const Duration(seconds: 8),
      ),
      cached,
    );
  }

  /// Prefer deriving unread count from [watchForUid] to avoid a second query.
  @Deprecated('Use unreadCountFromNotifications on the list stream instead.')
  Stream<int> watchUnreadCount(String uid) {
    return firestoreStreamOrEmptyOnPermissionDenied(
      firestoreMapQuery<int>(
        query: _collection(uid).where('read', isEqualTo: false),
        mapper: (snapshot) => snapshot.size,
      ),
      0,
    );
  }

  Future<void> markRead({
    required String uid,
    required String notificationId,
  }) async {
    await _collection(uid).doc(notificationId).set({
      'read': true,
      'readAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> markAllRead(String uid) async {
    final snapshot = await _collection(uid)
        .where('read', isEqualTo: false)
        .get();
    if (snapshot.docs.isEmpty) return;
    final batch = _firestore.batch();
    for (final doc in snapshot.docs) {
      batch.set(doc.reference, {
        'read': true,
        'readAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }
    await batch.commit();
  }
}
