import {FieldValue, Firestore} from "firebase-admin/firestore";
import * as logger from "firebase-functions/logger";

export type SwipeLikeAction = {
  actorUid?: string;
  targetUid?: string;
  actorRole?: string;
  targetRole?: string;
  action?: string;
  jobId?: string;
};

export type MutualMatchEvaluatePayload = {
  workerUid?: string;
  employerUid?: string;
  jobId?: string;
  sourceSwipeActionId?: string;
  /** Fallback when swipe action id is missing (callable auth uid). */
  triggeredByUid?: string;
};

export type MutualMatchEvaluateResult = {
  outcome:
    | "created"
    | "already_exists"
    | "no_match_yet"
    | "invalid_payload"
    | "job_not_found"
    | "job_employer_mismatch";
  matchId?: string;
  pairJobKey?: string;
};

function trimmed(value: string | undefined): string {
  return (value ?? "").trim();
}

function normalized(value: string | undefined): string {
  return trimmed(value).toLowerCase();
}

function stableKeyPart(value: string): string {
  return normalized(value).replace(/[^a-z0-9]+/g, "_");
}

export function computePairJobKey(uidA: string, uidB: string, jobId: string): string {
  const orderedPair = [uidA, uidB]
    .map((uid) => trimmed(uid))
    .sort((left, right) => left.localeCompare(right));
  return [...orderedPair, jobId]
    .map((part) => stableKeyPart(part))
    .join("__");
}

export function computeMatchId(pairJobKey: string): string {
  return ["match", pairJobKey]
    .map((part) => normalized(part).replace(/[^a-z0-9]+/g, "_"))
    .join("__");
}

export function conversationDocumentIdFromMatchId(matchId: string): string {
  const normalized = trimmed(matchId)
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, "_")
    .replace(/_+/g, "_")
    .replace(/^_+|_+$/g, "");
  return `conversation_${normalized}`;
}

function includesId(values: unknown, id: string): boolean {
  if (!Array.isArray(values)) return false;
  return values.some((value) => trimmed(String(value)) === id);
}

export function resolveParticipantsFromSwipe(action: SwipeLikeAction): {
  workerUid: string;
  employerUid: string;
  jobId: string;
} | null {
  const actorUid = trimmed(action.actorUid);
  const targetUid = trimmed(action.targetUid);
  const jobId = trimmed(action.jobId);
  const actorRole = normalized(action.actorRole);
  const targetRole = normalized(action.targetRole);
  const decision = normalized(action.action);

  if (decision !== "like" || !actorUid || !targetUid || !jobId) {
    return null;
  }

  if (actorRole === "worker" && targetRole === "employer") {
    return {workerUid: actorUid, employerUid: targetUid, jobId};
  }
  if (actorRole === "employer" && targetRole === "worker") {
    return {workerUid: targetUid, employerUid: actorUid, jobId};
  }
  return null;
}

function isWorkerJobLike(data: SwipeLikeAction, workerUid: string, jobId: string): boolean {
  return normalized(data.action) === "like" &&
    trimmed(data.actorUid) === workerUid &&
    trimmed(data.jobId) === jobId &&
    normalized(data.actorRole) === "worker" &&
    normalized(data.targetRole) === "employer";
}

function isEmployerWorkerJobLike(
  data: SwipeLikeAction,
  employerUid: string,
  workerUid: string,
  jobId: string,
): boolean {
  return normalized(data.action) === "like" &&
    trimmed(data.actorUid) === employerUid &&
    trimmed(data.targetUid) === workerUid &&
    trimmed(data.jobId) === jobId &&
    normalized(data.actorRole) === "employer" &&
    normalized(data.targetRole) === "worker";
}

async function workerLikedJob(
  db: Firestore,
  workerUid: string,
  jobId: string,
): Promise<boolean> {
  const workerSnap = await db.collection("worker_profiles").doc(workerUid).get();
  if (includesId(workerSnap.data()?.likedJobs, jobId)) {
    return true;
  }

  try {
    const swipeSnap = await db.collection("swipe_actions")
      .where("actorUid", "==", workerUid)
      .where("jobId", "==", jobId)
      .where("action", "==", "like")
      .limit(5)
      .get();
    return swipeSnap.docs.some((doc) =>
      isWorkerJobLike(doc.data() as SwipeLikeAction, workerUid, jobId),
    );
  } catch (err) {
    logger.warn("workerLikedJob indexed query failed; using fallback scan", {
      workerUid,
      jobId,
      err,
    });
    const swipeSnap = await db.collection("swipe_actions")
      .where("actorUid", "==", workerUid)
      .limit(40)
      .get();
    return swipeSnap.docs.some((doc) =>
      isWorkerJobLike(doc.data() as SwipeLikeAction, workerUid, jobId),
    );
  }
}

