import {
  collection,
  doc,
  getDoc,
  getDocs,
  onSnapshot,
  orderBy,
  query,
  serverTimestamp,
  setDoc,
  Timestamp,
  where,
  type Unsubscribe,
} from 'firebase/firestore';
import { isMockDataMode } from '../config/dataMode';
import type {
  ChatConversation,
  ChatMessage,
  DiscoverCandidate,
  EmployerProfile,
  InAppNotification,
  JobPosting,
  ShiftLog,
  SwipeAction,
  WorkContract,
  WorkerProfile,
  WorkerProfileDocument,
} from '../domain/types';
import { db } from '../firebase/config';
import type { UserRole } from '../lib/session';
import { mapJobPosting, toDate, toStringList } from './firestoreUtils';
import { getMockJobsMutable } from './jobPosting';
import {
  expireReadyNowIfStale,
  getMockWorkerProfileState,
  mapWorkerProfileDoc,
} from './workerReadyNow';
import {
  mockContracts,
  mockConversations,
  mockEmployerProfile,
  mockMessages,
  mockNotifications,
  mockShiftLogs,
  mockSwipeActions,
  mockWorkerProfile,
  mockWorkers,
} from './mock/fixtures';
import { swipeActionDocumentId } from './swipeActionDocumentId';
import {
  listMockContractsForEmployer,
  listMockShiftLogsForEmployer,
} from './contractsPayroll';
import { getMockContractsMutable, getMockShiftLogsMutable } from './mockPayrollStore';

function mapEmployerDocuments(raw: unknown): WorkerProfileDocument[] {
  if (!Array.isArray(raw)) return [];
  return raw
    .filter((d) => d && typeof d === 'object')
    .map((d) => {
      const doc = d as Record<string, unknown>;
      return {
        url: String(doc.url ?? ''),
        name: String(doc.name ?? 'Document'),
        sizeBytes: Number(doc.sizeBytes ?? 0),
        uploadedAtMs: Number(doc.uploadedAtMs ?? 0),
      };
    })
    .filter((d) => d.url.length > 0);
}

function mapEmployerProfileDoc(uid: string, data: Record<string, unknown>): EmployerProfile {
  return {
    uid,
    companyName: String(data.companyName ?? ''),
    location: String(data.location ?? ''),
    contactName: String(data.contactName ?? ''),
    contactEmail: String(data.contactEmail ?? ''),
    contactPhone: String(data.contactPhone ?? ''),
    description: String(data.description ?? ''),
    logoUrl: data.logoUrl ? String(data.logoUrl) : null,
    showcasePhotoUrls: Array.isArray(data.showcasePhotoUrls)
      ? (data.showcasePhotoUrls as string[]).map(String).filter((u) => u.trim())
      : [],
    showcaseVideoUrls: Array.isArray(data.showcaseVideoUrls)
      ? (data.showcaseVideoUrls as string[]).map(String).filter((u) => u.trim())
      : [],
    documents: mapEmployerDocuments(data.documents),
    createdAt: toDate(data.createdAt),
    updatedAt: toDate(data.updatedAt),
  };
}

function mapWorkContractDoc(id: string, data: Record<string, unknown>): WorkContract {
  return {
    id,
    matchId: String(data.matchId ?? ''),
    jobId: String(data.jobId ?? ''),
    conversationId: String(data.conversationId ?? ''),
    employerUid: String(data.employerUid ?? ''),
    workerUid: String(data.workerUid ?? ''),
    jobTitle: String(data.jobTitle ?? ''),
    companyName: String(data.companyName ?? ''),
    payRateLabel: String(data.payRateLabel ?? ''),
    scheduleLabel: String(data.scheduleLabel ?? ''),
    jobLocation: String(data.jobLocation ?? ''),
    termsOfWork: data.termsOfWork ? String(data.termsOfWork) : undefined,
    status: String(data.status ?? ''),
    updatedAt: toDate(data.updatedAt),
  };
}

function mapShiftLogDoc(id: string, data: Record<string, unknown>): ShiftLog {
  return {
    id,
    contractId: String(data.contractId ?? ''),
    matchId: String(data.matchId ?? ''),
    jobId: data.jobId ? String(data.jobId) : undefined,
    conversationId: data.conversationId ? String(data.conversationId) : undefined,
    workerUid: String(data.workerUid ?? ''),
    employerUid: String(data.employerUid ?? ''),
    shiftStatus: String(data.shiftStatus ?? ''),
    paymentStatus: String(data.paymentStatus ?? ''),
    hourlyRate: Number(data.hourlyRate ?? 0),
    hoursWorked: Number(data.hoursWorked ?? 0),
    totalPay: Number(data.totalPay ?? 0),
    updatedAt: toDate(data.updatedAt),
  };
}

