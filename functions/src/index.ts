import {setGlobalOptions} from "firebase-functions";
import {onDocumentCreated, onDocumentDeleted, onDocumentUpdated} from "firebase-functions/v2/firestore";
import {onCall, onRequest, HttpsError} from "firebase-functions/v2/https";
import {onSchedule} from "firebase-functions/v2/scheduler";
import {defineSecret} from "firebase-functions/params";
import * as logger from "firebase-functions/logger";
import {initializeApp} from "firebase-admin/app";
import {getFirestore, FieldValue, Timestamp} from "firebase-admin/firestore";
import {RtcRole, RtcTokenBuilder} from "agora-access-token";
import {executeNotificationDelivery, type NotificationEventPayload} from "./notificationDelivery.js";
import {
  conversationDocumentIdFromMatchId,
  evaluateAndCreateMutualMatch,
  processSwipeLikeForMatch,
  type MutualMatchEvaluatePayload,
} from "./mutualMatch.js";
import {
  buildSwipeFeedForUser,
  needsScheduledRebuild,
  syncRequestedAtChanged,
  type DiscoveryMode,
} from "./swipeFeedBuilder.js";
import {
  APP_PUBLIC_BASE_URL,
  createEmployerBillingPortal,
  createEmployerSubscriptionCheckout,
  handleStripeWebhook,
  STRIPE_EMPLOYER_MONTHLY_PRICE_ID,
  STRIPE_SECRET_KEY,
  STRIPE_WEBHOOK_SECRET,
} from "./stripeBilling.js";
import {
  initializeShiftRatingReminders,
  processDueShiftRatingReminders as runDueShiftRatingReminders,
} from "./shiftRatingReminders.js";
import {
  cleanupEmployerArtifacts,
  maybeCleanupRemovedEmployer,
} from "./employerAccountCleanup.js";

setGlobalOptions({
  maxInstances: 10,
  // Default compute SA lacked Firestore IAM on the `default` database.
  serviceAccount: "firebase-adminsdk-fbsvc@worknow-3af75.iam.gserviceaccount.com",
});
initializeApp();

type SwipeAction = {
  actorUid?: string;
  targetUid?: string;
  actorRole?: string;
  targetRole?: string;
  action?: string;
  jobId?: string;
};

type MatchEvent = {
  eventType?: string;
  matchId?: string;
  workerUid?: string;
  employerUid?: string;
  jobId?: string;
  source?: string;
  sourceActionIds?: string[];
};

type ChatMessageEvent = {
  senderUid?: string;
  type?: string;
  text?: string;
  attachmentName?: string;
  createdAt?: unknown;
};

type JobPostingEvent = {
  employerUid?: string;
  title?: string;
  pay?: string;
  schedule?: string;
  requiredSkills?: string;
  createdAt?: unknown;
};

type WorkerProfileEvent = {
  name?: string;
  roleInterests?: unknown;
  skills?: unknown;
  isReadyNow?: boolean;
  readyNowExpiresAtEpochMs?: number;
};

type VideoCallSessionEvent = {
  conversationId?: string;
  matchId?: string;
  callerUid?: string;
  calleeUid?: string;
  status?: string;
  createdAt?: unknown;
  updatedAt?: unknown;
  endedAt?: unknown;
  endedBy?: string;
};

type WorkContractEvent = {
  matchId?: string;
  jobId?: string;
  conversationId?: string;
  employerUid?: string;
  workerUid?: string;
  status?: string;
  jobTitle?: string;
  companyName?: string;
  payRateLabel?: string;
  scheduleLabel?: string;
};

type ShiftLogEvent = {
  contractId?: string;
  matchId?: string;
  jobId?: string;
  conversationId?: string;
  employerUid?: string;
  workerUid?: string;
  shiftStatus?: string;
  paymentStatus?: string;
  hoursWorked?: number;
  totalPay?: number;
  shiftStartAt?: unknown;
  shiftEndAt?: unknown;
  startedAt?: unknown;
};

type DeepLinkPayload = {
  routePath: string;
  fallbackRoutePath: string;
  context?: Record<string, unknown>;
};

type SubmitSwipeDecisionPayload = {
  targetUid?: string;
  actorRole?: string;
  targetRole?: string;
  action?: string;
  jobId?: string;
  idempotencyKey?: string;
};

type FinalizeSchedulePayload = {
  proposalId?: string;
  action?: "accept" | "decline" | "counter";
  counterProposedAtIso?: string;
  note?: string;
};

type ReviewEligibilityPayload = {
  matchId?: string;
  appointmentId?: string;
  rateeUid?: string;
};

type GenerateAgoraTokenPayload = {
  callId?: string;
  conversationId?: string;
  matchId?: string;
  role?: "publisher" | "subscriber";
};

const AGORA_APP_ID = defineSecret("AGORA_APP_ID");
const AGORA_APP_CERTIFICATE = defineSecret("AGORA_APP_CERTIFICATE");
const DEFAULT_AGORA_TOKEN_TTL_SECONDS = 3600;
const FIRESTORE_DATABASE_ID = "default";

function firestoreDb() {
  return getFirestore(FIRESTORE_DATABASE_ID);
}

function trimmed(value: string | undefined): string {
  return (value ?? "").trim();
}

function normalized(value: string | undefined): string {
  return trimmed(value).toLowerCase();
}

function sanitizeKeyPart(value: string): string {
  return trimmed(value).toLowerCase().replace(/[^a-z0-9]+/g, "_");
}

function buildNotificationEventId(idempotencyKey: string, targetUid: string): string {
  return `notification__${sanitizeKeyPart(idempotencyKey)}__${sanitizeKeyPart(targetUid)}`;
}

function computeStableAgoraNumericUid(uid: string): number {
  const normalizedUid = trimmed(uid);
  let hash = 0;
  for (let i = 0; i < normalizedUid.length; i += 1) {
    hash = ((hash << 5) - hash + normalizedUid.charCodeAt(i)) | 0;
  }
  const positive = Math.abs(hash);
  // RTC uid must be > 0; clamp to a safe positive int range.
  return (positive % 2147483000) + 1;
}

function toAgoraChannelName(conversationId: string): string {
  return `conversation_${sanitizeKeyPart(conversationId)}`;
}

function chatRoutePath(conversationId: string): string {
  return `/chat/${trimmed(conversationId)}`;
}

function conversationDocIdFromMatchId(matchId: string): string {
  const key = normalized(matchId)
    .replace(/[^a-z0-9]+/g, "_")
    .replace(/_+/g, "_")
    .replace(/^_+|_+$/g, "");
  return `conversation_${key}`;
}

async function createNotificationEventForTarget(input: {
  eventType: string;
  actorUid: string;
  targetUid: string;
  matchId?: string;
  conversationId?: string;
  idempotencyKey: string;
  entity: Record<string, unknown>;
  payload: Record<string, unknown>;
  deepLinkRoutePath: string;
}) {
  const db = firestoreDb();
  const docId = buildNotificationEventId(input.idempotencyKey, input.targetUid);
  await db.collection("notification_events").doc(docId).set({
    eventType: input.eventType,
    source: "system",
    actorUid: trimmed(input.actorUid),
    targetUid: trimmed(input.targetUid),
    targetUids: [trimmed(input.targetUid)],
    conversationId: trimmed(input.conversationId ?? "") || null,
    matchId: trimmed(input.matchId ?? "") || null,
    entity: input.entity,
    idempotencyKey: input.idempotencyKey,
    deepLink: {
      routePath: input.deepLinkRoutePath,
      fallbackRoutePath: "/notifications",
      context: input.payload,
    } as DeepLinkPayload,
    payload: input.payload,
    createdAt: FieldValue.serverTimestamp(),
    occurredAt: FieldValue.serverTimestamp(),
  }, {merge: true});
}

function invalidArgument(message: string): HttpsError {
  return new HttpsError("invalid-argument", message);
}

function failedPrecondition(message: string): HttpsError {
  return new HttpsError("failed-precondition", message);
}

function permissionDenied(message: string): HttpsError {
  return new HttpsError("permission-denied", message);
}

function notFound(message: string): HttpsError {
  return new HttpsError("not-found", message);
}

function toDateOrNull(value: unknown): Date | null {
  if (!value) return null;
  if (value instanceof Date) return value;
  if (value instanceof Timestamp) return value.toDate();
  if (typeof value === "string") {
    const parsed = new Date(value);
    if (!Number.isNaN(parsed.getTime())) return parsed;
  }
  return null;
}

