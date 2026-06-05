import {FieldValue, Timestamp, type DocumentReference, type Firestore} from "firebase-admin/firestore";

const TWO_WEEKS_MS = 14 * 24 * 60 * 60 * 1000;

export type ShiftRatingReminderShift = {
  shiftId: string;
  matchId?: string;
  jobId?: string;
  conversationId?: string;
  employerUid: string;
  workerUid: string;
  shiftStartAt?: unknown;
  shiftEndAt?: unknown;
  startedAt?: unknown;
};

type ShiftRatingReminderDoc = {
  shiftId: string;
  raterUid: string;
  rateeUid: string;
  matchId?: string | null;
  conversationId?: string | null;
  shiftEndAt?: Timestamp | null;
  status: "active" | "completed" | "skipped";
  nextReminderAt: Timestamp;
  lastReminderAt?: Timestamp | null;
  reminderCount?: number;
  createdAt?: Timestamp;
  updatedAt?: Timestamp;
};

function trimmed(value: string | undefined | null): string {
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

function resolveShiftEndAt(shift: ShiftRatingReminderShift): Date {
  const endAt = toDateOrNull(shift.shiftEndAt);
  if (endAt) return endAt;
  const startAt = toDateOrNull(shift.shiftStartAt) ?? toDateOrNull(shift.startedAt);
  if (startAt) return startAt;
  return new Date();
}

function workerWorkRoute(): string {
  return "/worker/home?tab=work";
}

function employerShiftsRoute(): string {
  return "/employer/home?tab=shifts";
}

function chatRoutePath(conversationId: string): string {
  return `/chat/${trimmed(conversationId)}`;
}

async function writeNotificationEvent(
  db: Firestore,
  input: {
    eventType: string;
    actorUid: string;
    targetUid: string;
    matchId?: string;
    conversationId?: string;
    idempotencyKey: string;
    entity: Record<string, unknown>;
    payload: Record<string, unknown>;
    deepLinkRoutePath: string;
  },
): Promise<void> {
  const docId = buildNotificationEventId(input.idempotencyKey, input.targetUid);
  await db.collection("notification_events").doc(docId).set({
    eventType: input.eventType,
    source: "shift_ratings",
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
    },
    payload: input.payload,
    createdAt: FieldValue.serverTimestamp(),
    occurredAt: FieldValue.serverTimestamp(),
  }, {merge: true});
}

export async function hasSubmittedShiftRating(
  db: Firestore,
  shiftId: string,
  raterUid: string,
): Promise<boolean> {
  const normalizedShiftId = trimmed(shiftId);
  const normalizedRaterUid = trimmed(raterUid);
  if (!normalizedShiftId || !normalizedRaterUid) return false;

  const direct = await db.collection("ratings")
    .doc(`${normalizedShiftId}_${normalizedRaterUid}`)
    .get();
  if (direct.exists) return true;

  const byShiftId = await db.collection("ratings")
    .where("shiftId", "==", normalizedShiftId)
    .where("raterUid", "==", normalizedRaterUid)
    .limit(1)
    .get();
  return !byShiftId.empty;
}

async function maybeAutoCompleteShift(
  db: Firestore,
  shiftId: string,
  shiftEndAt: Date,
): Promise<void> {
  if (shiftEndAt.getTime() > Date.now()) return;
  const shiftRef = db.collection("shift_logs").doc(shiftId);
  const snap = await shiftRef.get();
  if (!snap.exists) return;
  const status = normalized(snap.data()?.shiftStatus as string | undefined);
  if (status === "completed") return;
  await shiftRef.set({
    shiftStatus: "completed",
    completedAt: FieldValue.serverTimestamp(),
    updatedAt: FieldValue.serverTimestamp(),
  }, {merge: true});
}

function reminderDocId(shiftId: string, raterUid: string): string {
  return `${sanitizeKeyPart(shiftId)}__${sanitizeKeyPart(raterUid)}`;
}

async function upsertReminderQueueEntry(
  db: Firestore,
  input: {
    shiftId: string;
    raterUid: string;
    rateeUid: string;
    matchId?: string;
    conversationId?: string;
    shiftEndAt: Date;
  },
): Promise<void> {
  const nextReminderAt = new Date(input.shiftEndAt.getTime() + TWO_WEEKS_MS);
  const docRef = db.collection("shift_rating_reminders")
    .doc(reminderDocId(input.shiftId, input.raterUid));
  await docRef.set({
    shiftId: trimmed(input.shiftId),
    raterUid: trimmed(input.raterUid),
    rateeUid: trimmed(input.rateeUid),
    matchId: trimmed(input.matchId ?? "") || null,
    conversationId: trimmed(input.conversationId ?? "") || null,
    shiftEndAt: Timestamp.fromDate(input.shiftEndAt),
    status: "active",
    nextReminderAt: Timestamp.fromDate(nextReminderAt),
    lastReminderAt: null,
    reminderCount: 0,
    updatedAt: FieldValue.serverTimestamp(),
    createdAt: FieldValue.serverTimestamp(),
  }, {merge: true});
}

