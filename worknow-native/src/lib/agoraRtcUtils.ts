/** Agora channel + uid helpers (aligned with `functions/src/index.ts` and Flutter). */

function toSignedInt32(value: number): number {
  let v = value % 0x100000000;
  if (v >= 0x80000000) v -= 0x100000000;
  return v;
}

/** Stable numeric RTC uid per Firebase user — unique per account. */
export function computeStableAgoraRtcUid(userUid: string): number {
  const normalized = userUid.trim();
  let hash = 0;
  for (let i = 0; i < normalized.length; i++) {
    hash = toSignedInt32((hash << 5) - hash + normalized.charCodeAt(i));
  }
  const positive = Math.abs(hash);
  return (positive % 2147483000) + 1;
}

export function toAgoraChannelName(conversationId: string): string {
  const normalized = conversationId
    .trim()
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, '_');
  return `conversation_${normalized}`;
}
