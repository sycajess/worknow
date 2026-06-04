import {
  collection,
  doc,
  getDoc,
  getDocs,
  limit,
  orderBy,
  query,
  serverTimestamp,
  setDoc,
  where,
} from 'firebase/firestore';
import { isMockDataMode } from '../config/dataMode';
import type { ShiftLog, WorkContract } from '../domain/types';
import { db } from '../firebase/config';
import { MOCK_JOB_ID, MOCK_WORKER_UID } from './mock/fixtures';
import {
  appendMockContract,
  appendMockShiftLog,
  getMockContractsMutable,
  getMockShiftLogsMutable,
  updateMockShiftLog,
} from './mockPayrollStore';

export type ContractMatchChoice = {
  id: string;
  workerUid: string;
  jobId: string;
  status: string;
};

export type ContractJobChoice = {
  id: string;
  title: string;
  pay: string;
  schedule: string;
  location: string;
};

export type ContractConversationChoice = {
  id: string;
  matchId: string;
};

export type ContractCreationSourceData = {
  matches: ContractMatchChoice[];
  jobs: ContractJobChoice[];
  conversations: ContractConversationChoice[];
  companyName: string;
};

export type CreateContractParams = {
  matchId: string;
  jobId: string;
  conversationId: string;
  employerUid: string;
  workerUid: string;
  jobTitle: string;
  companyName: string;
  payRateLabel: string;
  scheduleLabel: string;
  jobLocation: string;
  termsOfWork: string;
};

export type SendShiftParams = Omit<CreateContractParams, 'termsOfWork'> & {
  hourlyRate: number;
};

function contractId(): string {
  return `contract_${Date.now()}_${Math.floor(Math.random() * 1000)}`;
}

function shiftId(): string {
  return `shift_${Date.now()}_${Math.floor(Math.random() * 1000)}`;
}

async function safeQueryDocs<T>(
  run: () => Promise<T>,
  fallback: T,
): Promise<T> {
  try {
    return await run();
  } catch (e) {
    const code = (e as { code?: string })?.code;
    if (code === 'permission-denied') return fallback;
    throw e;
  }
}

export async function fetchContractCreationSourceData(
  employerUid: string,
): Promise<ContractCreationSourceData> {
  const uid = employerUid.trim();
  if (isMockDataMode()) {
    return {
      matches: [
        {
          id: 'mock_match_1',
          workerUid: MOCK_WORKER_UID,
          jobId: MOCK_JOB_ID,
          status: 'active',
        },
      ],
      jobs: [
        {
          id: MOCK_JOB_ID,
          title: 'Lead Specialty Barista',
          pay: '$25.00/hr',
          schedule: 'Fri Oct 27 • 08:00 - 16:00',
          location: 'SOMA, San Francisco',
        },
      ],
      conversations: [{ id: 'conversation_mock_match_1', matchId: 'mock_match_1' }],
      companyName: 'Artisanal Coffee Lab',
    };
  }

  const [matchSnap, jobSnap, convSnap, profileSnap] = await Promise.all([
    safeQueryDocs(
      () =>
        getDocs(
          query(
            collection(db, 'matches'),
            where('participantUids', 'array-contains', uid),
            orderBy('updatedAt', 'desc'),
            limit(120),
          ),
        ),
      null,
    ),
    safeQueryDocs(
      () =>
        getDocs(
          query(
            collection(db, 'job_postings'),
            where('employerUid', '==', uid),
            orderBy('updatedAt', 'desc'),
            limit(120),
          ),
        ),
      null,
    ),
    safeQueryDocs(
      () =>
        getDocs(
          query(
            collection(db, 'conversations'),
            where('participantUids', 'array-contains', uid),
            orderBy('updatedAt', 'desc'),
            limit(120),
          ),
        ),
      null,
    ),
    safeQueryDocs(() => getDoc(doc(db, 'employer_profiles', uid)), null),
  ]);

  const matches: ContractMatchChoice[] =
    matchSnap?.docs.map((d) => {
      const data = d.data();
      return {
        id: d.id,
        workerUid: String(data.workerUid ?? ''),
        jobId: String(data.jobId ?? ''),
        status: String(data.status ?? ''),
      };
    }) ?? [];

  const jobs: ContractJobChoice[] =
    jobSnap?.docs.map((d) => {
      const data = d.data();
      return {
        id: d.id,
        title: String(data.title ?? ''),
        pay: String(data.pay ?? ''),
        schedule: String(data.schedule ?? ''),
        location: String(data.location ?? ''),
      };
    }) ?? [];

  const conversations: ContractConversationChoice[] =
    convSnap?.docs
      .map((d) => {
        const data = d.data();
        return {
          id: d.id,
          matchId: String(data.matchId ?? ''),
        };
      })
      .filter((c) => c.matchId.length > 0) ?? [];

  const companyName = profileSnap?.exists()
    ? String(profileSnap.data()?.companyName ?? '').trim()
    : '';

  return { matches, jobs, conversations, companyName };
}

export async function createWorkContract(params: CreateContractParams): Promise<string> {
  const id = contractId();
  const payload = {
    matchId: params.matchId.trim(),
    jobId: params.jobId.trim(),
    conversationId: params.conversationId.trim(),
    employerUid: params.employerUid.trim(),
    workerUid: params.workerUid.trim(),
    jobTitle: params.jobTitle.trim(),
    companyName: params.companyName.trim(),
    payRateLabel: params.payRateLabel.trim(),
    scheduleLabel: params.scheduleLabel.trim(),
    jobLocation: params.jobLocation.trim(),
    termsOfWork: params.termsOfWork.trim(),
    status: 'pending',
    createdAt: new Date(),
    updatedAt: new Date(),
  };

  if (isMockDataMode()) {
    appendMockContract({ id, ...payload });
    return id;
  }

  await setDoc(doc(db, 'work_contracts', id), {
    ...payload,
    createdAt: serverTimestamp(),
    updatedAt: serverTimestamp(),
  });
  return id;
}

