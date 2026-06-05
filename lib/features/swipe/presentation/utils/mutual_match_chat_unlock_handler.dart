import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/mutual_match_providers.dart';
import 'mutual_match_chat_refresh.dart';

/// Ensures chat is unlocked for the current user when a match exists (no UI).
Future<void> ensureChatUnlockedForMatchDoc({
  required WidgetRef ref,
  required String matchId,
  required String currentUid,
  bool refreshLists = true,
}) async {
  final trimmedMatchId = matchId.trim();
  final trimmedUid = currentUid.trim();
  if (trimmedMatchId.isEmpty || trimmedUid.isEmpty) return;

  try {
    await ref.read(mutualMatchChatUnlockProvider).ensureChatUnlockedForMatch(
          matchId: trimmedMatchId,
          requesterUid: trimmedUid,
        );
  } catch (_) {
    // Conversation may already exist from Cloud Functions; refresh list anyway.
  } finally {
    if (refreshLists) {
      refreshAfterMatchRealtime(ref);
    }
  }
}

/// True when this device should show the full-screen match celebration.
bool shouldShowMatchCelebrationFor({
  required Map<String, dynamic> matchData,
  required String currentUid,
}) {
  final matchedByUid = (matchData['matchedByUid'] as String? ?? '').trim();
  final normalizedCurrent = currentUid.trim();
  if (matchedByUid.isEmpty || normalizedCurrent.isEmpty) return false;
  return matchedByUid == normalizedCurrent;
}

bool shouldShowMatchCelebrationForDoc({
  required DocumentSnapshot<Map<String, dynamic>> matchDoc,
  required String currentUid,
}) {
  return shouldShowMatchCelebrationFor(
    matchData: matchDoc.data() ?? <String, dynamic>{},
    currentUid: currentUid,
  );
}
