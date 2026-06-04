import {
  collection,
  doc,
  getDoc,
  getDocs,
  limit,
  onSnapshot,
  orderBy,
  query,
  serverTimestamp,
  setDoc,
  Timestamp,
  updateDoc,
  where,
  type Unsubscribe,
} from 'firebase/firestore';
import { isMockDataMode } from '../config/dataMode';
import type {
  ScheduleAppointment,
  ScheduleAppointmentStatus,
  ScheduleProposal,
  ScheduleProposalStatus,
} from '../domain/types';
import { db } from '../firebase/config';
import { toDate } from './firestoreUtils';

export type ScheduleResponseAction = 'accept' | 'decline' | 'counter';

const mockProposals: ScheduleProposal[] = [];
const mockAppointments: ScheduleAppointment[] = [];

function normalizeScheduleType(type: string): string {
  const t = type.trim().toLowerCase();
  return t === 'trial_shift' ? 'trial_shift' : 'interview';
}

function mapProposal(id: string, data: Record<string, unknown>): ScheduleProposal {
  return {
    id,
    conversationId: String(data.conversationId ?? ''),
    matchId: String(data.matchId ?? ''),
    proposerUid: String(data.proposerUid ?? ''),
    proposedAt: toDate(data.proposedAt),
    status: (String(data.status ?? 'pending') as ScheduleProposalStatus) || 'pending',
    scheduleType: String(data.scheduleType ?? 'interview'),
    jobId: data.jobId ? String(data.jobId) : null,
    note: data.note ? String(data.note) : null,
    lastResponderUid: data.lastResponderUid ? String(data.lastResponderUid) : null,
    updatedAt: toDate(data.updatedAt),
  };
}

function mapAppointment(id: string, data: Record<string, unknown>): ScheduleAppointment {
  return {
    id,
    conversationId: String(data.conversationId ?? ''),
    matchId: String(data.matchId ?? ''),
    proposalId: String(data.proposalId ?? ''),
    scheduledAt: toDate(data.scheduledAt),
    status: (String(data.status ?? 'confirmed') as ScheduleAppointmentStatus) || 'confirmed',
    scheduleType: String(data.scheduleType ?? 'interview'),
    updatedBy: String(data.updatedBy ?? ''),
    updatedAt: toDate(data.updatedAt),
    jobId: data.jobId ? String(data.jobId) : null,
  };
}

export function subscribeScheduleProposals(
  conversationId: string,
  onData: (items: ScheduleProposal[]) => void,
): Unsubscribe {
  if (isMockDataMode()) {
    onData(
      mockProposals
        .filter((p) => p.conversationId === conversationId)
        .sort((a, b) => b.updatedAt.getTime() - a.updatedAt.getTime()),
    );
    return () => {};
  }
  const q = query(
    collection(db, 'schedule_proposals'),
    where('conversationId', '==', conversationId),
    orderBy('updatedAt', 'desc'),
  );
  return onSnapshot(q, (snap) => {
    onData(snap.docs.map((d) => mapProposal(d.id, d.data())));
  });
}

export function subscribeScheduleAppointments(
  conversationId: string,
  onData: (items: ScheduleAppointment[]) => void,
): Unsubscribe {
  if (isMockDataMode()) {
    onData(
      mockAppointments
        .filter((a) => a.conversationId === conversationId)
        .sort((a, b) => b.updatedAt.getTime() - a.updatedAt.getTime()),
    );
    return () => {};
  }
  const q = query(
    collection(db, 'schedule_appointments'),
    where('conversationId', '==', conversationId),
    orderBy('updatedAt', 'desc'),
  );
  return onSnapshot(q, (snap) => {
    onData(snap.docs.map((d) => mapAppointment(d.id, d.data())));
  });
}

export async function createScheduleProposal(params: {
  conversationId: string;
  matchId: string;
  proposerUid: string;
  proposedAt: Date;
  scheduleType: string;
  jobId?: string | null;
  note?: string | null;
}): Promise<void> {
  const scheduleType = normalizeScheduleType(params.scheduleType);
  if (isMockDataMode()) {
    const open = mockProposals.find(
      (p) =>
        p.conversationId === params.conversationId &&
        (p.status === 'pending' || p.status === 'countered'),
    );
    if (open && open.proposerUid !== params.proposerUid) {
      throw new Error('An open schedule proposal already exists.');
    }
    if (open) {
      Object.assign(open, {
        proposedAt: params.proposedAt,
        scheduleType,
        note: params.note ?? open.note,
        status: 'pending' as const,
        updatedAt: new Date(),
      });
    } else {
      mockProposals.unshift({
        id: `proposal_${Date.now()}`,
        conversationId: params.conversationId,
        matchId: params.matchId,
        proposerUid: params.proposerUid,
        proposedAt: params.proposedAt,
        status: 'pending',
        scheduleType,
        jobId: params.jobId ?? null,
        note: params.note ?? null,
        updatedAt: new Date(),
      });
    }
    return;
  }

  const openSnap = await getDocs(
    query(
      collection(db, 'schedule_proposals'),
      where('conversationId', '==', params.conversationId),
      where('status', 'in', ['pending', 'countered']),
      limit(1),
    ),
  );

  if (openSnap.empty) {
    const ref = doc(collection(db, 'schedule_proposals'));
    await setDoc(ref, {
      conversationId: params.conversationId,
      matchId: params.matchId,
      proposerUid: params.proposerUid,
      proposedAt: Timestamp.fromDate(params.proposedAt),
      status: 'pending',
      scheduleType,
      jobId: params.jobId ?? null,
      note: params.note?.trim() || null,
      createdAt: serverTimestamp(),
      updatedAt: serverTimestamp(),
    });
    return;
  }

  const openDoc = openSnap.docs[0];
  const openData = openDoc.data();
  if (String(openData.proposerUid ?? '').trim() !== params.proposerUid.trim()) {
    throw new Error('An open schedule proposal already exists.');
  }
  await updateDoc(openDoc.ref, {
    proposedAt: Timestamp.fromDate(params.proposedAt),
    status: 'pending',
    scheduleType,
    jobId: params.jobId ?? null,
    note: params.note?.trim() || openData.note || null,
    updatedAt: serverTimestamp(),
  });
}