// In-memory mock store (mutable for swipe testing)
let mockSwipeState = [...mockSwipeActions];
let mockConversationsState = [...mockConversations];
let mockMessagesState = { ...mockMessages };

export function subscribeActiveJobs(onData: (jobs: JobPosting[]) => void): Unsubscribe {
  if (isMockDataMode()) {
    onData(getMockJobsMutable().filter((j) => j.status === 'active'));
    return () => {};
  }
  const q = query(collection(db, 'job_postings'), where('status', '==', 'active'));
  return onSnapshot(q, (snap) => {
    onData(snap.docs.map((d) => mapJobPosting(d.id, d.data())));
  });
}

export function subscribeEmployerJobs(employerUid: string, onData: (jobs: JobPosting[]) => void): Unsubscribe {
  if (isMockDataMode()) {
    onData(getMockJobsMutable().filter((j) => j.employerUid === employerUid || employerUid.length > 0));
    return () => {};
  }
  const q = query(
    collection(db, 'job_postings'),
    where('employerUid', '==', employerUid),
    orderBy('updatedAt', 'desc'),
  );
  return onSnapshot(q, (snap) => {
    onData(snap.docs.map((d) => mapJobPosting(d.id, d.data())));
  });
}

export function subscribeWorkerLikes(workerUid: string, onData: (likes: SwipeAction[]) => void): Unsubscribe {
  if (isMockDataMode()) {
    onData(mockSwipeState.filter((s) => s.actorUid === workerUid && s.action === 'like'));
    return () => {};
  }
  const q = query(
    collection(db, 'swipe_actions'),
    where('actorUid', '==', workerUid),
    where('action', '==', 'like'),
  );
  return onSnapshot(q, (snap) => {
    onData(
      snap.docs.map((d) => {
        const data = d.data();
        return {
          id: d.id,
          actorUid: String(data.actorUid ?? ''),
          targetUid: String(data.targetUid ?? ''),
          actorRole: (data.actorRole as UserRole) ?? 'worker',
          targetRole: (data.targetRole as UserRole) ?? 'employer',
          action: 'like' as const,
          jobId: data.jobId ? String(data.jobId) : null,
          sourceScreen: String(data.sourceScreen ?? ''),
          inputMethod: String(data.inputMethod ?? ''),
          timestamp: toDate(data.timestamp),
        };
      }),
    );
  });
}

export function subscribeConversations(uid: string, onData: (c: ChatConversation[]) => void): Unsubscribe {
  if (isMockDataMode()) {
    onData(mockConversationsState.filter((c) => c.participantUids.includes(uid)));
    return () => {};
  }
  const q = query(collection(db, 'conversations'), where('participantUids', 'array-contains', uid));
  return onSnapshot(q, (snap) => {
    const list = snap.docs
      .map((d) => {
        const data = d.data();
        return {
          id: d.id,
          matchId: String(data.matchId ?? ''),
          participantUids: toStringList(data.participantUids),
          workerUid: data.workerUid ? String(data.workerUid) : null,
          employerUid: data.employerUid ? String(data.employerUid) : null,
          lastMessageText: data.lastMessageText ? String(data.lastMessageText) : null,
          lastMessageAt: data.lastMessageAt ? toDate(data.lastMessageAt) : null,
          updatedAt: toDate(data.updatedAt),
        };
      })
      .sort((a, b) => b.updatedAt.getTime() - a.updatedAt.getTime());
    onData(list);
  });
}

export function subscribeWorkerContracts(workerUid: string, onData: (c: WorkContract[]) => void): Unsubscribe {
  if (isMockDataMode()) {
    onData(getMockContractsMutable().filter((c) => c.workerUid === workerUid));
    return () => {};
  }
  const q = query(
    collection(db, 'work_contracts'),
    where('workerUid', '==', workerUid),
    orderBy('updatedAt', 'desc'),
  );
  return onSnapshot(q, (snap) => {
    onData(snap.docs.map((d) => mapWorkContractDoc(d.id, d.data())));
  });
}

export function subscribeEmployerContracts(employerUid: string, onData: (c: WorkContract[]) => void): Unsubscribe {
  if (isMockDataMode()) {
    onData(listMockContractsForEmployer(employerUid));
    return () => {};
  }
  const q = query(
    collection(db, 'work_contracts'),
    where('employerUid', '==', employerUid),
    orderBy('updatedAt', 'desc'),
  );
  return onSnapshot(q, (snap) => {
    onData(snap.docs.map((d) => mapWorkContractDoc(d.id, d.data())));
  });
}

export function subscribeShiftLogs(workerUid: string, onData: (s: ShiftLog[]) => void): Unsubscribe {
  if (isMockDataMode()) {
    onData(getMockShiftLogsMutable().filter((s) => s.workerUid === workerUid));
    return () => {};
  }
  const q = query(
    collection(db, 'shift_logs'),
    where('workerUid', '==', workerUid),
    orderBy('updatedAt', 'desc'),
  );
  return onSnapshot(q, (snap) => {
    onData(snap.docs.map((d) => mapShiftLogDoc(d.id, d.data())));
  });
}