async function writeAuditLog(input: {
  actorUid: string;
  actionType: string;
  targetEntityType: string;
  targetEntityId: string;
  outcome: "success" | "rejected";
  metadata?: Record<string, unknown>;
}) {
  const db = firestoreDb();
  const now = new Date();
  const expiresAt = new Date(now.getTime() + 1000 * 60 * 60 * 24 * 90); // 90 days retention window.
  await db.collection("audit_logs").add({
    actorUid: input.actorUid,
    actionType: input.actionType,
    targetEntity: {
      type: input.targetEntityType,
      id: input.targetEntityId,
    },
    outcome: input.outcome,
    metadata: input.metadata ?? {},
    createdAt: FieldValue.serverTimestamp(),
    expiresAt,
  });
}

export const evaluateMutualMatchOnSwipeLike = onDocumentCreated(
  {
    document: "swipe_actions/{swipeActionId}",
    database: FIRESTORE_DATABASE_ID,
  },
  async (event) => {
    const snapshot = event.data;
    if (!snapshot) return;

    const action = snapshot.data() as SwipeAction;
    const decision = normalized(action.action);
    if (decision !== "like") return;

    const db = firestoreDb();
    const swipeActionId = trimmed(event.params.swipeActionId);
    const actorRole = normalized(action.actorRole);
    const targetRole = normalized(action.targetRole);
    const actorUid = trimmed(action.actorUid);
    const targetUid = trimmed(action.targetUid);
    const jobId = trimmed(action.jobId);

    // Worker bell: employer liked this worker for a job (not employer likes).
    if (
      actorRole === "employer" &&
      targetRole === "worker" &&
      actorUid &&
      targetUid &&
      jobId
    ) {
      await createNotificationEventForTarget({
        eventType: "worker_incoming_like",
        actorUid,
        targetUid,
        idempotencyKey: `worker_incoming_like__${swipeActionId}`,
        entity: {type: "swipe_action", swipeActionId, jobId},
        payload: {swipeActionId, jobId, employerUid: actorUid},
        deepLinkRoutePath: "/worker/home?tab=matches",
      });
    }

    await processSwipeLikeForMatch(db, action, swipeActionId);
  },
);

export const cleanupEmployerOnAccountStatusChange = onDocumentUpdated(
  {
    document: "users/{userUid}",
    database: FIRESTORE_DATABASE_ID,
  },
  async (event) => {
    const before = event.data?.before.data();
    const after = event.data?.after.data();
    if (!after) return;
    await maybeCleanupRemovedEmployer(
      firestoreDb(),
      before,
      after,
      trimmed(event.params.userUid),
    );
  },
);

export const cleanupEmployerOnProfileDelete = onDocumentDeleted(
  {
    document: "employer_profiles/{employerUid}",
    database: FIRESTORE_DATABASE_ID,
  },
  async (event) => {
    const employerUid = trimmed(event.params.employerUid);
    if (!employerUid) return;
    await cleanupEmployerArtifacts(firestoreDb(), employerUid);
  },
);

/** Callable fallback so either side can trigger match evaluation after a like is saved. */
export const evaluateMutualMatch = onCall({
  cors: [
    /^http:\/\/localhost:\d+$/,
    /^http:\/\/127\.0\.0\.1:\d+$/,
    "https://worknow-3af75.web.app",
    "https://worknow-3af75.firebaseapp.com",
  ],
}, async (request) => {
  const uid = trimmed(request.auth?.uid);
  if (!uid) {
    throw permissionDenied("AUTH_REQUIRED");
  }

  const data = (request.data ?? {}) as MutualMatchEvaluatePayload;
  const workerUid = trimmed(data.workerUid);
  const employerUid = trimmed(data.employerUid);
  const jobId = trimmed(data.jobId);

  if (!workerUid || !employerUid || !jobId) {
    throw invalidArgument("INVALID_MATCH_PAYLOAD");
  }
  if (uid !== workerUid && uid !== employerUid) {
    throw permissionDenied("NOT_A_MATCH_PARTICIPANT");
  }

  const db = firestoreDb();
  try {
    const result = await evaluateAndCreateMutualMatch(db, {
      workerUid,
      employerUid,
      jobId,
      sourceSwipeActionId: trimmed(data.sourceSwipeActionId),
      triggeredByUid: uid,
    });
    return result;
  } catch (error) {
    const message = error instanceof Error ? error.message : String(error);
    logger.error("evaluateMutualMatch failed", {
      workerUid,
      employerUid,
      jobId,
      message,
      error,
    });
    throw new HttpsError("internal", "MATCH_EVALUATION_FAILED");
  }
});

export const repairConversationForMatch = onCall(async (request) => {
  const uid = trimmed(request.auth?.uid);
  if (!uid) {
    throw permissionDenied("AUTH_REQUIRED");
  }

  const data = (request.data ?? {}) as { matchId?: string };
  const matchId = trimmed(data.matchId);
  if (!matchId) {
    throw invalidArgument("INVALID_MATCH_ID");
  }

  const db = firestoreDb();
  const matchRef = db.collection("matches").doc(matchId);
  const matchSnap = await matchRef.get();
  if (!matchSnap.exists) {
    throw notFound("MATCH_NOT_FOUND");
  }

  const match = matchSnap.data() ?? {};
  const workerUid = trimmed(match.workerUid as string | undefined);
  const employerUid = trimmed(match.employerUid as string | undefined);
  if (!workerUid || !employerUid) {
    throw failedPrecondition("MATCH_PARTICIPANTS_MISSING");
  }
  if (uid !== workerUid && uid !== employerUid) {
    throw permissionDenied("NOT_A_MATCH_PARTICIPANT");
  }

  const conversationId = conversationDocIdFromMatchId(matchId);
  const conversationRef = db.collection("conversations").doc(conversationId);
  const payload: Record<string, unknown> = {
    id: conversationId,
    matchId,
    participantUids: [workerUid, employerUid],
    workerUid,
    employerUid,
    updatedAt: FieldValue.serverTimestamp(),
  };
  const existing = await conversationRef.get();
  if (!existing.exists) {
    await conversationRef.set({
      ...payload,
      readMarkers: {
        [workerUid]: null,
        [employerUid]: null,
      },
      createdAt: FieldValue.serverTimestamp(),
    }, {merge: true});
  } else {
    await conversationRef.set(payload, {merge: true});
  }

  return {
    ok: true,
    conversationId,
    matchId,
  };
});

export const submitSwipeDecision = onCall(async (request) => {
  const uid = trimmed(request.auth?.uid);
  if (!uid) {
    throw permissionDenied("AUTH_REQUIRED");
  }
  const data = (request.data ?? {}) as SubmitSwipeDecisionPayload;
  const targetUid = trimmed(data.targetUid);
  const actorRole = normalized(data.actorRole);
  const targetRole = normalized(data.targetRole);
  const action = normalized(data.action);
  const jobId = trimmed(data.jobId);
  const idempotencyKey = trimmed(data.idempotencyKey);

  if (!targetUid || !actorRole || !targetRole || (action !== "like" && action !== "pass")) {
    await writeAuditLog({
      actorUid: uid || "anonymous",
      actionType: "swipe_decision_submit",
      targetEntityType: "swipe_actions",
      targetEntityId: "invalid_payload",
      outcome: "rejected",
      metadata: {reason: "INVALID_SWIPE_PAYLOAD"},
    });
    throw invalidArgument("INVALID_SWIPE_PAYLOAD");
  }
  if (action === "like" && !jobId) {
    await writeAuditLog({
      actorUid: uid,
      actionType: "swipe_decision_submit",
      targetEntityType: "job_postings",
      targetEntityId: "missing_job_id",
      outcome: "rejected",
      metadata: {reason: "MISSING_JOB_ID_FOR_LIKE"},
    });
    throw invalidArgument("MISSING_JOB_ID_FOR_LIKE");
  }

  const db = firestoreDb();
  const actorUserRef = db.collection("users").doc(uid);
  const targetUserRef = db.collection("users").doc(targetUid);
  const jobRef = jobId ? db.collection("job_postings").doc(jobId) : null;

  const [actorSnap, targetSnap, jobSnap] = await Promise.all([
    actorUserRef.get(),
    targetUserRef.get(),
    jobRef ? jobRef.get() : Promise.resolve(null),
  ]);
  if (!actorSnap.exists || !targetSnap.exists) {
    await writeAuditLog({
      actorUid: uid,
      actionType: "swipe_decision_submit",
      targetEntityType: "users",
      targetEntityId: `${uid}__${targetUid}`,
      outcome: "rejected",
      metadata: {reason: "USER_REFERENCE_NOT_FOUND"},
    });
    throw notFound("USER_REFERENCE_NOT_FOUND");
  }
  if (action === "like" && !jobSnap?.exists) {
    await writeAuditLog({
      actorUid: uid,
      actionType: "swipe_decision_submit",
      targetEntityType: "job_postings",
      targetEntityId: jobId,
      outcome: "rejected",
      metadata: {reason: "JOB_REFERENCE_NOT_FOUND"},
    });
    throw notFound("JOB_REFERENCE_NOT_FOUND");
  }

  const decisionIdBase = `${uid}_${targetUid}_${action}_${jobId || "none"}_${idempotencyKey || "auto"}`;
  const swipeActionId = sanitizeKeyPart(decisionIdBase);
  const swipeActionRef = db.collection("swipe_actions").doc(swipeActionId);
  const existing = await swipeActionRef.get();
  if (existing.exists) {
    await writeAuditLog({
      actorUid: uid,
      actionType: "swipe_decision_submit",
      targetEntityType: "swipe_actions",
      targetEntityId: swipeActionId,
      outcome: "success",
      metadata: {result: "already_exists"},
    });
    return {outcome: "already_exists", swipeActionId};
  }

  await swipeActionRef.set({
    actorUid: uid,
    targetUid,
    actorRole,
    targetRole,
    action,
    jobId: jobId || null,
    idempotencyKey: idempotencyKey || null,
    source: "callable_submitSwipeDecision",
    createdAt: FieldValue.serverTimestamp(),
  });
  await writeAuditLog({
    actorUid: uid,
    actionType: "swipe_decision_submit",
    targetEntityType: "swipe_actions",
    targetEntityId: swipeActionId,
    outcome: "success",
    metadata: {result: "created", action, targetUid, jobId: jobId || null},
  });
  return {outcome: "created", swipeActionId};
});