async function employerLikedWorkerForJob(
  db: Firestore,
  employerUid: string,
  workerUid: string,
  jobId: string,
): Promise<boolean> {
  try {
    // Field order matches firestore.indexes.json (actorUid, targetUid, action, jobId).
    const swipeSnap = await db.collection("swipe_actions")
      .where("actorUid", "==", employerUid)
      .where("targetUid", "==", workerUid)
      .where("action", "==", "like")
      .where("jobId", "==", jobId)
      .limit(5)
      .get();
    return swipeSnap.docs.some((doc) =>
      isEmployerWorkerJobLike(
        doc.data() as SwipeLikeAction,
        employerUid,
        workerUid,
        jobId,
      ),
    );
  } catch (err) {
    logger.warn("employerLikedWorkerForJob indexed query failed; using fallback scan", {
      employerUid,
      workerUid,
      jobId,
      err,
    });
    const swipeSnap = await db.collection("swipe_actions")
      .where("actorUid", "==", employerUid)
      .limit(40)
      .get();
    return swipeSnap.docs.some((doc) =>
      isEmployerWorkerJobLike(
        doc.data() as SwipeLikeAction,
        employerUid,
        workerUid,
        jobId,
      ),
    );
  }
}

export async function recordLikeSideEffects(
  db: Firestore,
  action: SwipeLikeAction,
  input: {workerUid: string; employerUid: string; jobId: string},
): Promise<void> {
  const {workerUid, employerUid, jobId} = input;
  const actorRole = normalized(action.actorRole);

  if (actorRole === "worker") {
    const workerRef = db.collection("worker_profiles").doc(workerUid);
    await workerRef.set(
      {
        likedJobs: FieldValue.arrayUnion(jobId),
        updatedAt: FieldValue.serverTimestamp(),
      },
      {merge: true},
    );
    return;
  }

  if (actorRole === "employer") {
    const employerRef = db.collection("employer_profiles").doc(employerUid);
    const jobRef = db.collection("job_postings").doc(jobId);
    await db.runTransaction(async (transaction) => {
      transaction.set(
        employerRef,
        {
          likedWorkers: FieldValue.arrayUnion(workerUid),
          updatedAt: FieldValue.serverTimestamp(),
        },
        {merge: true},
      );
      transaction.set(
        jobRef,
        {
          likedWorkers: FieldValue.arrayUnion(workerUid),
          updatedAt: FieldValue.serverTimestamp(),
        },
        {merge: true},
      );
    });
  }
}

async function ensureConversation(
  db: Firestore,
  matchId: string,
  workerUid: string,
  employerUid: string,
): Promise<void> {
  const conversationId = conversationDocumentIdFromMatchId(matchId);
  const conversationRef = db.collection("conversations").doc(conversationId);
  const convSnap = await conversationRef.get();

  const base: Record<string, unknown> = {
    id: conversationId,
    matchId,
    participantUids: [workerUid, employerUid],
    workerUid,
    employerUid,
    updatedAt: FieldValue.serverTimestamp(),
  };

  if (!convSnap.exists) {
    await conversationRef.set({
      ...base,
      readMarkers: {
        [workerUid]: null,
        [employerUid]: null,
      },
      createdAt: FieldValue.serverTimestamp(),
    });
    return;
  }

  // Repair legacy rows so both parties can list the thread.
  await conversationRef.set(base, {merge: true});
}

/**
 * Core rule: worker liked job AND employer liked worker AND job belongs to employer.
 */
