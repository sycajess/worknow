import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/firestore/firestore_snapshot_watch.dart';
import '../domain/models/chat_conversation.dart';
import 'mappers/chat_mapper.dart';

/// Merges participant + role queries so both parties see the thread after a match.
Stream<List<ChatConversation>> watchConversationsForUserMerged({
  required FirebaseFirestore firestore,
  required String requesterUid,
  bool includeMetadataChanges = false,
}) {
  final uid = requesterUid.trim();
  if (uid.isEmpty) {
    return Stream<List<ChatConversation>>.value(const []);
  }

  final collection = firestore.collection('conversations');
  final streams = <Stream<List<ChatConversation>>>[
    _mapConversationQuery(
      collection.where('participantUids', arrayContains: uid),
      includeMetadataChanges: includeMetadataChanges,
    ),
    _mapConversationQuery(
      collection.where('workerUid', isEqualTo: uid),
      includeMetadataChanges: includeMetadataChanges,
    ),
    _mapConversationQuery(
      collection.where('employerUid', isEqualTo: uid),
      includeMetadataChanges: includeMetadataChanges,
    ),
  ];

  return Stream<List<ChatConversation>>.multi((controller) {
    final latest = List<List<ChatConversation>?>.filled(streams.length, null);
    var listeners = 0;

    void publish() {
      if (latest.any((conversations) => conversations == null)) return;
      final byId = <String, ChatConversation>{};
      for (final conversations in latest) {
        for (final conversation in conversations!) {
          byId[conversation.id] = conversation;
        }
      }
      final merged = byId.values.toList(growable: true)
        ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      controller.add(merged);
    }

    for (var index = 0; index < streams.length; index++) {
      listeners++;
      streams[index].listen(
        (conversations) {
          latest[index] = conversations;
          publish();
        },
        onError: (Object error, StackTrace stackTrace) {
          latest[index] = const <ChatConversation>[];
          publish();
        },
        onDone: () {
          listeners--;
          if (listeners <= 0) {
            controller.close();
          }
        },
      );
    }
  });
}

Stream<List<ChatConversation>> _mapConversationQuery(
  Query<Map<String, dynamic>> query, {
  required bool includeMetadataChanges,
}) {
  return firestoreMapQuery<List<ChatConversation>>(
    query: query,
    includeMetadataChanges: includeMetadataChanges,
    webImmediateValue: const <ChatConversation>[],
    mapper: (snapshot) => snapshot.docs
        .map((doc) => ChatMapper.conversationFromMap(doc.data(), id: doc.id))
        .toList(growable: false),
  );
}