export const finalizeScheduleProposal = onCall(async (request) => {
  const responderUid = trimmed(request.auth?.uid);
  if (!responderUid) {
    throw permissionDenied("AUTH_REQUIRED");
  }
  const data = (request.data ?? {}) as FinalizeSchedulePayload;
  const proposalId = trimmed(data.proposalId);
  const action = normalized(data.action) as "accept" | "decline" | "counter";
  const note = trimmed(data.note);
  if (!proposalId || !["accept", "decline", "counter"].includes(action)) {
    await writeAuditLog({
      actorUid: responderUid || "anonymous",
      actionType: "schedule_proposal_finalize",
      targetEntityType: "schedule_proposals",
      targetEntityId: proposalId || "missing",
      outcome: "rejected",
      metadata: {reason: "INVALID_FINALIZE_SCHEDULE_PAYLOAD"},
    });
    throw invalidArgument("INVALID_FINALIZE_SCHEDULE_PAYLOAD");
  }

  const db = firestoreDb();
  const proposalRef = db.collection("schedule_proposals").doc(proposalId);
  let appointmentId: string | null = null;
  let resultingStatus = "";

  await db.runTransaction(async (tx) => {
    const proposalSnap = await tx.get(proposalRef);
    if (!proposalSnap.exists) {
      await writeAuditLog({
        actorUid: responderUid,
        actionType: "schedule_proposal_finalize",
        targetEntityType: "schedule_proposals",
        targetEntityId: proposalId,
        outcome: "rejected",
        metadata: {reason: "PROPOSAL_NOT_FOUND"},
      });
      throw notFound("PROPOSAL_NOT_FOUND");
    }
    const proposal = proposalSnap.data() ?? {};
    const currentStatus = normalized(proposal.status);
    if (currentStatus !== "pending" && currentStatus !== "countered") {
      await writeAuditLog({
        actorUid: responderUid,
        actionType: "schedule_proposal_finalize",
        targetEntityType: "schedule_proposals",
        targetEntityId: proposalId,
        outcome: "rejected",
        metadata: {reason: "PROPOSAL_ALREADY_FINALIZED", currentStatus},
      });
      throw failedPrecondition("PROPOSAL_ALREADY_FINALIZED");
    }
    const proposerUid = trimmed(proposal.proposerUid);
    if (proposerUid === responderUid) {
      await writeAuditLog({
        actorUid: responderUid,
        actionType: "schedule_proposal_finalize",
        targetEntityType: "schedule_proposals",
        targetEntityId: proposalId,
        outcome: "rejected",
        metadata: {reason: "PROPOSER_CANNOT_RESPOND"},
      });
      throw permissionDenied("PROPOSER_CANNOT_RESPOND");
    }

    const updates: Record<string, unknown> = {
      lastResponderUid: responderUid,
      lastRespondedAt: FieldValue.serverTimestamp(),
      updatedAt: FieldValue.serverTimestamp(),
    };
    if (action === "accept") {
      updates.status = "accepted";
      resultingStatus = "accepted";
    } else if (action === "decline") {
      updates.status = "declined";
      resultingStatus = "declined";
    } else {
      const counterIso = trimmed(data.counterProposedAtIso);
      if (!counterIso) {
        await writeAuditLog({
          actorUid: responderUid,
          actionType: "schedule_proposal_finalize",
          targetEntityType: "schedule_proposals",
          targetEntityId: proposalId,
          outcome: "rejected",
          metadata: {reason: "COUNTER_PROPOSED_AT_REQUIRED"},
        });
        throw invalidArgument("COUNTER_PROPOSED_AT_REQUIRED");
      }
      const counterDate = new Date(counterIso);
      if (Number.isNaN(counterDate.getTime())) {
        await writeAuditLog({
          actorUid: responderUid,
          actionType: "schedule_proposal_finalize",
          targetEntityType: "schedule_proposals",
          targetEntityId: proposalId,
          outcome: "rejected",
          metadata: {reason: "INVALID_COUNTER_TIMESTAMP", counterIso},
        });
        throw invalidArgument("INVALID_COUNTER_TIMESTAMP");
      }
      updates.status = "countered";
      updates.proposedAt = counterDate;
      updates.proposerUid = responderUid;
      updates.note = note || proposal.note || null;
      resultingStatus = "countered";
    }
    tx.update(proposalRef, updates);

    if (action === "accept") {
      appointmentId = `appointment_${proposalId}`;
      const appointmentRef = db.collection("schedule_appointments").doc(appointmentId);
      tx.set(appointmentRef, {
        conversationId: proposal.conversationId,
        matchId: proposal.matchId,
        proposalId,
        scheduledAt: proposal.proposedAt ?? FieldValue.serverTimestamp(),
        status: "confirmed",
        jobId: proposal.jobId ?? null,
        updatedBy: responderUid,
        updatedAt: FieldValue.serverTimestamp(),
      }, {merge: true});
    }
  });

  await writeAuditLog({
    actorUid: responderUid,
    actionType: "schedule_proposal_finalize",
    targetEntityType: appointmentId ? "schedule_appointments" : "schedule_proposals",
    targetEntityId: appointmentId ?? proposalId,
    outcome: "success",
    metadata: {proposalId, resultingStatus, action},
  });

  return {
    status: resultingStatus,
    appointmentId,
    proposalId,
  };
});

export const validateReviewEligibility = onCall(async (request) => {
  const raterUid = trimmed(request.auth?.uid);
  if (!raterUid) {
    throw permissionDenied("AUTH_REQUIRED");
  }
  const data = (request.data ?? {}) as ReviewEligibilityPayload;
  const matchId = trimmed(data.matchId);
  const appointmentId = trimmed(data.appointmentId);
  const rateeUid = trimmed(data.rateeUid);
  if (!matchId || !appointmentId || !rateeUid) {
    await writeAuditLog({
      actorUid: raterUid || "anonymous",
      actionType: "review_eligibility_validate",
      targetEntityType: "ratings",
      targetEntityId: `${matchId || "missing"}__${appointmentId || "missing"}`,
      outcome: "rejected",
      metadata: {reason: "INVALID_REVIEW_ELIGIBILITY_PAYLOAD"},
    });
    throw invalidArgument("INVALID_REVIEW_ELIGIBILITY_PAYLOAD");
  }
  if (raterUid === rateeUid) {
    await writeAuditLog({
      actorUid: raterUid,
      actionType: "review_eligibility_validate",
      targetEntityType: "ratings",
      targetEntityId: `${matchId}__${appointmentId}`,
      outcome: "rejected",
      metadata: {reason: "SELF_RATING_NOT_ALLOWED"},
    });
    throw failedPrecondition("SELF_RATING_NOT_ALLOWED");
  }

  const db = firestoreDb();
  const appointmentRef = db.collection("schedule_appointments").doc(appointmentId);
  const matchRef = db.collection("matches").doc(matchId);
  const [appointmentSnap, matchSnap] = await Promise.all([appointmentRef.get(), matchRef.get()]);
  if (!appointmentSnap.exists) {
    await writeAuditLog({
      actorUid: raterUid,
      actionType: "review_eligibility_validate",
      targetEntityType: "schedule_appointments",
      targetEntityId: appointmentId,
      outcome: "rejected",
      metadata: {reason: "APPOINTMENT_NOT_FOUND"},
    });
    throw notFound("APPOINTMENT_NOT_FOUND");
  }
  if (!matchSnap.exists) {
    await writeAuditLog({
      actorUid: raterUid,
      actionType: "review_eligibility_validate",
      targetEntityType: "matches",
      targetEntityId: matchId,
      outcome: "rejected",
      metadata: {reason: "MATCH_NOT_FOUND"},
    });
    throw notFound("MATCH_NOT_FOUND");
  }

  const appointment = appointmentSnap.data() ?? {};
  const status = normalized(appointment.status);
  if (status !== "completed") {
    await writeAuditLog({
      actorUid: raterUid,
      actionType: "review_eligibility_validate",
      targetEntityType: "schedule_appointments",
      targetEntityId: appointmentId,
      outcome: "rejected",
      metadata: {reason: "APPOINTMENT_NOT_COMPLETED", status},
    });
    throw failedPrecondition("APPOINTMENT_NOT_COMPLETED");
  }
  if (trimmed(appointment.matchId) !== matchId) {
    await writeAuditLog({
      actorUid: raterUid,
      actionType: "review_eligibility_validate",
      targetEntityType: "matches",
      targetEntityId: matchId,
      outcome: "rejected",
      metadata: {reason: "APPOINTMENT_MATCH_MISMATCH"},
    });
    throw failedPrecondition("APPOINTMENT_MATCH_MISMATCH");
  }

  const participantUids = (matchSnap.data()?.participantUids ?? [])
    .filter((v: unknown) => typeof v === "string")
    .map((v: string) => trimmed(v));
  if (!participantUids.includes(raterUid) || !participantUids.includes(rateeUid)) {
    await writeAuditLog({
      actorUid: raterUid,
      actionType: "review_eligibility_validate",
      targetEntityType: "matches",
      targetEntityId: matchId,
      outcome: "rejected",
      metadata: {reason: "MATCH_PARTICIPANT_REQUIRED", rateeUid},
    });
    throw permissionDenied("MATCH_PARTICIPANT_REQUIRED");
  }

  await writeAuditLog({
    actorUid: raterUid,
    actionType: "review_eligibility_validate",
    targetEntityType: "ratings",
    targetEntityId: `${matchId}__${appointmentId}`,
    outcome: "success",
    metadata: {rateeUid},
  });

  return {
    eligible: true,
    reason: "OK",
    matchId,
    appointmentId,
    raterUid,
    rateeUid,
  };
});