export async function sendShiftToWorker(params: SendShiftParams): Promise<string> {
  const contractIdValue = await createWorkContract({
    ...params,
    termsOfWork: '',
  });

  if (isMockDataMode()) {
    const contracts = getMockContractsMutable();
    const contract = contracts.find((c) => c.id === contractIdValue);
    if (contract) {
      contract.status = 'accepted';
      contract.updatedAt = new Date();
    }
    const shift = await startShiftFromContract({
      contract: {
        id: contractIdValue,
        matchId: params.matchId,
        jobId: params.jobId,
        conversationId: params.conversationId,
        employerUid: params.employerUid,
        workerUid: params.workerUid,
        jobTitle: params.jobTitle,
        companyName: params.companyName,
        payRateLabel: params.payRateLabel,
        scheduleLabel: params.scheduleLabel,
        jobLocation: params.jobLocation,
        termsOfWork: '',
        status: 'accepted',
        updatedAt: new Date(),
      },
      employerUid: params.employerUid,
      hourlyRate: params.hourlyRate,
    });
    return shift;
  }

  await setDoc(
    doc(db, 'work_contracts', contractIdValue),
    { status: 'accepted', updatedAt: serverTimestamp() },
    { merge: true },
  );

  const shift = await startShiftFromContract({
    contract: {
      id: contractIdValue,
      matchId: params.matchId,
      jobId: params.jobId,
      conversationId: params.conversationId,
      employerUid: params.employerUid,
      workerUid: params.workerUid,
      jobTitle: params.jobTitle,
      companyName: params.companyName,
      payRateLabel: params.payRateLabel,
      scheduleLabel: params.scheduleLabel,
      jobLocation: params.jobLocation,
      termsOfWork: '',
      status: 'accepted',
      updatedAt: new Date(),
    },
    employerUid: params.employerUid,
    hourlyRate: params.hourlyRate,
  });
  return shift;
}

export async function startShiftFromContract(params: {
  contract: WorkContract;
  employerUid: string;
  hourlyRate: number;
}): Promise<string> {
  const { contract, employerUid, hourlyRate } = params;
  const id = shiftId();
  const now = new Date();
  const shift: ShiftLog = {
    id,
    contractId: contract.id,
    matchId: contract.matchId,
    workerUid: contract.workerUid,
    employerUid: employerUid.trim(),
    shiftStatus: 'started',
    paymentStatus: 'not_paid',
    hourlyRate,
    hoursWorked: 0,
    totalPay: 0,
    updatedAt: now,
  };

  if (isMockDataMode()) {
    appendMockShiftLog(shift);
    return id;
  }

  await setDoc(doc(db, 'shift_logs', id), {
    contractId: contract.id,
    matchId: contract.matchId,
    jobId: contract.jobId,
    conversationId: contract.conversationId,
    employerUid: employerUid.trim(),
    workerUid: contract.workerUid,
    shiftStatus: 'started',
    paymentStatus: 'not_paid',
    hourlyRate,
    hoursWorked: 0,
    totalPay: 0,
    startedAt: serverTimestamp(),
    updatedAt: serverTimestamp(),
  });
  return id;
}

export async function completeShiftLog(params: {
  shiftId: string;
  employerUid: string;
  hoursWorked: number;
}): Promise<void> {
  const hours = params.hoursWorked > 0 ? params.hoursWorked : 8;

  if (isMockDataMode()) {
    const existing = getMockShiftLogsMutable().find((s) => s.id === params.shiftId);
    if (!existing) return;
    const totalPay = hours * existing.hourlyRate;
    updateMockShiftLog(params.shiftId, {
      shiftStatus: 'completed',
      hoursWorked: hours,
      totalPay,
    });
    return;
  }

  const ref = doc(db, 'shift_logs', params.shiftId);
  const snap = await getDoc(ref);
  const data = snap.data();
  if (!data) return;
  const hourlyRate = Number(data.hourlyRate ?? 0);
  const totalPay = hours * hourlyRate;
  await setDoc(
    ref,
    {
      employerUid: params.employerUid.trim(),
      shiftStatus: 'completed',
      hoursWorked: hours,
      totalPay,
      completedAt: serverTimestamp(),
      updatedAt: serverTimestamp(),
    },
    { merge: true },
  );
}

export async function updateShiftPaymentStatus(params: {
  shiftId: string;
  employerUid: string;
  paymentStatus: 'not_paid' | 'processing' | 'paid';
}): Promise<void> {
  if (isMockDataMode()) {
    updateMockShiftLog(params.shiftId, { paymentStatus: params.paymentStatus });
    return;
  }
  await setDoc(
    doc(db, 'shift_logs', params.shiftId),
    {
      employerUid: params.employerUid.trim(),
      paymentStatus: params.paymentStatus,
      updatedAt: serverTimestamp(),
    },
    { merge: true },
  );
}

export function listMockContractsForEmployer(employerUid: string): WorkContract[] {
  return getMockContractsMutable().filter((c) => c.employerUid === employerUid);
}

export function listMockShiftLogsForEmployer(employerUid: string): ShiftLog[] {
  return getMockShiftLogsMutable().filter((s) => s.employerUid === employerUid);
}
