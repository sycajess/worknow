import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../../core/firestore/firestore_get.dart';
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

  if (!kIsWeb) {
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

      void publish() {
        if (latest.any((conversations) => conversations == null)) return;
        controller.add(_mergeConversationLists(latest));
      }

      final subscriptions = <StreamSubscription<List<ChatConversation>>>[];
      for (var index = 0; index < streams.length; index++) {
        subscriptions.add(
          streams[index].listen(
            (conversations) {
              latest[index] = conversations;
              publish();
            },
            onError: (_, _) {
              latest[index] = const <ChatConversation>[];
              publish();
            },
          ),
        );
      }

      controller.onCancel = () async {
        for (final subscription in subscriptions) {
          await subscription.cancel();
        }
      };
    });
  }

  // Web: one serialized merged fetch avoids hung multi-listener merges.
  return Stream<List<ChatConversation>>.multi((controller) {
    Timer? timer;
    var inFlight = false;

    Future<void> emit({required bool preferCache}) async {
      if (inFlight || controller.isClosed) return;
      inFlight = true;
      try {
        final conversations = await fetchConversationsForUserMerged(
          firestore: firestore,
          requesterUid: uid,
          preferCache: preferCache,
        );
        if (!controller.isClosed) {
          controller.add(conversations);
        }
      } catch (error, stackTrace) {
        if (!controller.isClosed) {
          controller.addError(error, stackTrace);
        }
      } finally {
        inFlight = false;
      }
    }

    controller.onListen = () {
      controller.add(const <ChatConversation>[]);
      unawaited(emit(preferCache: false));
      timer = Timer.periodic(const Duration(seconds: 4), (_) {
        unawaited(emit(preferCache: true));
      });
    };

    controller.onCancel = () {
      timer?.cancel();
    };
  });
}

Future<List<ChatConversation>> fetchConversationsForUserMerged({
  required FirebaseFirestore firestore,
  required String requesterUid,
  bool preferCache = false,
}) async {
  final uid = requesterUid.trim();
  if (uid.isEmpty) return const <ChatConversation>[];

  final collection = firestore.collection('conversations');
  final queries = <Query<Map<String, dynamic>>>[
    collection.where('participantUids', arrayContains: uid),
    collection.where('workerUid', isEqualTo: uid),
    collection.where('employerUid', isEqualTo: uid),
  ];

  final snapshots = <QuerySnapshot<Map<String, dynamic>>>[];
  for (final query in queries) {
    snapshots.add(
      preferCache
          ? await firestoreQueryOnce(query, preferCache: true)
          : await firestoreQueryFromServer(query),
    );
  }

  final lists = snapshots
      .map(
        (snapshot) => snapshot.docs
            .map((doc) => ChatMapper.conversationFromMap(doc.data(), id: doc.id))
            .toList(growable: false),
      )
      .toList(growable: false);
  return _mergeConversationLists(lists);
}

List<ChatConversation> _mergeConversationLists(
  Iterable<List<ChatConversation>?> lists,
) {
  final byId = <String, ChatConversation>{};
  for (final conversations in lists) {
    if (conversations == null) continue;
    for (final conversation in conversations) {
      byId[conversation.id] = conversation;
    }
  }
  final merged = byId.values.toList(growable: true)
    ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  return merged;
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