async function sendUpcomingRatingReminder(
  db: Firestore,
  input: {
    shiftId: string;
    targetUid: string;
    rateeUid: string;
    matchId?: string;
    conversationId?: string;
    deepLinkRoutePath: string;
  },
): Promise<void> {
  await writeNotificationEvent(db, {
    eventType: "rating_upcoming_reminder",
    actorUid: "system",
    targetUid: input.targetUid,
    matchId: input.matchId,
    conversationId: input.conversationId,
    idempotencyKey: `rating_upcoming_reminder__${input.shiftId}__${input.targetUid}`,
    entity: {type: "shift_log", shiftId: input.shiftId},
    payload: {
      shiftId: input.shiftId,
      matchId: input.matchId ?? null,
      conversationId: input.conversationId ?? null,
      raterUid: input.targetUid,
      rateeUid: input.rateeUid,
    },
    deepLinkRoutePath: input.deepLinkRoutePath,
  });
}

/** Called when a shift is first sent — preview + queue post-end reminders. */
export async function initializeShiftRatingReminders(
  db: Firestore,
  shift: ShiftRatingReminderShift,
): Promise<void> {
  const shiftId = trimmed(shift.shiftId);
  const employerUid = trimmed(shift.employerUid);
  const workerUid = trimmed(shift.workerUid);
  if (!shiftId || !employerUid || !workerUid) return;

  const conversationId = trimmed(shift.conversationId);
  const matchId = trimmed(shift.matchId);
  const shiftEndAt = resolveShiftEndAt(shift);

  const workerDeepLink = conversationId ?
    chatRoutePath(conversationId) :
    workerWorkRoute();
  const employerDeepLink = conversationId ?
    chatRoutePath(conversationId) :
    employerShiftsRoute();

  await Promise.all([
    sendUpcomingRatingReminder(db, {
      shiftId,
      targetUid: workerUid,
      rateeUid: employerUid,
      matchId,
      conversationId,
      deepLinkRoutePath: workerDeepLink,
    }),
    sendUpcomingRatingReminder(db, {
      shiftId,
      targetUid: employerUid,
      rateeUid: workerUid,
      matchId,
      conversationId,
      deepLinkRoutePath: employerDeepLink,
    }),
    upsertReminderQueueEntry(db, {
      shiftId,
      raterUid: workerUid,
      rateeUid: employerUid,
      matchId,
      conversationId,
      shiftEndAt,
    }),
    upsertReminderQueueEntry(db, {
      shiftId,
      raterUid: employerUid,
      rateeUid: workerUid,
      matchId,
      conversationId,
      shiftEndAt,
    }),
  ]);
}

async function sendDueRatingReminder(
  db: Firestore,
  reminder: ShiftRatingReminderDoc,
  reminderDocRef: DocumentReference,
): Promise<void> {
  const shiftId = trimmed(reminder.shiftId);
  const raterUid = trimmed(reminder.raterUid);
  const rateeUid = trimmed(reminder.rateeUid);
  if (!shiftId || !raterUid || !rateeUid) {
    await reminderDocRef.set({
      status: "skipped",
      updatedAt: FieldValue.serverTimestamp(),
    }, {merge: true});
    return;
  }

  if (await hasSubmittedShiftRating(db, shiftId, raterUid)) {
    await reminderDocRef.set({
      status: "completed",
      updatedAt: FieldValue.serverTimestamp(),
    }, {merge: true});
    return;
  }

  const conversationId = trimmed(reminder.conversationId ?? undefined);
  const matchId = trimmed(reminder.matchId ?? undefined);
  const reminderCount = (reminder.reminderCount ?? 0) + 1;
  const deepLinkRoutePath = conversationId ?
    chatRoutePath(conversationId) :
    await resolveRatingDeepLink(db, shiftId, raterUid);

  await writeNotificationEvent(db, {
    eventType: "rating_review_reminder",
    actorUid: rateeUid,
    targetUid: raterUid,
    matchId,
    conversationId,
    idempotencyKey:
      `rating_review_reminder__${shiftId}__${raterUid}__${reminderCount}`,
    entity: {type: "shift_log", shiftId},
    payload: {
      shiftId,
      matchId: matchId || null,
      conversationId: conversationId || null,
      raterUid,
      rateeUid,
      reminderCount,
    },
    deepLinkRoutePath,
  });

  const shiftEndAt = toDateOrNull(reminder.shiftEndAt) ?? new Date();
  await maybeAutoCompleteShift(db, shiftId, shiftEndAt);

  const nextReminderAt = new Date(Date.now() + TWO_WEEKS_MS);
  await reminderDocRef.set({
    status: "active",
    lastReminderAt: FieldValue.serverTimestamp(),
    nextReminderAt: Timestamp.fromDate(nextReminderAt),
    reminderCount,
    updatedAt: FieldValue.serverTimestamp(),
  }, {merge: true});
}

async function resolveRatingDeepLink(
  db: Firestore,
  shiftId: string,
  raterUid: string,
): Promise<string> {
  const shiftSnap = await db.collection("shift_logs").doc(shiftId).get();
  const data = shiftSnap.data() ?? {};
  if (trimmed(data.workerUid as string | undefined) === raterUid) {
    return workerWorkRoute();
  }
  return employerShiftsRoute();
}

/** Daily job: send rating prompts 2 weeks after shift end, then every 2 weeks. */
export async function processDueShiftRatingReminders(db: Firestore): Promise<void> {
  const due = await db.collection("shift_rating_reminders")
    .where("status", "==", "active")
    .where("nextReminderAt", "<=", new Date())
    .limit(120)
    .get();
  if (due.empty) return;

  await Promise.all(due.docs.map(async (doc) => {
    const reminder = doc.data() as ShiftRatingReminderDoc;
    await sendDueRatingReminder(db, reminder, doc.ref);
  }));
}
