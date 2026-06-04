import {
  addDoc,
  collection,
  doc,
  getDocs,
  limit,
  orderBy,
  query,
  serverTimestamp,
  setDoc,
  where,
  writeBatch,
  type Firestore,
} from 'firebase/firestore';
import { db } from '../firebase/config';

export type AdminOverview = {
  totalUsers: number;
  totalWorkers: number;
  totalEmployers: number;
  activeJobs: number;
  activeMatches: number;
  ongoingChats: number;
  reportsOpen: number;
  paymentsPending: number;
  paymentsProcessing: number;
  paymentsPaid: number;
};

export type AdminUserRow = {
  uid: string;
  role: string;
  email: string;
  accountStatus: string;
  verified: boolean;
  ratingAverage: number;
  isReadyNow: boolean;
};

export type AdminJobRow = {
  id: string;
  title: string;
  employerUid: string;
  pay: string;
  status: string;
  moderationStatus: string;
};

export type AdminChatMetaRow = {
  id: string;
  matchId: string;
  lastMessageType: string;
  lastMessageText: string;
  isLocked: boolean;
  isFlagged: boolean;
  participantCount: number;
};

export type AdminReportRow = {
  id: string;
  type: string;
  status: string;
  reporterUid: string;
  targetUid: string;
  targetJobId: string;
  targetConversationId: string;
  evidenceSummary: string;
};

export type AdminRatingRow = {
  id: string;
  raterUid: string;
  rateeUid: string;
  rating: number;
  review: string;
};

export type AdminPayrollRow = {
  id: string;
  employerUid: string;
  workerUid: string;
  shiftStatus: string;
  paymentStatus: string;
  totalPay: number;
  hoursWorked: number;
};

export type AdminAnalyticsRow = {
  label: string;
  value: string;
};

function firestore(): Firestore {
  return db;
}

export async function fetchAdminOverview(): Promise<AdminOverview> {
  const fs = firestore();
  const [users, jobs, matches, chats, reports, shiftLogs] = await Promise.all([
    getDocs(collection(fs, 'users')),
    getDocs(query(collection(fs, 'job_postings'), where('status', '==', 'active'))),
    getDocs(collection(fs, 'matches')),
    getDocs(collection(fs, 'conversations')),
    getDocs(
      query(
        collection(fs, 'moderation_reports'),
        where('status', 'in', ['open', 'pending', 'in_review']),
      ),
    ),
    getDocs(collection(fs, 'shift_logs')),
  ]);

  const totalUsers = users.docs.length;
  const totalWorkers = users.docs.filter((d) => (d.data().role as string) === 'worker').length;
  const totalEmployers = users.docs.filter((d) => (d.data().role as string) === 'employer').length;
  const paymentsPending = shiftLogs.docs.filter(
    (d) => (d.data().paymentStatus as string) === 'not_paid',
  ).length;
  const paymentsProcessing = shiftLogs.docs.filter(
    (d) => (d.data().paymentStatus as string) === 'processing',
  ).length;
  const paymentsPaid = shiftLogs.docs.filter(
    (d) => (d.data().paymentStatus as string) === 'paid',
  ).length;

  return {
    totalUsers,
    totalWorkers,
    totalEmployers,
    activeJobs: jobs.docs.length,
    activeMatches: matches.docs.length,
    ongoingChats: chats.docs.length,
    reportsOpen: reports.docs.length,
    paymentsPending,
    paymentsProcessing,
    paymentsPaid,
  };
}

export async function fetchAdminUsers(limitCount = 120): Promise<AdminUserRow[]> {
  const fs = firestore();
  const [users, ratings, workerProfiles] = await Promise.all([
    getDocs(query(collection(fs, 'users'), limit(limitCount))),
    getDocs(query(collection(fs, 'ratings'), limit(600))),
    getDocs(collection(fs, 'worker_profiles')),
  ]);

  const ratingMap = new Map<string, number[]>();
  for (const docSnap of ratings.docs) {
    const data = docSnap.data();
    const ratee = String(data.rateeUid ?? '').trim();
    if (!ratee) continue;
    const value = typeof data.rating === 'number' ? data.rating : Number(data.rating);
    if (Number.isNaN(value)) continue;
    const list = ratingMap.get(ratee) ?? [];
    list.push(value);
    ratingMap.set(ratee, list);
  }

  const readyNowWorkerSet = new Set(
    workerProfiles.docs.filter((d) => d.data().isReadyNow === true).map((d) => d.id),
  );

  return users.docs.map((docSnap) => {
    const data = docSnap.data();
    const uid = docSnap.id;
    const ratingsForUser = ratingMap.get(uid) ?? [];
    const avg =
      ratingsForUser.length === 0
        ? 0
        : ratingsForUser.reduce((a, b) => a + b, 0) / ratingsForUser.length;
    return {
      uid,
      role: String(data.role ?? '').trim(),
      email: String(data.email ?? '').trim(),
      accountStatus: String(data.accountStatus ?? 'active').trim(),
      verified: data.verified === true,
      ratingAverage: avg,
      isReadyNow: readyNowWorkerSet.has(uid),
    };
  });
}

