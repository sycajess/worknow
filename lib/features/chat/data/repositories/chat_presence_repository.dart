import 'package:cloud_firestore/cloud_firestore.dart';

class ChatPresenceRepository {
  ChatPresenceRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _presence =>
      _firestore.collection('presence');

  Future<void> pulse(String uid) async {
    final trimmed = uid.trim();
    if (trimmed.isEmpty) return;
    await _presence.doc(trimmed).set(
      <String, dynamic>{
        'uid': trimmed,
        'lastSeenAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  Stream<DateTime?> watchLastSeen(String uid) {
    final trimmed = uid.trim();
    if (trimmed.isEmpty) {
      return Stream.value(null);
    }
    return _presence.doc(trimmed).snapshots().map((snap) {
      final raw = snap.data()?['lastSeenAt'];
      if (raw is Timestamp) return raw.toDate();
      if (raw is DateTime) return raw;
      return null;
    });
  }
}
