import {FieldValue, Firestore} from "firebase-admin/firestore";
import * as logger from "firebase-functions/logger";

const REMOVED_EMPLOYER_STATUSES = new Set([
  "removed_fake",
  "removed",
  "deleted",
  "suspended",
]);

function trimmed(value: string | undefined | null): string {
  return (value ?? "").trim();
}

function normalized(value: string | undefined): string {
  return trimmed(value).toLowerCase();
}

export function isRemovedEmployerAccountStatus(status: string | undefined): boolean {
  return REMOVED_EMPLOYER_STATUSES.has(normalized(status));
}

export async function cleanupEmployerArtifacts(
  db: Firestore,
  employerUid: string,
): Promise<void> {
  const uid = trimmed(employerUid);
  if (!uid) return;

  const jobsSnap = await db.collection("job_postings")
    .where("employerUid", "==", uid)
    .limit(200)
    .get();
  await Promise.all(jobsSnap.docs.map(async (doc) => {
    await doc.ref.set({
      status: "archived",
      moderationStatus: "employer_removed",
      updatedAt: FieldValue.serverTimestamp(),
    }, {merge: true});
  }));

  const matchesSnap = await db.collection("matches")
    .where("employerUid", "==", uid)
    .limit(200)
    .get();
  await Promise.all(matchesSnap.docs.map(async (doc) => {
    await doc.ref.set({
      employerRemoved: true,
      isArchived: true,
      updatedAt: FieldValue.serverTimestamp(),
    }, {merge: true});
  }));

  const conversationsSnap = await db.collection("conversations")
    .where("employerUid", "==", uid)
    .limit(200)
    .get();
  await Promise.all(conversationsSnap.docs.map(async (doc) => {
    await doc.ref.set({
      isLocked: true,
      employerRemoved: true,
      updatedAt: FieldValue.serverTimestamp(),
    }, {merge: true});
  }));

  const shiftsSnap = await db.collection("shift_logs")
    .where("employerUid", "==", uid)
    .limit(200)
    .get();
  await Promise.all(shiftsSnap.docs.map(async (doc) => {
    await doc.ref.set({
      employerRemoved: true,
      updatedAt: FieldValue.serverTimestamp(),
    }, {merge: true});
  }));

  logger.info("Employer artifacts archived", {
    employerUid: uid,
    jobs: jobsSnap.size,
    matches: matchesSnap.size,
    conversations: conversationsSnap.size,
    shifts: shiftsSnap.size,
  });
}

export async function maybeCleanupRemovedEmployer(
  db: Firestore,
  before: Record<string, unknown> | undefined,
  after: Record<string, unknown> | undefined,
  userUid: string,
): Promise<void> {
  const role = normalized(after?.role as string | undefined);
  if (role !== "employer") return;

  const prevStatus = normalized(before?.accountStatus as string | undefined);
  const nextStatus = normalized(after?.accountStatus as string | undefined);
  if (prevStatus === nextStatus) return;
  if (!isRemovedEmployerAccountStatus(nextStatus)) return;

  await cleanupEmployerArtifacts(db, userUid);
}
