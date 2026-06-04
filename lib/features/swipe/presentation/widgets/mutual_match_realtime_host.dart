import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_providers.dart';
import '../utils/mutual_match_celebration_from_match.dart';
import '../utils/mutual_match_chat_refresh.dart';
import '../utils/mutual_match_chat_unlock_handler.dart';

/// Listens for new matches + conversations so both likers unlock chat in real time.
/// Match animation only plays for [matches.matchedByUid] (second liker).
class MutualMatchRealtimeHost extends ConsumerStatefulWidget {
  const MutualMatchRealtimeHost({
    required this.isWorker,
    required this.child,
    super.key,
  });

  final bool isWorker;
  final Widget child;

  @override
  ConsumerState<MutualMatchRealtimeHost> createState() =>
      _MutualMatchRealtimeHostState();
}

class _MutualMatchRealtimeHostState extends ConsumerState<MutualMatchRealtimeHost> {
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _matchSubscription;
  final List<StreamSubscription<QuerySnapshot<Map<String, dynamic>>>>
      _conversationSubscriptions = [];
  final Set<String> _knownMatchIds = <String>{};
  final Set<String> _knownConversationIds = <String>{};
  var _seededMatches = false;
  var _seededConversations = false;
  String? _boundUid;
  var _handlingMatch = false;

  @override
  void dispose() {
    _matchSubscription?.cancel();
    for (final subscription in _conversationSubscriptions) {
      subscription.cancel();
    }
    _conversationSubscriptions.clear();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _bindListeners();
  }

  void _bindListeners() {
    final uid = ref.read(authRepositoryProvider).getCurrentUser()?.uid.trim();
    if (uid == null || uid.isEmpty) {
      _matchSubscription?.cancel();
      for (final subscription in _conversationSubscriptions) {
        subscription.cancel();
      }
      _conversationSubscriptions.clear();
      _matchSubscription = null;
      _boundUid = null;
      _seededMatches = false;
      _seededConversations = false;
      _knownMatchIds.clear();
      _knownConversationIds.clear();
      return;
    }
    if (_boundUid == uid &&
        _matchSubscription != null &&
        _conversationSubscriptions.isNotEmpty) {
      return;
    }

    _matchSubscription?.cancel();
    for (final subscription in _conversationSubscriptions) {
      subscription.cancel();
    }
    _conversationSubscriptions.clear();
    _boundUid = uid;
    _seededMatches = false;
    _seededConversations = false;
    _knownMatchIds.clear();
    _knownConversationIds.clear();

    final firestore = ref.read(firebaseFirestoreProvider);

    _matchSubscription = firestore
        .collection('matches')
        .where('participantUids', arrayContains: uid)
        .snapshots()
        .listen(
      (snapshot) {
        if (!_seededMatches) {
          for (final doc in snapshot.docs) {
            final matchId = doc.id.trim();
            if (matchId.isEmpty) continue;
            _knownMatchIds.add(matchId);
            unawaited(
              ensureChatUnlockedForMatchDoc(
                ref: ref,
                matchId: matchId,
                currentUid: uid,
                isWorker: widget.isWorker,
              ),
            );
          }
          _seededMatches = true;
          refreshAfterMatchRealtime(ref, isWorker: widget.isWorker);
          return;
        }

        for (final change in snapshot.docChanges) {
          final matchId = change.doc.id.trim();
          if (matchId.isEmpty) continue;

          if (change.type == DocumentChangeType.added) {
            if (_knownMatchIds.contains(matchId)) continue;
            _knownMatchIds.add(matchId);
            unawaited(_onNewMatch(change.doc, uid));
            continue;
          }

          if (change.type == DocumentChangeType.modified) {
            _knownMatchIds.add(matchId);
            unawaited(
              ensureChatUnlockedForMatchDoc(
                ref: ref,
                matchId: matchId,
                currentUid: uid,
                isWorker: widget.isWorker,
              ),
            );
            refreshAfterMatchRealtime(ref, isWorker: widget.isWorker);
          }
        }
      },
      onError: (_) {},
    );

    void onConversationSnapshot(QuerySnapshot<Map<String, dynamic>> snapshot) {
      if (!_seededConversations) {
        _knownConversationIds.addAll(snapshot.docs.map((doc) => doc.id));
        _seededConversations = true;
        refreshAfterMatchRealtime(ref, isWorker: widget.isWorker);
        return;
      }

      var shouldRefresh = false;
      for (final change in snapshot.docChanges) {
        final conversationId = change.doc.id.trim();
        if (conversationId.isEmpty) continue;
        if (change.type == DocumentChangeType.added &&
            !_knownConversationIds.contains(conversationId)) {
          _knownConversationIds.add(conversationId);
          shouldRefresh = true;
        } else if (change.type == DocumentChangeType.modified) {
          shouldRefresh = true;
        }
      }
      if (shouldRefresh) {
        refreshAfterMatchRealtime(ref, isWorker: widget.isWorker);
      }
    }

    for (final query in <Query<Map<String, dynamic>>>[
      firestore
          .collection('conversations')
          .where('participantUids', arrayContains: uid),
      firestore.collection('conversations').where('workerUid', isEqualTo: uid),
      firestore.collection('conversations').where('employerUid', isEqualTo: uid),
    ]) {
      _conversationSubscriptions.add(
        query.snapshots().listen(onConversationSnapshot, onError: (_) {}),
      );
    }
  }

  Future<void> _onNewMatch(
    DocumentSnapshot<Map<String, dynamic>> matchDoc,
    String uid,
  ) async {
    if (_handlingMatch || !mounted) return;
    _handlingMatch = true;
    try {
      await presentMutualMatchCelebrationForMatchDoc(
        ref: ref,
        matchDoc: matchDoc,
        currentUid: uid,
        isWorker: widget.isWorker,
      );
      if (mounted) {
        refreshAfterMatchRealtime(ref, isWorker: widget.isWorker);
      }
    } finally {
      _handlingMatch = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(authStateChangesProvider);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _bindListeners();
    });
    return widget.child;
  }
}