export const generateAgoraRtcToken = onCall(
  {secrets: [AGORA_APP_ID, AGORA_APP_CERTIFICATE]},
  async (request) => {
    const requesterUid = trimmed(request.auth?.uid);
    if (!requesterUid) {
      throw permissionDenied("AUTH_REQUIRED");
    }
    const data = (request.data ?? {}) as GenerateAgoraTokenPayload;
    const callId = trimmed(data.callId);
    const conversationId = trimmed(data.conversationId);
    const matchId = trimmed(data.matchId);
    const role = normalized(data.role) === "subscriber" ? "subscriber" : "publisher";
    if (!callId || !conversationId || !matchId) {
      throw invalidArgument("INVALID_AGORA_TOKEN_PAYLOAD");
    }

    const db = firestoreDb();
    const callRef = db.collection("video_call_sessions").doc(callId);
    const conversationRef = db.collection("conversations").doc(conversationId);
    const matchRef = db.collection("matches").doc(matchId);
    const [callSnap, conversationSnap, matchSnap] = await Promise.all([
      callRef.get(),
      conversationRef.get(),
      matchRef.get(),
    ]);
    if (!callSnap.exists) {
      throw notFound("VIDEO_CALL_SESSION_NOT_FOUND");
    }
    if (!conversationSnap.exists) {
      throw notFound("CONVERSATION_NOT_FOUND");
    }
    if (!matchSnap.exists) {
      throw notFound("MATCH_NOT_FOUND");
    }

    const call = callSnap.data() ?? {};
    const callerUid = trimmed(call.callerUid as string | undefined);
    const calleeUid = trimmed(call.calleeUid as string | undefined);
    const callConversationId = trimmed(call.conversationId as string | undefined);
    const callMatchId = trimmed(call.matchId as string | undefined);
    const status = normalized(call.status as string | undefined);
    if (callConversationId !== conversationId || callMatchId !== matchId) {
      throw failedPrecondition("VIDEO_CALL_CONTEXT_MISMATCH");
    }
    if (status === "ended" || status === "declined" || status === "missed") {
      throw failedPrecondition("VIDEO_CALL_ALREADY_TERMINAL");
    }
    if (requesterUid !== callerUid && requesterUid !== calleeUid) {
      throw permissionDenied("VIDEO_CALL_PARTICIPANT_REQUIRED");
    }

    const participants = (conversationSnap.data()?.participantUids ?? [])
      .filter((v: unknown) => typeof v === "string")
      .map((v: string) => trimmed(v));
    if (!participants.includes(requesterUid)) {
      throw permissionDenied("CONVERSATION_PARTICIPANT_REQUIRED");
    }

    const matchParticipants = (matchSnap.data()?.participantUids ?? [])
      .filter((v: unknown) => typeof v === "string")
      .map((v: string) => trimmed(v));
    if (!matchParticipants.includes(requesterUid)) {
      throw permissionDenied("MATCH_PARTICIPANT_REQUIRED");
    }

    const appId = AGORA_APP_ID.value();
    const appCertificate = AGORA_APP_CERTIFICATE.value();
    if (!appId || !appCertificate) {
      throw failedPrecondition("AGORA_SECRETS_NOT_CONFIGURED");
    }

    const expiresAtEpochSec = Math.floor(Date.now() / 1000) + DEFAULT_AGORA_TOKEN_TTL_SECONDS;
    const agoraUid = computeStableAgoraNumericUid(requesterUid);
    const channelName = toAgoraChannelName(conversationId);
    const rtcRole = role === "subscriber" ? RtcRole.SUBSCRIBER : RtcRole.PUBLISHER;
    const token = RtcTokenBuilder.buildTokenWithUid(
      appId,
      appCertificate,
      channelName,
      agoraUid,
      rtcRole,
      expiresAtEpochSec,
    );

    await callRef.set({
      agoraChannelName: channelName,
      agoraTokenTtlSeconds: DEFAULT_AGORA_TOKEN_TTL_SECONDS,
      updatedAt: FieldValue.serverTimestamp(),
    }, {merge: true});

    return {
      appId,
      token,
      channelName,
      uid: agoraUid,
      expiresAtEpochSec,
      tokenTtlSeconds: DEFAULT_AGORA_TOKEN_TTL_SECONDS,
      privilegeModel: "uniform",
      authMethod: "firebase_auth_callable",
    };
  },
);

export const createNotificationEventsOnMatchCreated = onDocumentCreated(
  {
    document: "match_events/{matchEventId}",
    database: FIRESTORE_DATABASE_ID,
  },
  async (event) => {
    const snapshot = event.data;
    if (!snapshot) return;

    const payload = snapshot.data() as MatchEvent;
    const eventType = normalized(payload.eventType);
    const matchId = trimmed(payload.matchId);
    const workerUid = trimmed(payload.workerUid);
    const employerUid = trimmed(payload.employerUid);
    const jobId = trimmed(payload.jobId);
    if (eventType !== "match_created" || !matchId || !workerUid || !employerUid) {
      return;
    }

    const db = firestoreDb();
    const conversationId = conversationDocumentIdFromMatchId(matchId);
    const chatRoute = chatRoutePath(conversationId);
    const writes = [workerUid, employerUid].map((targetUid) => {
      const actorUid = targetUid === workerUid ? employerUid : workerUid;
      const idempotencyKey = `match_created__${matchId}`;
      const docId = buildNotificationEventId(idempotencyKey, targetUid);
      const ref = db.collection("notification_events").doc(docId);
      return ref.set({
        eventType: "match_created",
        source: "match_events",
        actorUid,
        targetUid,
        targetUids: [targetUid],
        entity: {
          type: "match",
          matchId,
          jobId: jobId || null,
          conversationId,
        },
        idempotencyKey,
        deepLink: {
          routePath: chatRoute,
          fallbackRoutePath: chatRoute,
          context: {
            matchId,
            conversationId,
          },
        } as DeepLinkPayload,
        payload: {
          matchId,
          jobId: jobId || null,
          sourceActionIds: payload.sourceActionIds ?? [],
        },
        createdAt: FieldValue.serverTimestamp(),
        occurredAt: FieldValue.serverTimestamp(),
      }, {merge: true});
    });
    await Promise.all(writes);
  },
);