export function subscribeEmployerShiftLogs(
  employerUid: string,
  onData: (s: ShiftLog[]) => void,
): Unsubscribe {
  if (isMockDataMode()) {
    onData(listMockShiftLogsForEmployer(employerUid));
    return () => {};
  }
  const q = query(
    collection(db, 'shift_logs'),
    where('employerUid', '==', employerUid),
    orderBy('updatedAt', 'desc'),
  );
  return onSnapshot(q, (snap) => {
    onData(snap.docs.map((d) => mapShiftLogDoc(d.id, d.data())));
  });
}

export async function fetchWorkerProfile(uid: string): Promise<WorkerProfile | null> {
  if (isMockDataMode()) {
    return expireReadyNowIfStale({ ...getMockWorkerProfileState(), uid });
  }
  const snap = await getDoc(doc(db, 'worker_profiles', uid));
  if (!snap.exists()) return null;
  return expireReadyNowIfStale(mapWorkerProfileDoc(uid, snap.data()));
}

export async function fetchEmployerProfile(uid: string): Promise<EmployerProfile | null> {
  if (isMockDataMode()) return { ...mockEmployerProfile, uid };
  const snap = await getDoc(doc(db, 'employer_profiles', uid));
  if (!snap.exists()) return null;
  return mapEmployerProfileDoc(uid, snap.data());
}

export async function upsertWorkerProfile(profile: WorkerProfile): Promise<void> {
  if (isMockDataMode()) return;
  await setDoc(
    doc(db, 'worker_profiles', profile.uid),
    {
      uid: profile.uid,
      firstName: profile.firstName,
      middleName: profile.middleName,
      lastName: profile.lastName,
      name: `${profile.firstName} ${profile.lastName}`.trim(),
      roleInterests: profile.roleInterests,
      skills: profile.skills,
      availability: profile.availability,
      location: profile.location,
      photoUrl: profile.photoUrl ?? '',
      videoUrl:
        profile.showcaseVideoUrls?.[0] ??
        profile.videoUrl ??
        '',
      showcasePhotoUrls: profile.showcasePhotoUrls ?? [],
      showcaseVideoUrls: profile.showcaseVideoUrls ?? [],
      documents: profile.documents ?? [],
      isReadyNow: profile.isReadyNow,
      activatedAt: profile.activatedAt ? Timestamp.fromDate(profile.activatedAt) : null,
      expiresAt: profile.expiresAt ? Timestamp.fromDate(profile.expiresAt) : null,
      updatedAt: serverTimestamp(),
      createdAt: serverTimestamp(),
    },
    { merge: true },
  );
}

export async function upsertEmployerProfile(profile: EmployerProfile): Promise<void> {
  if (isMockDataMode()) return;
  await setDoc(
    doc(db, 'employer_profiles', profile.uid),
    {
      uid: profile.uid,
      companyName: profile.companyName,
      location: profile.location,
      contactName: profile.contactName,
      contactEmail: profile.contactEmail,
      contactPhone: profile.contactPhone,
      description: profile.description,
      logoUrl: profile.logoUrl ?? '',
      showcasePhotoUrls: profile.showcasePhotoUrls ?? [],
      showcaseVideoUrls: profile.showcaseVideoUrls ?? [],
      documents: profile.documents ?? [],
      updatedAt: serverTimestamp(),
      createdAt: serverTimestamp(),
    },
    { merge: true },
  );
}

export async function saveSwipeAction(params: {
  actorUid: string;
  targetUid: string;
  action: 'like' | 'pass';
  actorRole: UserRole;
  targetRole: UserRole;
  jobId?: string | null;
  sourceScreen: string;
}): Promise<void> {
  if (params.action === 'like' && !params.jobId) {
    throw new Error('jobId is required for like actions.');
  }
  const id = swipeActionDocumentId({
    actorUid: params.actorUid,
    targetUid: params.targetUid,
    action: params.action,
    jobId: params.jobId,
  });

  if (isMockDataMode()) {
    if (mockSwipeState.some((s) => s.id === id)) return;
    mockSwipeState = [
      {
        id,
        actorUid: params.actorUid,
        targetUid: params.targetUid,
        actorRole: params.actorRole,
        targetRole: params.targetRole,
        action: params.action,
        jobId: params.jobId ?? null,
        sourceScreen: params.sourceScreen,
        inputMethod: 'button',
        timestamp: new Date(),
      },
      ...mockSwipeState,
    ];
    return;
  }

  const ref = doc(db, 'swipe_actions', id);
  const existing = await getDoc(ref);
  if (existing.exists()) return;

  await setDoc(ref, {
    actorUid: params.actorUid,
    targetUid: params.targetUid,
    actorRole: params.actorRole,
    targetRole: params.targetRole,
    action: params.action,
    jobId: params.jobId ?? null,
    sourceScreen: params.sourceScreen,
    inputMethod: 'button',
    timestamp: serverTimestamp(),
    context: { surface: params.sourceScreen },
    idempotency: { documentId: id, key: id },
  });
}

