/* eslint-disable no-console */
/**
 * Fix manual matches when seed UIDs ≠ real Firebase Auth UIDs (chat list stays empty).
 *
 *   npm run seed:sync-match:gcloud
 *   npm run seed:sync-match:gcloud -- --conversation-id conversation_match_...
 */
const path = require('path');
const admin = require('firebase-admin');

const PROJECT_ID = 'worknow-3af75';
const FIRESTORE_DATABASE_ID = 'default';

const DEFAULT_CONVERSATION_ID =
  'conversation_match_seed_employer_us_001_ur4bfylzycqrzdtjhptfkdagx543_seed_job_us_003';

const EMPLOYER_EMAILS = [
  'talent@meridiantechlabs.com',
  'jordan.ellis@meridiantechlabs.com',
];

function argValue(flag) {
  const i = process.argv.indexOf(flag);
  if (i === -1 || i + 1 >= process.argv.length) return undefined;
  return process.argv[i + 1].trim();
}

function initAdmin() {
  if (admin.apps.length > 0) return;
  const candidates = [
    process.env.GOOGLE_APPLICATION_CREDENTIALS,
    path.join(__dirname, 'service-account.json'),
  ].filter(Boolean);
  for (const filePath of candidates) {
    const resolved = path.resolve(filePath);
    if (require('fs').existsSync(resolved)) {
      admin.initializeApp({
        // eslint-disable-next-line import/no-dynamic-require, global-require
        credential: admin.credential.cert(require(resolved)),
        projectId: PROJECT_ID,
      });
      return;
    }
  }
  admin.initializeApp({ credential: admin.credential.applicationDefault(), projectId: PROJECT_ID });
}

async function authUidForEmail(email) {
  try {
    const user = await admin.auth().getUserByEmail(email.trim().toLowerCase());
    return user.uid;
  } catch (e) {
    if (e.code === 'auth/user-not-found') return null;
    throw e;
  }
}

async function resolveEmployerAuthUid() {
  for (const email of EMPLOYER_EMAILS) {
    const uid = await authUidForEmail(email);
    if (uid) {
      console.log(`Employer auth: ${email} → ${uid}`);
      return uid;
    }
  }
  throw new Error(
    `No Firebase Auth user for ${EMPLOYER_EMAILS.join(' or ')}. Run npm run seed:gcloud first.`,
  );
}

async function resolveWorkerAuthUid(db, profileUid) {
  const profile = await db.collection('worker_profiles').doc(profileUid).get();
  if (!profile.exists) {
    throw new Error(`No worker_profiles/${profileUid}`);
  }
  const usersDoc = await db.collection('users').doc(profileUid).get();
  if (usersDoc.exists) {
    const email = (usersDoc.data().email || '').trim().toLowerCase();
    if (email) {
      const uid = await authUidForEmail(email);
      if (uid) {
        console.log(`Worker auth: ${email} → ${uid}`);
        return uid;
      }
    }
  }
  console.log(`Worker: using profile uid as auth uid → ${profileUid}`);
  return profileUid;
}

async function main() {
  initAdmin();

  const db = admin.firestore();
  if (typeof db.settings === 'function') {
    db.settings({ databaseId: FIRESTORE_DATABASE_ID });
  }

  const conversationId = argValue('--conversation-id') || DEFAULT_CONVERSATION_ID;
  const convRef = db.collection('conversations').doc(conversationId);
  const convSnap = await convRef.get();
  if (!convSnap.exists) {
    throw new Error(`Missing conversations/${conversationId}`);
  }

  const conv = convSnap.data();
  const oldParticipants = conv.participantUids || [];
  const profileWorkerUid =
    oldParticipants.find((u) => u !== 'seed_employer_us_001') || 'Ur4BFYLZycQrzDTjhPtfkDAgx543';

  const employerAuthUid = argValue('--employer-uid') || (await resolveEmployerAuthUid());
  const workerAuthUid = argValue('--worker-uid') || (await resolveWorkerAuthUid(db, profileWorkerUid));

  const participantUids = [workerAuthUid, employerAuthUid];
  const ts = admin.firestore.Timestamp.now();

  await convRef.set(
    {
      participantUids,
      readMarkers: {
        [workerAuthUid]: null,
        [employerAuthUid]: null,
      },
      updatedAt: ts,
      createdAt: conv.createdAt || ts,
    },
    { merge: true },
  );

  const matchId = conv.matchId;
  if (matchId) {
    await db.collection('matches').doc(matchId).set(
      {
        workerUid: workerAuthUid,
        employerUid: employerAuthUid,
        participantUids,
        participants: { workerUid: workerAuthUid, employerUid: employerAuthUid },
        updatedAt: ts,
      },
      { merge: true },
    );
  }

  console.log('\n--- Patched participants ---');
  console.log(`  Was: ${JSON.stringify(oldParticipants)}`);
  console.log(`  Now: ${JSON.stringify(participantUids)}`);
  console.log(`\nSign in as talent@meridiantechlabs.com (uid ${employerAuthUid})`);
  console.log(`or Freda's account (uid ${workerAuthUid}), hot restart, open Chat.`);
}

main().catch((err) => {
  console.error(err.message || err);
  process.exit(1);
});
