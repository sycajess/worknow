import 'package:cloud_firestore/cloud_firestore.dart';

class SwipeActionRepository {
  SwipeActionRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection('swipe_actions');

  Future<void> saveSwipeAction({
    required String actorUid,
    required String targetId,
    required String action,
    required String sourceScreen,
    required String inputMethod,
  }) {
    return _collection.add(
      <String, dynamic>{
        'actorUid': actorUid,
        'targetId': targetId,
        'action': action,
        'sourceScreen': sourceScreen,
        'inputMethod': inputMethod,
        'timestamp': Timestamp.fromDate(DateTime.now()),
        'context': <String, dynamic>{
          'surface': 'swipe_demo',
          'targetType': 'worker_profile',
        },
      },
    );
  }
}
