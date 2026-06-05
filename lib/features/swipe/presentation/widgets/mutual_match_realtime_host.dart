import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_providers.dart';
import '../utils/mutual_match_celebration_from_match.dart';
import '../utils/mutual_match_chat_refresh.dart';
import '../utils/mutual_match_chat_unlock_handler.dart';

/// Listens for new matches so both likers unlock chat in real time.
/// Match animation only plays for [matches.matchedByUid] (second liker).
/// Conversation updates are handled by [chatConversationsProvider].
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
  final Set<String> _knownMatchIds = <String>{};
  var _seededMatches = false;
  String? _boundUid;
  var _handlingMatch = false;

  @override
  void dispose() {
    _matchSubscription?.cancel();
    super.dispose();
  }

  void _bindListeners() {
    final uid = ref.read(authRepositoryProvider).getCurrentUser()?.uid.trim();
    if (uid == null || uid.isEmpty) {
      _matchSubscription?.cancel();
      _matchSubscription = null;
      _boundUid = null;
      _seededMatches = false;
      _knownMatchIds.clear();
      return;
    }
    if (_boundUid == uid && _matchSubscription != null) {
      return;
    }

    _matchSubscription?.cancel();
    _boundUid = uid;
    _seededMatches = false;
    _knownMatchIds.clear();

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
          }
          _seededMatches = true;
          refreshAfterMatchRealtime(ref);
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
              ),
            );
          }
        }
      },
      onError: (_) {},
    );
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
