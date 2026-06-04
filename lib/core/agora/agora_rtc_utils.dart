// Agora channel + uid helpers (aligned with `functions/src/index.ts`).

int toSignedInt32(int value) {
  value = value % 0x100000000;
  if (value >= 0x80000000) {
    value -= 0x100000000;
  }
  return value;
}

/// Stable numeric RTC uid per Firebase user — unique per account.
int computeStableAgoraRtcUid(String userUid) {
  final normalized = userUid.trim();
  var hash = 0;
  for (var i = 0; i < normalized.length; i++) {
    hash = toSignedInt32(((hash << 5) - hash) + normalized.codeUnitAt(i));
  }
  final positive = hash.abs();
  return (positive % 2147483000) + 1;
}

String toAgoraChannelName(String conversationId) {
  final normalized = conversationId
      .trim()
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '_');
  return 'conversation_$normalized';
}