export function getMockTalentCandidates(): DiscoverCandidate[] {
  return mockWorkers;
}

export function getMockNotifications(): InAppNotification[] {
  return mockNotifications;
}

function mapMessageDoc(conversationId: string, id: string, data: Record<string, unknown>): ChatMessage {
  return {
    id,
    conversationId,
    senderUid: String(data.senderUid ?? ''),
    type: 'text',
    text: data.text ? String(data.text) : null,
    createdAt: toDate(data.createdAt),
  };
}

export async function fetchMessages(conversationId: string): Promise<ChatMessage[]> {
  if (isMockDataMode()) return mockMessagesState[conversationId] ?? [];
  const snap = await getDocs(
    query(collection(db, 'conversations', conversationId, 'messages'), orderBy('createdAt', 'desc')),
  );
  return snap.docs.map((d) => mapMessageDoc(conversationId, d.id, d.data() as Record<string, unknown>));
}

/** Live chat thread — syncs with Cloud Function–written messages. */
export function subscribeMessages(
  conversationId: string,
  onData: (messages: ChatMessage[]) => void,
): Unsubscribe {
  if (isMockDataMode()) {
    onData(mockMessagesState[conversationId] ?? []);
    return () => {};
  }
  const q = query(
    collection(db, 'conversations', conversationId, 'messages'),
    orderBy('createdAt', 'desc'),
  );
  return onSnapshot(q, (snap) => {
    onData(snap.docs.map((d) => mapMessageDoc(conversationId, d.id, d.data() as Record<string, unknown>)));
  });
}

export function subscribeWorkerProfile(
  uid: string,
  onData: (profile: WorkerProfile | null) => void,
): Unsubscribe {
  if (isMockDataMode()) {
    void fetchWorkerProfile(uid).then(onData);
    return () => {};
  }
  return onSnapshot(doc(db, 'worker_profiles', uid), (snap) => {
    if (!snap.exists()) {
      onData(null);
      return;
    }
    void expireReadyNowIfStale(mapWorkerProfileDoc(uid, snap.data())).then(onData);
  });
}

export function subscribeEmployerProfile(
  uid: string,
  onData: (profile: EmployerProfile | null) => void,
): Unsubscribe {
  if (isMockDataMode()) {
    void fetchEmployerProfile(uid).then(onData);
    return () => {};
  }
  return onSnapshot(doc(db, 'employer_profiles', uid), (snap) => {
    if (!snap.exists()) {
      onData(null);
      return;
    }
    onData(mapEmployerProfileDoc(uid, snap.data()));
  });
}

export async function sendChatMessage(params: {
  conversationId: string;
  senderUid: string;
  text: string;
}): Promise<void> {
  if (isMockDataMode()) {
    const msg: ChatMessage = {
      id: `msg-${Date.now()}`,
      conversationId: params.conversationId,
      senderUid: params.senderUid,
      type: 'text',
      text: params.text,
      createdAt: new Date(),
    };
    mockMessagesState[params.conversationId] = [msg, ...(mockMessagesState[params.conversationId] ?? [])];
    mockConversationsState = mockConversationsState.map((c) =>
      c.id === params.conversationId
        ? { ...c, lastMessageText: params.text, lastMessageAt: new Date(), updatedAt: new Date() }
        : c,
    );
    return;
  }
  const msgRef = doc(collection(db, 'conversations', params.conversationId, 'messages'));
  await setDoc(msgRef, {
    id: msgRef.id,
    conversationId: params.conversationId,
    senderUid: params.senderUid,
    type: 'text',
    text: params.text,
    createdAt: serverTimestamp(),
  });
  await setDoc(
    doc(db, 'conversations', params.conversationId),
    {
      lastMessageText: params.text,
      lastMessageType: 'text',
      lastMessageAt: serverTimestamp(),
      updatedAt: serverTimestamp(),
    },
    { merge: true },
  );
}

export async function updateJobStatus(jobId: string, status: 'active' | 'closed'): Promise<void> {
  if (isMockDataMode()) {
    const jobs = getMockJobsMutable();
    const idx = jobs.findIndex((j) => j.id === jobId);
    if (idx >= 0) jobs[idx] = { ...jobs[idx], status, updatedAt: new Date() };
    return;
  }
  await setDoc(doc(db, 'job_postings', jobId), { status, updatedAt: serverTimestamp() }, { merge: true });
}
