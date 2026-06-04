/** Aligned with Flutter `MatchIdUtils` + Cloud Functions. */
function normalized(value: string): string {
  return value.trim().toLowerCase();
}

function stableKeyPart(value: string): string {
  return normalized(value).replace(/[^a-z0-9]+/g, '_');
}

export function computePairJobKey(uidA: string, uidB: string, jobId: string): string {
  const ordered = [uidA.trim(), uidB.trim()].sort();
  return [...ordered, jobId.trim()].map(stableKeyPart).join('__');
}

export function computeMatchId(pairJobKey: string): string {
  return ['match', pairJobKey]
    .map((part) => stableKeyPart(part))
    .join('__');
}

export function conversationIdFromMatchId(matchId: string): string {
  const n = matchId
    .trim()
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, '_')
    .replace(/_+/g, '_')
    .replace(/^_+|_+$/g, '');
  return `conversation_${n}`;
}