export async function fetchAdminJobs(limitCount = 200): Promise<AdminJobRow[]> {
  const snapshot = await getDocs(
    query(collection(firestore(), 'job_postings'), orderBy('updatedAt', 'desc'), limit(limitCount)),
  );
  return snapshot.docs.map((docSnap) => {
    const data = docSnap.data();
    return {
      id: docSnap.id,
      title: String(data.title ?? '').trim(),
      employerUid: String(data.employerUid ?? '').trim(),
      pay: String(data.pay ?? '').trim(),
      status: String(data.status ?? '').trim(),
      moderationStatus: String(data.moderationStatus ?? 'clean').trim(),
    };
  });
}

export async function fetchAdminChatMetadata(limitCount = 200): Promise<AdminChatMetaRow[]> {
  const snapshot = await getDocs(
    query(collection(firestore(), 'conversations'), orderBy('updatedAt', 'desc'), limit(limitCount)),
  );
  return snapshot.docs.map((docSnap) => {
    const data = docSnap.data();
    const participants = (data.participantUids as string[] | undefined) ?? [];
    return {
      id: docSnap.id,
      matchId: String(data.matchId ?? '').trim(),
      lastMessageType: String(data.lastMessageType ?? '').trim(),
      lastMessageText: String(data.lastMessageText ?? '').trim(),
      isLocked: data.isLocked === true,
      isFlagged: data.isFlagged === true,
      participantCount: participants.length,
    };
  });
}

export async function fetchAdminReports(limitCount = 200): Promise<AdminReportRow[]> {
  const snapshot = await getDocs(
    query(
      collection(firestore(), 'moderation_reports'),
      orderBy('createdAt', 'desc'),
      limit(limitCount),
    ),
  );
  return snapshot.docs.map((docSnap) => {
    const data = docSnap.data();
    return {
      id: docSnap.id,
      type: String(data.type ?? '').trim(),
      status: String(data.status ?? 'open').trim(),
      reporterUid: String(data.reporterUid ?? '').trim(),
      targetUid: String(data.targetUid ?? '').trim(),
      targetJobId: String(data.targetJobId ?? '').trim(),
      targetConversationId: String(data.targetConversationId ?? '').trim(),
      evidenceSummary: String(data.evidenceSummary ?? '').trim(),
    };
  });
}

export async function fetchAdminModerationQueue(limitCount = 120): Promise<AdminReportRow[]> {
  const reports = await fetchAdminReports(limitCount * 2);
  const queueStatuses = new Set(['open', 'pending', 'in_review']);
  return reports.filter((r) => queueStatuses.has(r.status.toLowerCase())).slice(0, limitCount);
}

export async function fetchAdminRatings(limitCount = 200): Promise<AdminRatingRow[]> {
  const snapshot = await getDocs(
    query(collection(firestore(), 'ratings'), orderBy('createdAt', 'desc'), limit(limitCount)),
  );
  return snapshot.docs.map((docSnap) => {
    const data = docSnap.data();
    return {
      id: docSnap.id,
      raterUid: String(data.raterUid ?? '').trim(),
      rateeUid: String(data.rateeUid ?? '').trim(),
      rating: typeof data.rating === 'number' ? data.rating : Number(data.rating) || 0,
      review: String(data.review ?? '').trim(),
    };
  });
}