export const createAnalyticsAndAccessOnMatchCreated = onDocumentCreated(
  {
    document: "match_events/{matchEventId}",
    database: FIRESTORE_DATABASE_ID,
  },
  async (event) => {
    const snapshot = event.data;
    if (!snapshot) return;

    const payload = snapshot.data() as MatchEvent;
    const eventType = normalized(payload.eventType);
    const matchId = trimmed(payload.matchId);
    const workerUid = trimmed(payload.workerUid);
    const employerUid = trimmed(payload.employerUid);
    const jobId = trimmed(payload.jobId);
    if (eventType !== "match_created" || !workerUid || !employerUid) {
      return;
    }

    const db = firestoreDb();
    await db.collection("analytics_events").add({
      eventType: "match_created",
      actorUid: employerUid,
      payload: {
        matchId: matchId || null,
        workerUid,
        employerUid,
        jobId: jobId || null,
      },
      source: "functions",
      createdAt: FieldValue.serverTimestamp(),
    });

    const accessDocId = `${employerUid}__${workerUid}`;
    await db.collection("employer_worker_access").doc(accessDocId).set({
      employerUid,
      workerUid,
      matchId: matchId || null,
      jobId: jobId || null,
      grantedAt: FieldValue.serverTimestamp(),
      updatedAt: FieldValue.serverTimestamp(),
    }, {merge: true});
  },
);

export const recordProfileCompletionMetric = onDocumentCreated(
  {
    document: "worker_profiles/{workerUid}",
    database: FIRESTORE_DATABASE_ID,
  },
  async (event) => {
    const snapshot = event.data;
    if (!snapshot) return;

    const workerUid = trimmed(event.params.workerUid);
    if (!workerUid) return;

    const db = firestoreDb();
    const userSnap = await db.collection("users").doc(workerUid).get();
    const userCreatedAt = toDateOrNull(userSnap.data()?.createdAt);
    const profileCreatedAt = toDateOrNull(snapshot.data()?.createdAt) ?? new Date();
    if (!userCreatedAt) return;

    const durationSec = Math.max(
      0,
      Math.round((profileCreatedAt.getTime() - userCreatedAt.getTime()) / 1000),
    );
    const underTarget = durationSec <= 5 * 60;
    await db.collection("analytics_events").doc(`metric_profile_completion__${workerUid}`).set({
      eventType: "metric_profile_completion_time",
      actorUid: workerUid,
      payload: {
        workerUid,
        durationSec,
        targetSec: 5 * 60,
        underTarget,
      },
      source: "functions",
      createdAt: FieldValue.serverTimestamp(),
    }, {merge: true});
  },
);

export const recordSwipesToMatchMetric = onDocumentCreated(
  {
    document: "match_events/{matchEventId}",
    database: FIRESTORE_DATABASE_ID,
  },
  async (event) => {
    const snapshot = event.data;
    if (!snapshot) return;

    const payload = snapshot.data() as MatchEvent;
    const eventType = normalized(payload.eventType);
    if (eventType !== "match_created") return;

    const matchId = trimmed(payload.matchId);
    const workerUid = trimmed(payload.workerUid);
    const employerUid = trimmed(payload.employerUid);
    const jobId = trimmed(payload.jobId);
    if (!matchId || !workerUid || !employerUid || !jobId) return;

    const db = firestoreDb();
    const [forward, reverse] = await Promise.all([
      db.collection("swipe_actions")
        .where("actorUid", "==", workerUid)
        .where("targetUid", "==", employerUid)
        .where("jobId", "==", jobId)
        .get(),
      db.collection("swipe_actions")
        .where("actorUid", "==", employerUid)
        .where("targetUid", "==", workerUid)
        .where("jobId", "==", jobId)
        .get(),
    ]);
    const ids = new Set<string>();
    for (const doc of [...forward.docs, ...reverse.docs]) {
      ids.add(doc.id);
    }
    const swipeCount = ids.size;
    const underTarget = swipeCount <= 10;
    await db.collection("analytics_events").doc(`metric_swipes_to_match__${matchId}`).set({
      eventType: "metric_match_swipes_to_match",
      actorUid: employerUid,
      payload: {
        matchId,
        workerUid,
        employerUid,
        jobId,
        swipeCount,
        targetMaxSwipes: 10,
        underTarget,
      },
      source: "functions",
      createdAt: FieldValue.serverTimestamp(),
    }, {merge: true});
  },
);

export const recordShiftCoordinationMetric = onDocumentCreated(
  {
    document: "schedule_appointments/{appointmentId}",
    database: FIRESTORE_DATABASE_ID,
  },
  async (event) => {
    const snapshot = event.data;
    if (!snapshot) return;

    const appointmentId = trimmed(event.params.appointmentId);
    const data = snapshot.data() as Record<string, unknown>;
    const proposalId = trimmed(data.proposalId as string | undefined);
    const matchId = trimmed(data.matchId as string | undefined);
    const conversationId = trimmed(data.conversationId as string | undefined);
    if (!appointmentId || !proposalId || !matchId) return;

    const db = firestoreDb();
    const proposalSnap = await db.collection("schedule_proposals").doc(proposalId).get();
    if (!proposalSnap.exists) return;

    const proposalData = proposalSnap.data() ?? {};
    const startedAt =
      toDateOrNull(proposalData.createdAt) ??
      toDateOrNull(proposalData.updatedAt);
    const coordinatedAt =
      toDateOrNull(data.updatedAt) ??
      toDateOrNull(data.createdAt) ??
      new Date();
    if (!startedAt) return;

    const durationSec = Math.max(
      0,
      Math.round((coordinatedAt.getTime() - startedAt.getTime()) / 1000),
    );
    const underTarget = durationSec <= 10 * 60;
    await db.collection("analytics_events")
      .doc(`metric_shift_coordination__${appointmentId}`)
      .set({
        eventType: "metric_shift_coordination_time",
        actorUid: trimmed(proposalData.proposerUid as string | undefined),
        payload: {
          appointmentId,
          proposalId,
          matchId,
          conversationId: conversationId || null,
          durationSec,
          targetSec: 10 * 60,
          underTarget,
        },
        source: "functions",
        createdAt: FieldValue.serverTimestamp(),
      }, {merge: true});
  },
);

export const createNotificationEventsOnChatMessage = onDocumentCreated(
  {
    document: "conversations/{conversationId}/messages/{messageId}",
    database: FIRESTORE_DATABASE_ID,
  },
  async (event) => {
    const snapshot = event.data;
    if (!snapshot) return;

    const data = snapshot.data() as ChatMessageEvent;
    const senderUid = trimmed(data.senderUid);
    const conversationId = trimmed(event.params.conversationId);
    const messageId = trimmed(event.params.messageId);
    if (!senderUid || !conversationId || !messageId) {
      return;
    }

    const db = firestoreDb();
    const conversationRef = db.collection("conversations").doc(conversationId);
    const conversationSnap = await conversationRef.get();
    if (!conversationSnap.exists) {
      return;
    }
    const participantUids = (conversationSnap.data()?.participantUids ?? [])
      .filter((uid: unknown) => typeof uid === "string")
      .map((uid: string) => trimmed(uid))
      .filter((uid: string) => uid.length > 0);
    const targetUids = participantUids.filter((uid: string) => uid !== senderUid);
    if (targetUids.length === 0) {
      return;
    }

    const matchId = trimmed(conversationSnap.data()?.matchId);
    const messageType = normalized(data.type) || "text";
    const preview = messageType === "text" ?
      trimmed(data.text).slice(0, 120) :
      trimmed(data.attachmentName).slice(0, 120);
    const idempotencyKey = `chat_message__${conversationId}__${messageId}`;
    const eventType = messageType === "text" ?
      "chat_message_created" :
      "chat_attachment_shared";

    await Promise.all(targetUids.map((targetUid: string) => {
      const docId = buildNotificationEventId(idempotencyKey, targetUid);
      return db.collection("notification_events").doc(docId).set({
        eventType,
        source: "messages",
        actorUid: senderUid,
        targetUid,
        targetUids: [targetUid],
        entity: {
          type: "chat_message",
          conversationId,
          messageId,
          matchId: matchId || null,
        },
        idempotencyKey,
        deepLink: {
          routePath: chatRoutePath(conversationId),
          fallbackRoutePath: "/notifications",
          context: {
            conversationId,
            messageId,
          },
        } as DeepLinkPayload,
        payload: {
          conversationId,
          messageId,
          matchId: matchId || null,
          messageType,
          preview: preview || null,
        },
        createdAt: FieldValue.serverTimestamp(),
        occurredAt: FieldValue.serverTimestamp(),
      }, {merge: true});
    }));
  },
);

export const createVideoCallIncomingNotification = onDocumentCreated(
  {
    document: "video_call_sessions/{callId}",
    database: FIRESTORE_DATABASE_ID,
  },
  async (event) => {
    const snapshot = event.data;
    if (!snapshot) return;
    const call = snapshot.data() as VideoCallSessionEvent;
    const callId = trimmed(event.params.callId);
    const callerUid = trimmed(call.callerUid);
    const calleeUid = trimmed(call.calleeUid);
    const conversationId = trimmed(call.conversationId);
    const matchId = trimmed(call.matchId);
    const status = normalized(call.status);
    if (!callId || !callerUid || !calleeUid || status !== "ringing") return;

    await createNotificationEventForTarget({
      eventType: "video_call_incoming",
      actorUid: callerUid,
      targetUid: calleeUid,
      conversationId,
      matchId,
      idempotencyKey: `video_call_incoming__${callId}`,
      entity: {type: "video_call", callId},
      payload: {callId, conversationId, matchId},
      deepLinkRoutePath: conversationId ? chatRoutePath(conversationId) : "/notifications",
    });
  },
);

