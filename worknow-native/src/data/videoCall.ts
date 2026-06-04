import {
  collection,
  doc,
  getDoc,
  limit,
  onSnapshot,
  orderBy,
  query,
  serverTimestamp,
  setDoc,
  updateDoc,
  where,
  type Unsubscribe,
} from 'firebase/firestore';
import { isMockDataMode } from '../config/dataMode';
import { db } from '../firebase/config';
import { toDate } from './firestoreUtils';

const mockCallSessions = new Map<string, VideoCallSession>();
const mockCallListeners = new Set<() => void>();

function notifyMockCallListeners(): void {
  for (const fn of mockCallListeners) fn();
}

function updateMockCall(callId: string, patch: Partial<VideoCallSession>): void {
  const prev = mockCallSessions.get(callId);
  if (!prev) return;
  mockCallSessions.set(callId, { ...prev, ...patch, updatedAt: new Date() });
  notifyMockCallListeners();
}

export type VideoCallSessionStatus =
  | 'ringing'
  | 'active'
  | 'declined'
  | 'ended'
  | 'missed';

export type VideoCallSession = {
  id: string;
  conversationId: string;
  matchId: string;
  callerUid: string;
  calleeUid: string;
  status: VideoCallSessionStatus;
  jobTitle?: string;
  createdAt?: Date;
  updatedAt?: Date;
};

export function isTerminalVideoCallStatus(status: string): boolean {
  const s = status.trim().toLowerCase();
  return s === 'declined' || s === 'ended' || s === 'missed';
}

function parseStatus(raw: unknown): VideoCallSessionStatus {
  const s = String(raw ?? 'ended').trim().toLowerCase();
  if (s === 'ringing' || s === 'active' || s === 'declined' || s === 'missed') return s;
  return 'ended';
}

function sessionFromDoc(id: string, data: Record<string, unknown>): VideoCallSession {
  return {
    id,
    conversationId: String(data.conversationId ?? ''),
    matchId: String(data.matchId ?? ''),
    callerUid: String(data.callerUid ?? ''),
    calleeUid: String(data.calleeUid ?? ''),
    status: parseStatus(data.status),
    jobTitle: data.jobTitle ? String(data.jobTitle) : undefined,
    createdAt: toDate(data.createdAt),
    updatedAt: toDate(data.updatedAt),
  };
}

export async function getVideoCallById(callId: string): Promise<VideoCallSession | null> {
  const id = callId.trim();
  if (!id) return null;
  if (isMockDataMode()) return mockCallSessions.get(id) ?? null;

  const snap = await getDoc(doc(db, 'video_call_sessions', id));
  if (!snap.exists()) return null;
  return sessionFromDoc(snap.id, snap.data() as Record<string, unknown>);
}

export async function startVideoCall(params: {
  conversationId: string;
  matchId: string;
  callerUid: string;
  calleeUid: string;
  jobId?: string;
  jobTitle?: string;
}): Promise<VideoCallSession> {
  const id = `call_${Date.now()}`;
  const trimmedCaller = params.callerUid.trim();
  const trimmedCallee = params.calleeUid.trim();
  const session: VideoCallSession = {
    id,
    conversationId: params.conversationId.trim(),
    matchId: params.matchId.trim(),
    callerUid: trimmedCaller,
    calleeUid: trimmedCallee,
    status: 'ringing',
    jobTitle: params.jobTitle?.trim() || undefined,
    createdAt: new Date(),
    updatedAt: new Date(),
  };

  if (isMockDataMode()) {
    mockCallSessions.set(id, session);
    notifyMockCallListeners();
    return session;
  }

  await setDoc(doc(db, 'video_call_sessions', id), {
    conversationId: session.conversationId,
    matchId: session.matchId,
    callerUid: trimmedCaller,
    calleeUid: trimmedCallee,
    participantUids: [trimmedCaller, trimmedCallee],
    status: 'ringing',
    jobId: params.jobId?.trim() || null,
    jobTitle: session.jobTitle ?? '',
    createdAt: serverTimestamp(),
    updatedAt: serverTimestamp(),
    endedAt: null,
    endedBy: null,
  });
  return (await getVideoCallById(id)) ?? session;
}

export async function acceptVideoCall(callId: string, currentUid: string): Promise<void> {
  if (isMockDataMode()) {
    updateMockCall(callId, { status: 'active' });
    return;
  }
  await updateDoc(doc(db, 'video_call_sessions', callId), {
    status: 'active',
    acceptedBy: currentUid.trim(),
    acceptedAt: serverTimestamp(),
    updatedAt: serverTimestamp(),
  });
}

export async function declineVideoCall(callId: string, currentUid: string): Promise<void> {
  if (isMockDataMode()) {
    updateMockCall(callId, { status: 'declined' });
    return;
  }
  await updateDoc(doc(db, 'video_call_sessions', callId), {
    status: 'declined',
    updatedAt: serverTimestamp(),
    endedAt: serverTimestamp(),
    endedBy: currentUid.trim(),
  });
}

export async function endVideoCall(callId: string, currentUid: string): Promise<void> {
  if (isMockDataMode()) {
    updateMockCall(callId, { status: 'ended' });
    return;
  }
  await updateDoc(doc(db, 'video_call_sessions', callId), {
    status: 'ended',
    updatedAt: serverTimestamp(),
    endedAt: serverTimestamp(),
    endedBy: currentUid.trim(),
  });
}

export function subscribeLatestVideoCall(
  conversationId: string,
  requesterUid: string,
  onData: (session: VideoCallSession | null) => void,
): Unsubscribe {
  if (isMockDataMode()) {
    const emit = () => {
      const latest = [...mockCallSessions.values()]
        .filter(
          (s) =>
            s.conversationId === conversationId.trim() &&
            [s.callerUid, s.calleeUid].includes(requesterUid.trim()),
        )
        .sort((a, b) => (b.updatedAt?.getTime() ?? 0) - (a.updatedAt?.getTime() ?? 0))[0];
      onData(latest ?? null);
    };
    emit();
    mockCallListeners.add(emit);
    return () => {
      mockCallListeners.delete(emit);
    };
  }
  const q = query(
    collection(db, 'video_call_sessions'),
    where('conversationId', '==', conversationId.trim()),
    where('participantUids', 'array-contains', requesterUid.trim()),
    orderBy('updatedAt', 'desc'),
    limit(1),
  );
  return onSnapshot(
    q,
    (snap) => {
      const d = snap.docs[0];
      if (!d) {
        onData(null);
        return;
      }
      onData(sessionFromDoc(d.id, d.data() as Record<string, unknown>));
    },
    () => onData(null),
  );
}
