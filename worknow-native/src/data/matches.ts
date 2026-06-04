import { doc, getDoc, serverTimestamp, setDoc } from 'firebase/firestore';
import { isMockDataMode } from '../config/dataMode';
import { db } from '../firebase/config';
import { computeMatchId, computePairJobKey, conversationIdFromMatchId } from './matchIdUtils';

const ELIGIBLE = new Set(['confirmed', 'chat_unlocked', 'pending_chat_unlock']);

/** Polls for Cloud Function–created match, then ensures conversation doc exists. */
export async function tryUnlockMutualMatch(params: {
  actorUid: string;
  otherUid: string;
  jobId: string;
}): Promise<{ unlocked: boolean; matchId?: string; conversationId?: string }> {
  const { actorUid, otherUid, jobId } = params;
  if (!actorUid.trim() || !otherUid.trim() || !jobId.trim()) {
    return { unlocked: false };
  }

  if (isMockDataMode()) {
    await new Promise((r) => setTimeout(r, 600));
    const pairJobKey = computePairJobKey(actorUid, otherUid, jobId);
    const matchId = computeMatchId(pairJobKey);
    const conversationId = conversationIdFromMatchId(matchId);
    return { unlocked: true, matchId, conversationId };
  }

  const pairJobKey = computePairJobKey(actorUid, otherUid, jobId);
  const matchId = computeMatchId(pairJobKey);
  const matchRef = doc(db, 'matches', matchId);

  for (let attempt = 0; attempt < 6; attempt++) {
    if (attempt > 0) {
      await new Promise((r) => setTimeout(r, 400 * attempt));
    }
    const snap = await getDoc(matchRef);
    if (!snap.exists()) continue;

    const data = snap.data();
    const status = String(data.status ?? '').trim().toLowerCase();
    if (!ELIGIBLE.has(status)) continue;

    const conversationId = conversationIdFromMatchId(matchId);
    const convRef = doc(db, 'conversations', conversationId);
    const existing = await getDoc(convRef);
    if (!existing.exists()) {
      const participantUids = (data.participantUids as string[] | undefined) ?? [actorUid, otherUid];
      await setDoc(convRef, {
        id: conversationId,
        matchId,
        participantUids,
        workerUid: data.workerUid ?? null,
        employerUid: data.employerUid ?? null,
        createdAt: serverTimestamp(),
        updatedAt: serverTimestamp(),
        readMarkers: {},
      });
    }
    return { unlocked: true, matchId, conversationId };
  }

  return { unlocked: false };
}