export const createVideoCallStatusNotifications = onDocumentUpdated(
  {
    document: "video_call_sessions/{callId}",
    database: FIRESTORE_DATABASE_ID,
  },
  async (event) => {
    const before = event.data?.before.data() as VideoCallSessionEvent | undefined;
    const after = event.data?.after.data() as VideoCallSessionEvent | undefined;
    if (!after) return;
    const prevStatus = normalized(before?.status);
    const nextStatus = normalized(after.status);
    if (prevStatus === nextStatus) return;

    const callId = trimmed(event.params.callId);
    const db = firestoreDb();
    const callerUid = trimmed(after.callerUid);
    const calleeUid = trimmed(after.calleeUid);
    const conversationId = trimmed(after.conversationId);
    const matchId = trimmed(after.matchId);
    if (!callId || !callerUid || !calleeUid) return;

    await db.collection("video_call_logs").doc(callId).set({
      callId,
      conversationId: conversationId || null,
      matchId: matchId || null,
      callerUid,
      calleeUid,
      status: nextStatus,
      updatedAt: FieldValue.serverTimestamp(),
      endedBy: trimmed(after.endedBy),
    }, {merge: true});

    if (nextStatus === "active") {
      await Promise.all([callerUid, calleeUid].map((targetUid) =>
        createNotificationEventForTarget({
          eventType: "video_call_started",
          actorUid: callerUid,
          targetUid,
          conversationId,
          matchId,
          idempotencyKey: `video_call_started__${callId}`,
          entity: {type: "video_call", callId},
          payload: {callId, conversationId, matchId},
          deepLinkRoutePath: conversationId ? chatRoutePath(conversationId) : "/notifications",
        }),
      ));
      return;
    }

    if (nextStatus === "ended" || nextStatus === "declined" || nextStatus === "missed") {
      const targets = nextStatus === "missed" ? [calleeUid] : [callerUid, calleeUid];
      const eventType = nextStatus === "missed" ? "video_call_missed" : "video_call_ended";
      await Promise.all(targets.map((targetUid) =>
        createNotificationEventForTarget({
          eventType,
          actorUid: callerUid,
          targetUid,
          conversationId,
          matchId,
          idempotencyKey: `${eventType}__${callId}`,
          entity: {type: "video_call", callId},
          payload: {callId, conversationId, matchId, status: nextStatus},
          deepLinkRoutePath: conversationId ? chatRoutePath(conversationId) : "/notifications",
        }),
      ));
    }
  },
);

export const processMissedVideoCalls = onSchedule(
  {
    schedule: "every 1 minutes",
    timeZone: "UTC",
    retryCount: 1,
  },
  async () => {
    const db = firestoreDb();
    const cutoff = new Date(Date.now() - 60 * 1000);
    const ringing = await db.collection("video_call_sessions")
      .where("status", "==", "ringing")
      .where("updatedAt", "<=", cutoff)
      .limit(120)
      .get();
    if (ringing.docs.length === 0) return;
    const batch = db.batch();
    for (const doc of ringing.docs) {
      batch.set(doc.ref, {
        status: "missed",
        endedAt: FieldValue.serverTimestamp(),
        updatedAt: FieldValue.serverTimestamp(),
      }, {merge: true});
    }
    await batch.commit();
  },
);

export const createContractReceivedNotification = onDocumentCreated(
  {
    document: "work_contracts/{contractId}",
    database: FIRESTORE_DATABASE_ID,
  },
  async (event) => {
    const snapshot = event.data;
    if (!snapshot) return;
    const data = snapshot.data() as WorkContractEvent;
    const contractId = trimmed(event.params.contractId);
    const actorUid = trimmed(data.employerUid);
    const targetUid = trimmed(data.workerUid);
    const conversationId = trimmed(data.conversationId);
    const matchId = trimmed(data.matchId);
    if (!contractId || !actorUid || !targetUid) return;

    await createNotificationEventForTarget({
      eventType: "contract_available",
      actorUid,
      targetUid,
      conversationId,
      matchId,
      idempotencyKey: `contract_available__${contractId}`,
      entity: {type: "work_contract", contractId},
      payload: {
        contractId,
        jobId: trimmed(data.jobId),
        jobTitle: trimmed(data.jobTitle),
        companyName: trimmed(data.companyName),
        payRateLabel: trimmed(data.payRateLabel),
        scheduleLabel: trimmed(data.scheduleLabel),
      },
      deepLinkRoutePath: conversationId ? chatRoutePath(conversationId) : "/notifications",
    });
  },
);

export const createContractStatusNotifications = onDocumentUpdated(
  {
    document: "work_contracts/{contractId}",
    database: FIRESTORE_DATABASE_ID,
  },
  async (event) => {
    const before = event.data?.before.data() as WorkContractEvent | undefined;
    const after = event.data?.after.data() as WorkContractEvent | undefined;
    if (!after) return;
    const prevStatus = normalized(before?.status);
    const nextStatus = normalized(after.status);
    if (!nextStatus || prevStatus === nextStatus) return;

    const contractId = trimmed(event.params.contractId);
    const employerUid = trimmed(after.employerUid);
    const workerUid = trimmed(after.workerUid);
    const conversationId = trimmed(after.conversationId);
    const matchId = trimmed(after.matchId);
    if (!contractId || !employerUid || !workerUid) return;

    if (nextStatus === "accepted") {
      await createNotificationEventForTarget({
        eventType: "contract_accepted",
        actorUid: workerUid,
        targetUid: employerUid,
        conversationId,
        matchId,
        idempotencyKey: `contract_accepted__${contractId}`,
        entity: {type: "work_contract", contractId},
        payload: {contractId, status: nextStatus},
        deepLinkRoutePath: conversationId ? chatRoutePath(conversationId) : "/notifications",
      });
      return;
    }
    if (nextStatus === "rejected" || nextStatus === "needs_revision") {
      await createNotificationEventForTarget({
        eventType: nextStatus === "rejected" ? "contract_rejected" : "contract_needs_revision",
        actorUid: workerUid,
        targetUid: employerUid,
        conversationId,
        matchId,
        idempotencyKey: `${nextStatus}__${contractId}`,
        entity: {type: "work_contract", contractId},
        payload: {contractId, status: nextStatus},
        deepLinkRoutePath: conversationId ? chatRoutePath(conversationId) : "/notifications",
      });
    }
  },
);

export const createShiftSentNotification = onDocumentCreated(
  {
    document: "shift_logs/{shiftId}",
    database: FIRESTORE_DATABASE_ID,
  },
  async (event) => {
    const snapshot = event.data;
    if (!snapshot) return;
    const data = snapshot.data() as ShiftLogEvent;
    const shiftId = trimmed(event.params.shiftId);
    const employerUid = trimmed(data.employerUid);
    const workerUid = trimmed(data.workerUid);
    const conversationId = trimmed(data.conversationId);
    const matchId = trimmed(data.matchId);
    if (!shiftId || !employerUid || !workerUid) return;

    await createNotificationEventForTarget({
      eventType: "shift_sent",
      actorUid: employerUid,
      targetUid: workerUid,
      conversationId,
      matchId,
      idempotencyKey: `shift_sent__${shiftId}`,
      entity: {type: "shift_log", shiftId},
      payload: {shiftId, jobId: trimmed(data.jobId)},
      deepLinkRoutePath: conversationId ?
        chatRoutePath(conversationId) :
        "/worker/home?tab=work",
    });

    await initializeShiftRatingReminders(firestoreDb(), {
      shiftId,
      matchId,
      jobId: trimmed(data.jobId),
      conversationId,
      employerUid,
      workerUid,
      shiftStartAt: data.shiftStartAt,
      shiftEndAt: data.shiftEndAt,
      startedAt: data.startedAt,
    });
  },
);