export async function evaluateAndCreateMutualMatch(
  db: Firestore,
  input: MutualMatchEvaluatePayload & {
    workerUid: string;
    employerUid: string;
    jobId: string;
  },
): Promise<MutualMatchEvaluateResult> {
  const workerUid = trimmed(input.workerUid);
  const employerUid = trimmed(input.employerUid);
  const jobId = trimmed(input.jobId);

  if (!workerUid || !employerUid || !jobId) {
    return {outcome: "invalid_payload"};
  }

  const jobSnap = await db.collection("job_postings").doc(jobId).get();
  if (!jobSnap.exists) {
    return {outcome: "job_not_found"};
  }
  const jobEmployerUid = trimmed(jobSnap.data()?.employerUid as string | undefined);
  if (jobEmployerUid !== employerUid) {
    return {outcome: "job_employer_mismatch"};
  }

  const [workerLiked, employerLiked] = await Promise.all([
    workerLikedJob(db, workerUid, jobId),
    employerLikedWorkerForJob(db, employerUid, workerUid, jobId),
  ]);

  if (!workerLiked || !employerLiked) {
    return {outcome: "no_match_yet"};
  }

  const pairJobKey = computePairJobKey(workerUid, employerUid, jobId);
  const matchId = computeMatchId(pairJobKey);
  const matchRef = db.collection("matches").doc(matchId);
  const eventRef = db.collection("match_events").doc(`match_created__${matchId}`);
  const matchedByUid = await resolveMatchedByUid(db, input);

  let outcome: MutualMatchEvaluateResult["outcome"] = "created";

  await db.runTransaction(async (transaction) => {
    const existing = await transaction.get(matchRef);
    const existingEvent = await transaction.get(eventRef);

    if (!existing.exists) {
      transaction.set(matchRef, {
        workerUid,
        employerUid,
        jobId,
        participantPairKey: pairJobKey,
        participants: {
          workerUid,
          employerUid,
        },
        participantUids: [workerUid, employerUid],
        matchedByUid,
        status: "pending_chat_unlock",
        createdAt: FieldValue.serverTimestamp(),
        updatedAt: FieldValue.serverTimestamp(),
      });
      outcome = "created";
    } else {
      outcome = "already_exists";
    }

    if (!existingEvent.exists) {
      transaction.set(eventRef, {
        eventType: "match_created",
        matchId,
        pairJobKey,
        workerUid,
        employerUid,
        jobId,
        source: "mutual_match_evaluator",
        sourceActionIds: input.sourceSwipeActionId ?
          [input.sourceSwipeActionId] :
          [],
        downstream: {
          chatUnlock: {status: "pending"},
          notifications: {status: "pending"},
        },
        audit: {
          createdBy: "evaluateAndCreateMutualMatch",
          createdAt: FieldValue.serverTimestamp(),
        },
      });
    }
  });

  await ensureConversation(db, matchId, workerUid, employerUid);
  await db.collection("matches").doc(matchId).set(
    {
      status: "chat_unlocked",
      updatedAt: FieldValue.serverTimestamp(),
    },
    {merge: true},
  );

  if (input.sourceSwipeActionId) {
    const actionRef = db.collection("swipe_actions").doc(input.sourceSwipeActionId);
    await actionRef.set({
      matchEvaluation: {
        pairJobKey,
        matchId,
        outcome,
        processedAt: FieldValue.serverTimestamp(),
      },
    }, {merge: true});
  }

  logger.info("Mutual match evaluated", {
    outcome,
    matchId,
    pairJobKey,
    workerUid,
    employerUid,
    jobId,
  });

  return {outcome, matchId, pairJobKey};
}

export async function processSwipeLikeForMatch(
  db: Firestore,
  action: SwipeLikeAction,
  swipeActionId: string,
): Promise<MutualMatchEvaluateResult> {
  const participants = resolveParticipantsFromSwipe(action);
  if (!participants) {
    return {outcome: "invalid_payload"};
  }

  await recordLikeSideEffects(db, action, participants);

  return evaluateAndCreateMutualMatch(db, {
    ...participants,
    sourceSwipeActionId: swipeActionId,
    triggeredByUid: trimmed(action.actorUid),
  });
}

async function resolveMatchedByUid(
  db: Firestore,
  input: MutualMatchEvaluatePayload,
): Promise<string> {
  const swipeActionId = trimmed(input.sourceSwipeActionId);
  if (swipeActionId) {
    const snap = await db.collection("swipe_actions").doc(swipeActionId).get();
    const actorUid = trimmed(snap.data()?.actorUid as string | undefined);
    if (actorUid) return actorUid;
  }
  return trimmed(input.triggeredByUid);
}