export async function fetchAdminPayroll(limitCount = 240): Promise<AdminPayrollRow[]> {
  const snapshot = await getDocs(
    query(collection(firestore(), 'shift_logs'), orderBy('updatedAt', 'desc'), limit(limitCount)),
  );
  return snapshot.docs.map((docSnap) => {
    const data = docSnap.data();
    return {
      id: docSnap.id,
      employerUid: String(data.employerUid ?? '').trim(),
      workerUid: String(data.workerUid ?? '').trim(),
      shiftStatus: String(data.shiftStatus ?? '').trim(),
      paymentStatus: String(data.paymentStatus ?? '').trim(),
      totalPay: typeof data.totalPay === 'number' ? data.totalPay : Number(data.totalPay) || 0,
      hoursWorked:
        typeof data.hoursWorked === 'number' ? data.hoursWorked : Number(data.hoursWorked) || 0,
    };
  });
}

export async function fetchAdminAnalytics(): Promise<AdminAnalyticsRow[]> {
  const fs = firestore();
  const [users, matches, jobs, completedShifts, onboardingHowHeard] = await Promise.all([
    getDocs(collection(fs, 'users')),
    getDocs(collection(fs, 'matches')),
    getDocs(collection(fs, 'job_postings')),
    getDocs(query(collection(fs, 'shift_logs'), where('shiftStatus', '==', 'completed'))),
    getDocs(collection(fs, 'onboarding_how_heard')),
  ]);

  const activeUsers = users.docs.filter(
    (d) => (d.data().accountStatus as string | undefined) === 'active',
  ).length;
  const successRate =
    jobs.docs.length === 0
      ? 0
      : Math.round((completedShifts.docs.length / jobs.docs.length) * 100);
  const dropOff = Math.max(0, users.docs.length - onboardingHowHeard.docs.length);

  return [
    { label: 'Matches total', value: String(matches.docs.length) },
    { label: 'Active users', value: String(activeUsers) },
    { label: 'Job success rate', value: `${successRate}%` },
    { label: 'Onboarding drop-off (est.)', value: String(dropOff) },
  ];
}

async function writeAdminAudit(params: {
  adminUid: string;
  action: string;
  targetType: string;
  targetId: string;
  metadata?: Record<string, unknown>;
}): Promise<void> {
  await addDoc(collection(firestore(), 'admin_audit_logs'), {
    adminUid: params.adminUid.trim(),
    action: params.action.trim(),
    target: { type: params.targetType.trim(), id: params.targetId.trim() },
    metadata: params.metadata ?? {},
    createdAt: serverTimestamp(),
  });
}

export async function setUserAccountStatus(params: {
  adminUid: string;
  userUid: string;
  status: string;
}): Promise<void> {
  await setDoc(
    doc(firestore(), 'users', params.userUid),
    {
      accountStatus: params.status.trim(),
      updatedAt: serverTimestamp(),
      moderatedByAdminUid: params.adminUid.trim(),
    },
    { merge: true },
  );
  await writeAdminAudit({
    adminUid: params.adminUid,
    action: 'set_user_status',
    targetType: 'user',
    targetId: params.userUid,
    metadata: { status: params.status },
  });
}

export async function setUserVerification(params: {
  adminUid: string;
  userUid: string;
  verified: boolean;
}): Promise<void> {
  await setDoc(
    doc(firestore(), 'users', params.userUid),
    {
      verified: params.verified,
      updatedAt: serverTimestamp(),
      moderatedByAdminUid: params.adminUid.trim(),
    },
    { merge: true },
  );
  await writeAdminAudit({
    adminUid: params.adminUid,
    action: 'set_user_verification',
    targetType: 'user',
    targetId: params.userUid,
    metadata: { verified: params.verified },
  });
}

export async function removeFakeProfile(params: {
  adminUid: string;
  userUid: string;
  role: 'worker' | 'employer';
}): Promise<void> {
  const fs = firestore();
  const batch = writeBatch(fs);
  if (params.role === 'worker') {
    batch.delete(doc(fs, 'worker_profiles', params.userUid));
  } else {
    batch.delete(doc(fs, 'employer_profiles', params.userUid));
  }
  batch.set(
    doc(fs, 'users', params.userUid),
    {
      accountStatus: 'removed_fake',
      removedByAdminAt: serverTimestamp(),
      moderatedByAdminUid: params.adminUid.trim(),
      updatedAt: serverTimestamp(),
    },
    { merge: true },
  );
  await batch.commit();
  await writeAdminAudit({
    adminUid: params.adminUid,
    action: 'remove_fake_profile',
    targetType: 'user',
    targetId: params.userUid,
    metadata: { role: params.role },
  });
}

