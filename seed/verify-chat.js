/* eslint-disable no-console */
/**
 * Check whether a Firebase Auth UID can see conversations (same query as the app).
 *
 *   npm run seed:verify-chat:gcloud -- --uid seed_employer_us_001
 *   npm run seed:verify-chat:gcloud -- --uid Ur4BFYLZycQrzDTjhPtfkDAgx543
 */
const path = require('path');
const admin = require('firebase-admin');

const PROJECT_ID = 'worknow-3af75';
const FIRESTORE_DATABASE_ID = 'default';

const useGcloudUser =
  process.argv.includes('--gcloud-user') || process.argv.includes('--use-gcloud-token');

function argValue(flag) {
  const i = process.argv.indexOf(flag);
  if (i === -1 || i + 1 >= process.argv.length) return undefined;
  return process.argv[i + 1].trim();
}

function createGcloudFirestore() {
  const { execSync } = require('child_process');
  const { Firestore } = require('@google-cloud/firestore');
  const gcloudAccessToken = () =>
    execSync('gcloud auth print-access-token', { encoding: 'utf8' }).trim();
  return new Firestore({
    projectId: PROJECT_ID,
    databaseId: FIRESTORE_DATABASE_ID,
    authClient: {
      getProjectId: async () => PROJECT_ID,
      getAccessToken: async () => ({ token: gcloudAccessToken() }),
      getRequestHeaders: async () => ({
        Authorization: `Bearer ${gcloudAccessToken()}`,
      }),
    },
  });
}

async function main() {
  const uid = argValue('--uid');
  if (!uid) {
    console.error('Pass --uid <firebase-auth-uid> (must match who you are signed in as in the app).');
    process.exit(1);
  }

  let db;
  if (useGcloudUser) {
    db = createGcloudFirestore();
  } else {
    const candidates = [
      process.env.GOOGLE_APPLICATION_CREDENTIALS,
      path.join(__dirname, 'service-account.json'),
    ].filter(Boolean);
    for (const filePath of candidates) {
      if (require('fs').existsSync(path.resolve(filePath))) {
        admin.initializeApp({
          // eslint-disable-next-line import/no-dynamic-require, global-require
          credential: admin.credential.cert(require(path.resolve(filePath))),
          projectId: PROJECT_ID,
        });
        break;
      }
    }
    if (!admin.apps.length) {
      admin.initializeApp({ credential: admin.credential.applicationDefault(), projectId: PROJECT_ID });
    }
    db = admin.firestore();
    if (typeof db.settings === 'function') {
      db.settings({ databaseId: FIRESTORE_DATABASE_ID });
    }
  }

  console.log(`Querying conversations for participant: ${uid}\n`);

  try {
    const snap = await db
      .collection('conversations')
      .where('participantUids', 'array-contains', uid)
      .orderBy('updatedAt', 'desc')
      .limit(10)
      .get();

    if (snap.empty) {
      console.log('No conversations returned (app would show "No matches yet").');
      console.log('Either this UID is not on any match, or updatedAt is missing on docs.');
    } else {
      console.log(`Found ${snap.size} conversation(s):`);
      for (const doc of snap.docs) {
        const d = doc.data();
        console.log(`  - ${doc.id}`);
        console.log(`      matchId: ${d.matchId}`);
        console.log(`      participants: ${JSON.stringify(d.participantUids)}`);
        console.log(`      updatedAt: ${d.updatedAt?.toDate?.() ?? d.updatedAt}`);
      }
    }
  } catch (err) {
    console.error('Query failed:', err.message || err);
    if (String(err.message).includes('index')) {
      console.error('\nDeploy indexes: firebase deploy --only firestore:indexes');
    }
  }

  const fredaMatch = 'conversation_match_seed_employer_us_001_ur4bfylzycqrzdtjhptfkdagx543_seed_job_us_003';
  const direct = await db.collection('conversations').doc(fredaMatch).get();
  if (direct.exists) {
    const d = direct.data();
    const onMatch = (d.participantUids || []).includes(uid);
    console.log(`\nDirect read ${fredaMatch}: exists, you are participant: ${onMatch}`);
    if (!onMatch) {
      console.log(`  Doc has: ${JSON.stringify(d.participantUids)}`);
      console.log('  → Sign in with one of those UIDs, not your current account.');
    }
  }
}

main().catch((e) => {
  console.error(e);
  process.exit(1);
});