export const createShiftPayrollNotifications = onDocumentUpdated(
  {
    document: "shift_logs/{shiftId}",
    database: FIRESTORE_DATABASE_ID,
  },
  async (event) => {
    const before = event.data?.before.data() as ShiftLogEvent | undefined;
    const after = event.data?.after.data() as ShiftLogEvent | undefined;
    if (!after) return;
    const shiftId = trimmed(event.params.shiftId);
    const employerUid = trimmed(after.employerUid);
    const workerUid = trimmed(after.workerUid);
    const conversationId = trimmed(after.conversationId);
    const matchId = trimmed(after.matchId);
    if (!shiftId || !employerUid || !workerUid) return;

    const prevShiftStatus = normalized(before?.shiftStatus);
    const nextShiftStatus = normalized(after.shiftStatus);
    if (nextShiftStatus === "completed" && prevShiftStatus !== "completed") {
      await createNotificationEventForTarget({
        eventType: "shift_completed",
        actorUid: employerUid,
        targetUid: workerUid,
        conversationId,
        matchId,
        idempotencyKey: `shift_completed__${shiftId}`,
        entity: {type: "shift_log", shiftId},
        payload: {
          shiftId,
          contractId: trimmed(after.contractId),
          totalPay: after.totalPay ?? null,
          hoursWorked: after.hoursWorked ?? null,
        },
        deepLinkRoutePath: conversationId ? chatRoutePath(conversationId) : "/notifications",
      });
    }

    const prevPayment = normalized(before?.paymentStatus);
    const nextPayment = normalized(after.paymentStatus);
    if (nextPayment === "paid" && prevPayment !== "paid") {
      await createNotificationEventForTarget({
        eventType: "payment_received",
        actorUid: employerUid,
        targetUid: workerUid,
        conversationId,
        matchId,
        idempotencyKey: `payment_received__${shiftId}`,
        entity: {type: "shift_log", shiftId},
        payload: {
          shiftId,
          totalPay: after.totalPay ?? null,
          contractId: trimmed(after.contractId),
        },
        deepLinkRoutePath: conversationId ? chatRoutePath(conversationId) : "/notifications",
      });
    }
  },
);

export const createWorkerJobAlertNotifications = onDocumentCreated(
  {
    document: "job_postings/{jobId}",
    database: FIRESTORE_DATABASE_ID,
  },
  async (event) => {
    const snapshot = event.data;
    if (!snapshot) return;
    const data = snapshot.data() as JobPostingEvent;
    const jobId = trimmed(event.params.jobId);
    const employerUid = trimmed(data.employerUid);
    if (!jobId || !employerUid) return;

    const db = firestoreDb();
    const workersSnap = await db.collection("user_profiles")
      .where("role", "==", "worker")
      .limit(150)
      .get();
    if (workersSnap.docs.length === 0) return;

    const payRaw = normalized(data.pay);
    const numericPay = Number.parseFloat(payRaw.replace(/[^0-9.]/g, "")) || 0;
    const isHighPaying = numericPay >= 40;
    const title = trimmed(data.title) || "New job";

    await Promise.all(workersSnap.docs.map(async (doc) => {
      const workerUid = trimmed(doc.id);
      if (!workerUid) return;
      const eventType = isHighPaying ? "high_paying_job_alert" : "job_posted_nearby";
      const idempotencyKey = `${eventType}__${jobId}`;
      await createNotificationEventForTarget({
        eventType,
        actorUid: employerUid,
        targetUid: workerUid,
        idempotencyKey,
        entity: {type: "job_posting", jobId},
        payload: {jobId, title, pay: data.pay ?? null},
        deepLinkRoutePath: "/notifications",
      });
    }));
  },
);

export const createEmployerCandidateAlerts = onDocumentCreated(
  {
    document: "worker_profiles/{workerUid}",
    database: FIRESTORE_DATABASE_ID,
  },
  async (event) => {
    const snapshot = event.data;
    if (!snapshot) return;
    const data = snapshot.data() as WorkerProfileEvent;
    const workerUid = trimmed(event.params.workerUid);
    if (!workerUid) return;

    const db = firestoreDb();
    const employersSnap = await db.collection("user_profiles")
      .where("role", "==", "employer")
      .limit(120)
      .get();
    if (employersSnap.docs.length === 0) return;

    const workerName = trimmed(data.name) || "Worker";
    const isReadyNow = Boolean(data.isReadyNow);

    if (isReadyNow) {
      await createNotificationEventForTarget({
        eventType: "ready_now_boost_active",
        actorUid: "system",
        targetUid: workerUid,
        idempotencyKey: `ready_now_boost_active__${workerUid}`,
        entity: {type: "worker_profile", workerUid},
        payload: {workerUid, workerName},
        deepLinkRoutePath: "/notifications",
      });
    }

    await Promise.all(employersSnap.docs.map(async (doc) => {
      const employerUid = trimmed(doc.id);
      if (!employerUid || employerUid === workerUid) return;
      const eventType = isReadyNow ? "high_demand_worker_alert" : "candidate_match_alert";
      const idempotencyKey = `${eventType}__${workerUid}`;
      await createNotificationEventForTarget({
        eventType,
        actorUid: workerUid,
        targetUid: employerUid,
        idempotencyKey,
        entity: {type: "worker_profile", workerUid},
        payload: {workerUid, workerName},
        deepLinkRoutePath: "/notifications",
      });
    }));
  },
);

export const sendReadyNowExpiringWarnings = onSchedule(
  {
    schedule: "every 6 hours",
    timeZone: "UTC",
    retryCount: 1,
  },
  async () => {
    const db = firestoreDb();
    const nowEpochMs = Date.now();
    const soonEpochMs = nowEpochMs + (24 * 60 * 60 * 1000);
    const workers = await db.collection("worker_profiles")
      .where("isReadyNow", "==", true)
      .where("readyNowExpiresAtEpochMs", "<=", soonEpochMs)
      .where("readyNowExpiresAtEpochMs", ">", nowEpochMs)
      .limit(120)
      .get();
    if (workers.docs.length === 0) return;

    await Promise.all(workers.docs.map(async (doc) => {
      const uid = trimmed(doc.id);
      if (!uid) return;
      await createNotificationEventForTarget({
        eventType: "ready_now_boost_expiring",
        actorUid: "system",
        targetUid: uid,
        idempotencyKey: `ready_now_boost_expiring__${uid}__${new Date().toISOString().slice(0, 10)}`,
        entity: {type: "worker_profile", workerUid: uid},
        payload: {
          workerUid: uid,
          expiresAtEpochMs: doc.data().readyNowExpiresAtEpochMs ?? null,
        },
        deepLinkRoutePath: "/notifications",
      });
    }));
  },
);

export const processPendingScheduleReminders = onSchedule(
  {
    schedule: "every 15 minutes",
    timeZone: "UTC",
    retryCount: 1,
  },
  async () => {
    const db = firestoreDb();
    const due = await db.collection("schedule_reminders")
      .where("status", "==", "pending")
      .where("triggerAt", "<=", new Date())
      .limit(120)
      .get();
    if (due.docs.length === 0) return;

    const batch = db.batch();
    for (const reminderDoc of due.docs) {
      const reminder = reminderDoc.data() as Record<string, unknown>;
      const reminderId = trimmed(reminderDoc.id);
      const targetUids = (reminder.targetUids as unknown[] ?? [])
        .filter((v: unknown) => typeof v === "string")
        .map((v) => trimmed(v as string))
        .filter(Boolean);
      const actorUid = trimmed(reminder.actorUid as string | undefined);
      const conversationId = trimmed(reminder.conversationId as string | undefined);
      const matchId = trimmed(reminder.matchId as string | undefined);
      const appointmentId = trimmed(reminder.appointmentId as string | undefined);
      if (!actorUid || targetUids.length === 0) {
        batch.set(reminderDoc.ref, {
          status: "skipped",
          processedAt: FieldValue.serverTimestamp(),
        }, {merge: true});
        continue;
      }

      for (const targetUid of targetUids) {
        const idempotencyKey = `schedule_interview_reminder__${appointmentId}__${targetUid}`;
        const docId = buildNotificationEventId(idempotencyKey, targetUid);
        batch.set(db.collection("notification_events").doc(docId), {
          eventType: "schedule_interview_reminder",
          source: "scheduling",
          actorUid,
          targetUid,
          targetUids: [targetUid],
          conversationId: conversationId || null,
          matchId: matchId || null,
          entity: {
            type: "schedule_appointment",
            appointmentId: appointmentId || null,
          },
          idempotencyKey,
          deepLink: {
            routePath: conversationId ? chatRoutePath(conversationId) : "/notifications",
            fallbackRoutePath: "/notifications",
            context: {
              appointmentId: appointmentId || null,
              matchId: matchId || null,
              conversationId: conversationId || null,
            },
          } as DeepLinkPayload,
          payload: {
            appointmentId: appointmentId || null,
            matchId: matchId || null,
            reminderId,
          },
          createdAt: FieldValue.serverTimestamp(),
          occurredAt: FieldValue.serverTimestamp(),
        }, {merge: true});
      }

      batch.set(reminderDoc.ref, {
        status: "processed",
        processedAt: FieldValue.serverTimestamp(),
      }, {merge: true});
    }
    await batch.commit();
  },
);