export async function removeJob(params: { adminUid: string; jobId: string }): Promise<void> {
  await setDoc(
    doc(firestore(), 'job_postings', params.jobId),
    {
      moderationStatus: 'removed',
      status: 'archived',
      updatedAt: serverTimestamp(),
      moderatedByAdminUid: params.adminUid.trim(),
    },
    { merge: true },
  );
  await writeAdminAudit({
    adminUid: params.adminUid,
    action: 'remove_job_listing',
    targetType: 'job_posting',
    targetId: params.jobId,
  });
}

export async function flagEmployer(params: {
  adminUid: string;
  employerUid: string;
}): Promise<void> {
  await setDoc(
    doc(firestore(), 'users', params.employerUid),
    {
      flags: { badEmployer: true, updatedAt: serverTimestamp() },
      updatedAt: serverTimestamp(),
      moderatedByAdminUid: params.adminUid.trim(),
    },
    { merge: true },
  );
  await writeAdminAudit({
    adminUid: params.adminUid,
    action: 'flag_bad_employer',
    targetType: 'user',
    targetId: params.employerUid,
  });
}

export async function lockConversation(params: {
  adminUid: string;
  conversationId: string;
  isLocked: boolean;
}): Promise<void> {
  await setDoc(
    doc(firestore(), 'conversations', params.conversationId),
    {
      isLocked: params.isLocked,
      isFlagged: true,
      updatedAt: serverTimestamp(),
      moderatedByAdminUid: params.adminUid.trim(),
    },
    { merge: true },
  );
  await writeAdminAudit({
    adminUid: params.adminUid,
    action: params.isLocked ? 'lock_conversation' : 'unlock_conversation',
    targetType: 'conversation',
    targetId: params.conversationId,
  });
}

export async function removeAbusiveMessage(params: {
  adminUid: string;
  conversationId: string;
  messageId: string;
}): Promise<void> {
  await setDoc(
    doc(firestore(), 'conversations', params.conversationId, 'messages', params.messageId),
    {
      isRemovedByAdmin: true,
      removedAt: serverTimestamp(),
      removedByAdminUid: params.adminUid.trim(),
      text: '[Removed by moderation]',
      attachmentUrl: null,
      attachmentName: null,
      attachmentSizeBytes: null,
    },
    { merge: true },
  );
  await writeAdminAudit({
    adminUid: params.adminUid,
    action: 'remove_abusive_message',
    targetType: 'chat_message',
    targetId: `${params.conversationId}/${params.messageId}`,
  });
}

export async function resolveReport(params: {
  adminUid: string;
  reportId: string;
  status: string;
  actionTaken: string;
  note: string;
}): Promise<void> {
  await setDoc(
    doc(firestore(), 'moderation_reports', params.reportId),
    {
      status: params.status.trim(),
      actionTaken: params.actionTaken.trim(),
      resolutionNote: params.note.trim(),
      resolvedAt: serverTimestamp(),
      resolvedByAdminUid: params.adminUid.trim(),
      updatedAt: serverTimestamp(),
    },
    { merge: true },
  );
  await writeAdminAudit({
    adminUid: params.adminUid,
    action: 'resolve_report',
    targetType: 'moderation_report',
    targetId: params.reportId,
    metadata: { status: params.status, actionTaken: params.actionTaken },
  });
}

export async function deleteRating(params: {
  adminUid: string;
  ratingId: string;
}): Promise<void> {
  await setDoc(
    doc(firestore(), 'ratings', params.ratingId),
    {
      isDeletedByAdmin: true,
      deletedAt: serverTimestamp(),
      deletedByAdminUid: params.adminUid.trim(),
      review: '[Removed by moderation]',
    },
    { merge: true },
  );
  await writeAdminAudit({
    adminUid: params.adminUid,
    action: 'delete_rating_review',
    targetType: 'rating',
    targetId: params.ratingId,
  });
}

export async function flagUnpaidEmployer(params: {
  adminUid: string;
  employerUid: string;
  shiftId: string;
}): Promise<void> {
  await setDoc(
    doc(firestore(), 'users', params.employerUid),
    {
      flags: {
        unpaidEmployer: true,
        relatedShiftId: params.shiftId.trim(),
        updatedAt: serverTimestamp(),
      },
      updatedAt: serverTimestamp(),
      moderatedByAdminUid: params.adminUid.trim(),
    },
    { merge: true },
  );
  await writeAdminAudit({
    adminUid: params.adminUid,
    action: 'flag_unpaid_employer',
    targetType: 'user',
    targetId: params.employerUid,
    metadata: { shiftId: params.shiftId },
  });
}