export async function respondToScheduleProposal(params: {
  proposalId: string;
  responderUid: string;
  action: ScheduleResponseAction;
  counterProposedAt?: Date;
}): Promise<void> {
  if (isMockDataMode()) {
    const proposal = mockProposals.find((p) => p.id === params.proposalId);
    if (!proposal) throw new Error('Proposal not found');
    if (proposal.proposerUid === params.responderUid) {
      throw new Error('Cannot respond to your own proposal.');
    }
    if (proposal.status !== 'pending' && proposal.status !== 'countered') {
      throw new Error('Proposal already finalized.');
    }
    if (params.action === 'accept') {
      proposal.status = 'accepted';
      mockAppointments.unshift({
        id: `appointment_${proposal.id}`,
        conversationId: proposal.conversationId,
        matchId: proposal.matchId,
        proposalId: proposal.id,
        scheduledAt: proposal.proposedAt,
        status: 'confirmed',
        scheduleType: proposal.scheduleType,
        updatedBy: params.responderUid,
        updatedAt: new Date(),
        jobId: proposal.jobId,
      });
    } else if (params.action === 'decline') {
      proposal.status = 'declined';
    } else {
      if (!params.counterProposedAt) throw new Error('Counter time required');
      proposal.status = 'countered';
      proposal.proposedAt = params.counterProposedAt;
      proposal.proposerUid = params.responderUid;
    }
    proposal.lastResponderUid = params.responderUid;
    proposal.updatedAt = new Date();
    return;
  }

  const proposalRef = doc(db, 'schedule_proposals', params.proposalId);
  const snap = await getDoc(proposalRef);
  if (!snap.exists()) throw new Error('Proposal not found');
  const data = snap.data()!;
  const status = String(data.status ?? 'pending');
  if (status !== 'pending' && status !== 'countered') {
    throw new Error('Proposal already finalized.');
  }
  if (String(data.proposerUid ?? '').trim() === params.responderUid.trim()) {
    throw new Error('Cannot respond to your own proposal.');
  }

  const updates: Record<string, unknown> = {
    lastResponderUid: params.responderUid,
    lastRespondedAt: serverTimestamp(),
    updatedAt: serverTimestamp(),
  };

  if (params.action === 'accept') {
    updates.status = 'accepted';
    await updateDoc(proposalRef, updates);
    const appointmentId = `appointment_${params.proposalId}`;
    await setDoc(
      doc(db, 'schedule_appointments', appointmentId),
      {
        conversationId: data.conversationId,
        matchId: data.matchId,
        proposalId: params.proposalId,
        scheduledAt: data.proposedAt ?? serverTimestamp(),
        status: 'confirmed',
        scheduleType: data.scheduleType ?? 'interview',
        jobId: data.jobId ?? null,
        updatedBy: params.responderUid,
        updatedAt: serverTimestamp(),
      },
      { merge: true },
    );
    await setDoc(
      doc(db, 'conversations', String(data.conversationId)),
      {
        schedule: {
          appointmentId,
          status: 'confirmed',
          updatedAt: serverTimestamp(),
        },
      },
      { merge: true },
    );
  } else if (params.action === 'decline') {
    updates.status = 'declined';
    await updateDoc(proposalRef, updates);
  } else {
    if (!params.counterProposedAt) throw new Error('Counter time required');
    updates.status = 'countered';
    updates.proposedAt = Timestamp.fromDate(params.counterProposedAt);
    updates.proposerUid = params.responderUid;
    await updateDoc(proposalRef, updates);
  }
}

export async function fetchConversationById(
  conversationId: string,
): Promise<{ matchId: string; participantUids: string[]; jobId?: string | null } | null> {
  if (isMockDataMode()) {
    return {
      matchId: 'mock_match_1',
      participantUids: ['mock-worker-1', 'mock-employer-1'],
      jobId: 'mock-job-senior-barista',
    };
  }
  const snap = await getDoc(doc(db, 'conversations', conversationId));
  if (!snap.exists()) return null;
  const data = snap.data();
  return {
    matchId: String(data.matchId ?? ''),
    participantUids: Array.isArray(data.participantUids)
      ? (data.participantUids as string[]).map(String)
      : [],
    jobId: data.jobId ? String(data.jobId) : null,
  };
}

export function scheduleTypeLabel(type: string): string {
  return type.trim().toLowerCase() === 'trial_shift' ? 'Trial shift' : 'Interview';
}

export function isOpenProposal(proposal: ScheduleProposal): boolean {
  return proposal.status === 'pending' || proposal.status === 'countered';
}