export const sendProfileNudgeReminders = onSchedule(
  {
    schedule: "every 24 hours",
    timeZone: "UTC",
    retryCount: 1,
  },
  async () => {
    const db = firestoreDb();
    const workers = await db.collection("worker_profiles")
      .orderBy("updatedAt", "desc")
      .limit(120)
      .get();
    if (workers.docs.length === 0) return;

    await Promise.all(workers.docs.map(async (doc) => {
      const uid = trimmed(doc.id);
      if (!uid) return;
      const data = doc.data() as Record<string, unknown>;
      const skills = (data.skills as unknown[] ?? [])
        .filter((v: unknown) => typeof v === "string")
        .map((v) => trimmed(v as string))
        .filter(Boolean);
      const mediaUrls = (data.mediaUrls as unknown[] ?? [])
        .filter((v: unknown) => typeof v === "string")
        .map((v) => trimmed(v as string))
        .filter(Boolean);

      if (skills.length === 0) {
        await createNotificationEventForTarget({
          eventType: "add_skills_reminder",
          actorUid: "system",
          targetUid: uid,
          idempotencyKey: `add_skills_reminder__${uid}__daily`,
          entity: {type: "worker_profile", workerUid: uid},
          payload: {workerUid: uid},
          deepLinkRoutePath: "/notifications",
        });
      }
      if (mediaUrls.length === 0) {
        await createNotificationEventForTarget({
          eventType: "upload_resume_reminder",
          actorUid: "system",
          targetUid: uid,
          idempotencyKey: `upload_resume_reminder__${uid}__daily`,
          entity: {type: "worker_profile", workerUid: uid},
          payload: {workerUid: uid},
          deepLinkRoutePath: "/notifications",
        });
      }
      if (skills.length === 0 && mediaUrls.length === 0) {
        await createNotificationEventForTarget({
          eventType: "profile_incomplete_reminder",
          actorUid: "system",
          targetUid: uid,
          idempotencyKey: `profile_incomplete_reminder__${uid}__daily`,
          entity: {type: "worker_profile", workerUid: uid},
          payload: {workerUid: uid},
          deepLinkRoutePath: "/notifications",
        });
      }
    }));
  },
);

export const buildSwipeFeedOnSyncRequest = onDocumentUpdated(
  {
    document: "swipe_feed/{userId}",
    database: FIRESTORE_DATABASE_ID,
  },
  async (event) => {
    const before = event.data?.before.data() as Record<string, unknown> | undefined;
    const after = event.data?.after.data() as Record<string, unknown> | undefined;
    if (!after) return;

    if (!syncRequestedAtChanged(before, after)) return;
    if (after.buildInProgress === true) return;

    const userId = trimmed(event.params.userId);
    if (!userId) return;

    const syncMode = trimmed(after.syncMode as string | undefined);
    const mode = syncMode === "workerJobs" || syncMode === "employerWorkers" ?
      (syncMode as DiscoveryMode) :
      undefined;

    try {
      await buildSwipeFeedForUser(userId, mode);
    } catch (err) {
      const msg = err instanceof Error ? err.message : String(err);
      logger.error("buildSwipeFeedOnSyncRequest failed", {userId, error: msg});
    }
  },
);

export const processShiftRatingRemindersScheduled = onSchedule(
  {
    schedule: "every 24 hours",
    timeZone: "UTC",
    retryCount: 1,
  },
  async () => {
    await runDueShiftRatingReminders(firestoreDb());
  },
);

export const rebuildStaleSwipeFeedsScheduled = onSchedule(
  {
    schedule: "every 6 hours",
    timeZone: "UTC",
    retryCount: 1,
  },
  async () => {
    const snapshot = await firestoreDb().collection("swipe_feed").limit(80).get();
    let rebuilt = 0;
    for (const doc of snapshot.docs) {
      const data = doc.data() as Record<string, unknown>;
      if (data.buildInProgress === true) continue;
      if (!needsScheduledRebuild(data)) continue;
      const syncMode = trimmed(data.syncMode as string | undefined);
      const mode = syncMode === "workerJobs" || syncMode === "employerWorkers" ?
        (syncMode as DiscoveryMode) :
        undefined;
      try {
        await buildSwipeFeedForUser(doc.id, mode);
        rebuilt += 1;
      } catch (err) {
        const msg = err instanceof Error ? err.message : String(err);
        logger.warn("rebuildStaleSwipeFeedsScheduled item failed", {
          userId: doc.id,
          error: msg,
        });
      }
    }
    logger.info("rebuildStaleSwipeFeedsScheduled complete", {rebuilt});
  },
);

export const deliverNotificationEventChannels = onDocumentCreated(
  {
    document: "notification_events/{eventId}",
    database: FIRESTORE_DATABASE_ID,
  },
  async (event) => {
    const snapshot = event.data;
    if (!snapshot) return;

    const db = firestoreDb();
    const eventId = trimmed(event.params.eventId);
    const data = snapshot.data() as NotificationEventPayload;

    try {
      const {deliveryField} = await executeNotificationDelivery(db, eventId, data);
      await db.collection("notification_events").doc(eventId).set(
        {delivery: deliveryField},
        {merge: true},
      );
    } catch (err) {
      const msg = err instanceof Error ? err.message : String(err);
      logger.error("deliverNotificationEventChannels failed", {eventId, error: msg});
      await db.collection("notification_events").doc(eventId).set(
        {
          delivery: {
            channels: {
              inApp: {status: "failed", error: msg},
              push: {status: "failed", error: msg},
            },
            updatedAt: FieldValue.serverTimestamp(),
          },
        },
        {merge: true},
      );
    }
  },
);

/** Employer monthly subscription — Stripe Checkout (employer role only). */
export const createEmployerSubscriptionCheckoutSession = onCall({
  secrets: [STRIPE_SECRET_KEY],
  cors: [
    /^http:\/\/localhost:\d+$/,
    /^http:\/\/127\.0\.0\.1:\d+$/,
    "https://worknow-3af75.web.app",
    "https://worknow-3af75.firebaseapp.com",
  ],
}, async (request) => {
  const uid = trimmed(request.auth?.uid);
  if (!uid) {
    throw permissionDenied("AUTH_REQUIRED");
  }
  const db = firestoreDb();
  try {
    return await createEmployerSubscriptionCheckout(
      db,
      STRIPE_SECRET_KEY.value(),
      STRIPE_EMPLOYER_MONTHLY_PRICE_ID.value(),
      APP_PUBLIC_BASE_URL.value(),
      uid,
      trimmed(request.auth?.token?.email as string | undefined) || null,
    );
  } catch (error) {
    if (error instanceof HttpsError) throw error;
    const message = error instanceof Error ? error.message : String(error);
    logger.error("createEmployerSubscriptionCheckoutSession failed", {uid, message});
    throw new HttpsError("internal", "CHECKOUT_FAILED");
  }
});

/** Stripe Customer Portal — update card, cancel, view invoices (employer only). */
export const createEmployerBillingPortalSession = onCall({
  secrets: [STRIPE_SECRET_KEY],
  cors: [
    /^http:\/\/localhost:\d+$/,
    /^http:\/\/127\.0\.0\.1:\d+$/,
    "https://worknow-3af75.web.app",
    "https://worknow-3af75.firebaseapp.com",
  ],
}, async (request) => {
  const uid = trimmed(request.auth?.uid);
  if (!uid) {
    throw permissionDenied("AUTH_REQUIRED");
  }
  const db = firestoreDb();
  try {
    return await createEmployerBillingPortal(
      db,
      STRIPE_SECRET_KEY.value(),
      APP_PUBLIC_BASE_URL.value(),
      uid,
    );
  } catch (error) {
    if (error instanceof HttpsError) throw error;
    const message = error instanceof Error ? error.message : String(error);
    logger.error("createEmployerBillingPortalSession failed", {uid, message});
    throw new HttpsError("internal", "PORTAL_FAILED");
  }
});

/** Stripe webhooks — updates `employer_billing/{employerUid}` (no client writes). */
export const stripeWebhook = onRequest(
  {
    secrets: [STRIPE_SECRET_KEY, STRIPE_WEBHOOK_SECRET],
    cors: false,
    // Do not set invoker: "public" — org policy blocks allUsers IAM bindings.
    // Public access is enabled via Cloud Run invoker IAM check disabled instead.
  },
  async (req, res) => {
    if (req.method !== "POST") {
      res.status(405).send("Method Not Allowed");
      return;
    }
    const rawBody = req.rawBody;
    if (!rawBody || rawBody.length === 0) {
      res.status(400).send("Missing body");
      return;
    }
    try {
      await handleStripeWebhook(
        firestoreDb(),
        STRIPE_SECRET_KEY.value(),
        STRIPE_WEBHOOK_SECRET.value(),
        rawBody,
        req.header("stripe-signature"),
      );
      res.status(200).json({received: true});
    } catch (error) {
      if (error instanceof HttpsError) {
        res.status(error.httpErrorCode.status).send(error.message);
        return;
      }
      logger.error("stripeWebhook failed", {error});
      res.status(500).send("Webhook handler failed");
    }
  },
);
