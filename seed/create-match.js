/* eslint-disable no-console */
/**
 * Create a mutual match + empty conversation (shows "New Match!" / "Start chatting…").
 *
 *   npm run seed:match -- --gcloud-user
 *   npm run seed:match -- --worker "Freda Jay" --employer "Meridian"
 *   npm run seed:match -- --worker-uid ABC --employer-uid seed_employer_us_001 --job-id seed_job_us_001
 */
const path = require('path');
const admin = require('firebase-admin');

const PROJECT_ID = 'worknow-3af75';
const FIRESTORE_DATABASE_ID = 'default';
const DEFAULT_WORKER_NAME = 'Freda Jay';
const DEFAULT_EMPLOYER_HINT = 'Meridian';
const DEFAULT_EMPLOYER_UID = 'seed_employer_us_001';
const DEFAULT_JOB_ID = 'seed_job_us_001';

const useGcloudUser =
  process.argv.includes('--gcloud-user') || process.argv.includes('--use-gcloud-token');

function argValue(flag) {
  const i = process.argv.indexOf(flag);
  if (i === -1 || i + 1 >= process.argv.length) return undefined;
  return process.argv[i + 1].trim();
}

function trimmed(value) {
  return typeof value === 'string' ? value.trim() : '';
}

function normalized(value) {
  return trimmed(value).toLowerCase();
}

function stableKeyPart(value) {
  return normalized(value).replace(/[^a-z0-9]+/g, '_');
}

function computePairJobKey(uidA, uidB, jobId) {
  const ordered = [uidA, uidB].map((uid) => trimmed(uid)).sort((a, b) => a.localeCompare(b));
  return [...ordered, jobId].map((part) => stableKeyPart(part)).join('__');
}

function computeMatchId(pairJobKey) {
  return ['match', pairJobKey]
    .map((part) => normalized(part).replace(/[^a-z0-9]+/g, '_'))
    .join('__');
}

function conversationDocumentIdFromMatchId(matchId) {
  const key = normalized(matchId)
    .replace(/[^a-z0-9]+/g, '_')
    .replace(/_+/g, '_')
    .replace(/^_+|_+$/g, '');
  return `conversation_${key}`;
}

function resolveCredential() {
  const candidates = [
    process.env.GOOGLE_APPLICATION_CREDENTIALS,
    process.env.FIREBASE_SERVICE_ACCOUNT,
    path.join(__dirname, 'service-account.json'),
  ].filter(Boolean);

  for (const filePath of candidates) {
    const resolved = path.resolve(filePath);
    if (require('fs').existsSync(resolved)) {
      console.log(`Using service account: ${resolved}`);
      // eslint-disable-next-line import/no-dynamic-require, global-require
      return admin.credential.cert(require(resolved));
    }
  }
  return admin.credential.applicationDefault();
}

function workerDisplayName(data) {
  const first = trimmed(data.firstName);
  const last = trimmed(data.lastName);
  if (first || last) return [first, last].filter(Boolean).join(' ');
  return trimmed(data.name) || trimmed(data.displayName);
}

function nameMatches(haystack, query) {
  const h = normalized(haystack);
  const q = normalized(query);
  if (!h || !q) return false;
  if (h.includes(q)) return true;
  const parts = q.split(/\s+/).filter(Boolean);
  return parts.every((p) => h.includes(p));
}

async function findWorkerUid(db, { workerUid, workerName }) {
  if (workerUid) {
    const doc = await db.collection('worker_profiles').doc(workerUid).get();
    if (!doc.exists) throw new Error(`No worker_profiles/${workerUid}`);
    return { uid: workerUid, name: workerDisplayName(doc.data()) };
  }

  const snap = await db.collection('worker_profiles').limit(200).get();
  const matches = [];
  for (const doc of snap.docs) {
    const name = workerDisplayName(doc.data());
    if (nameMatches(name, workerName)) {
      matches.push({ uid: doc.id, name });
    }
  }
  if (matches.length === 1) return matches[0];
  if (matches.length > 1) {
    console.log('Multiple workers matched:');
    for (const m of matches) console.log(`  - ${m.name} (${m.uid})`);
    throw new Error('Pass --worker-uid to pick one.');
  }
  throw new Error(`No worker profile matching "${workerName}".`);
}

async function findEmployerUid(db, { employerUid, employerHint }) {
  if (employerUid) {
    const doc = await db.collection('employer_profiles').doc(employerUid).get();
    if (!doc.exists) throw new Error(`No employer_profiles/${employerUid}`);
    const company = trimmed(doc.data().companyName) || employerUid;
    return { uid: employerUid, company };
  }

  const snap = await db.collection('employer_profiles').limit(50).get();
  const matches = [];
  for (const doc of snap.docs) {
    const company = trimmed(doc.data().companyName);
    if (nameMatches(company, employerHint)) {
      matches.push({ uid: doc.id, company });
    }
  }
  if (matches.length >= 1) return matches[0];
  if (await db.collection('employer_profiles').doc(DEFAULT_EMPLOYER_UID).get().then((d) => d.exists)) {
    const d = await db.collection('employer_profiles').doc(DEFAULT_EMPLOYER_UID).get();
    return { uid: DEFAULT_EMPLOYER_UID, company: trimmed(d.data().companyName) };
  }
  throw new Error(`No employer matching "${employerHint}".`);
}

async function resolveJobId(db, employerUid, jobIdArg) {
  if (jobIdArg) {
    const doc = await db.collection('job_postings').doc(jobIdArg).get();
    if (!doc.exists) throw new Error(`No job_postings/${jobIdArg}`);
    const data = doc.data();
    if (trimmed(data.employerUid) !== employerUid) {
      throw new Error(`Job ${jobIdArg} belongs to another employer.`);
    }
    return { id: jobIdArg, title: trimmed(data.title) || jobIdArg };
  }

  const snap = await db
    .collection('job_postings')
    .where('employerUid', '==', employerUid)
    .where('status', '==', 'active')
    .limit(5)
    .get();

  if (!snap.empty) {
    const doc = snap.docs[0];
    return { id: doc.id, title: trimmed(doc.data().title) || doc.id };
  }

  const fallback = await db.collection('job_postings').doc(DEFAULT_JOB_ID).get();
  if (fallback.exists && trimmed(fallback.data().employerUid) === employerUid) {
    return { id: DEFAULT_JOB_ID, title: trimmed(fallback.data().title) || DEFAULT_JOB_ID };
  }

  throw new Error(`No active job for employer ${employerUid}. Pass --job-id.`);
}

function timestampNow(FieldValue, Timestamp) {
  if (Timestamp && typeof Timestamp.now === 'function') {
    return Timestamp.now();
  }
  return FieldValue.serverTimestamp();
}

function createGcloudFirestore() {
  const { execSync } = require('child_process');
  const { Firestore, FieldValue, Timestamp } = require('@google-cloud/firestore');
  const gcloudAccessToken = () =>
    execSync('gcloud auth print-access-token', { encoding: 'utf8' }).trim();
  const authClient = {
    getProjectId: async () => PROJECT_ID,
    getAccessToken: async () => ({ token: gcloudAccessToken() }),
    getRequestHeaders: async () => ({
      Authorization: `Bearer ${gcloudAccessToken()}`,
    }),
  };
  const db = new Firestore({
    projectId: PROJECT_ID,
    databaseId: FIRESTORE_DATABASE_ID,
    authClient,
  });
  return { db, FieldValue, Timestamp };
}

async function main() {
  const workerName = argValue('--worker') || DEFAULT_WORKER_NAME;
  const workerUid = argValue('--worker-uid');
  const employerHint = argValue('--employer') || DEFAULT_EMPLOYER_HINT;
  const employerUid = argValue('--employer-uid');
  const jobIdArg = argValue('--job-id');
  const welcomeText = argValue('--message');

  const opts = {
    workerName,
    workerUid,
    employerHint,
    employerUid,
    jobIdArg,
    welcomeText,
  };

  if (useGcloudUser) {
    const { db, FieldValue, Timestamp } = createGcloudFirestore();
    await run(db, FieldValue, Timestamp, opts);
    return;
  }

  if (admin.apps.length === 0) {
    admin.initializeApp({
      credential: resolveCredential(),
      projectId: PROJECT_ID,
    });
  }
  const db = admin.firestore();
  if (typeof db.settings === 'function') {
    db.settings({ databaseId: FIRESTORE_DATABASE_ID });
  }
  await run(db, admin.firestore.FieldValue, admin.firestore.Timestamp, opts);
}

async function run(db, FieldValue, Timestamp, opts) {
  const worker = await findWorkerUid(db, {
    workerUid: opts.workerUid,
    workerName: opts.workerName,
  });
  const employer = await findEmployerUid(db, {
    employerUid: opts.employerUid,
    employerHint: opts.employerHint,
  });
  const job = await resolveJobId(db, employer.uid, opts.jobIdArg);

  const workerUid = worker.uid;
  const employerUid = employer.uid;
  const jobId = job.id;
  const pairJobKey = computePairJobKey(workerUid, employerUid, jobId);
  const matchId = computeMatchId(pairJobKey);
  const conversationId = conversationDocumentIdFromMatchId(matchId);
  const now = timestampNow(FieldValue, Timestamp);

  const matchRef = db.collection('matches').doc(matchId);
  const convRef = db.collection('conversations').doc(conversationId);
  const eventRef = db.collection('match_events').doc(`match_created__${matchId}`);

  const existing = await matchRef.get();
  if (existing.exists) {
    console.log(`Match already exists: matches/${matchId}`);
  } else {
    await matchRef.set({
      workerUid,
      employerUid,
      participantPairKey: pairJobKey,
      participants: { workerUid, employerUid },
      participantUids: [workerUid, employerUid],
      jobId,
      status: 'pending_chat_unlock',
      createdAt: now,
      updatedAt: now,
    });
    console.log(`Created matches/${matchId}`);
  }

  const convSnap = await convRef.get();
  if (convSnap.exists) {
    console.log(`Conversation already exists: conversations/${conversationId}`);
  } else {
    const convPayload = {
      id: conversationId,
      matchId,
      participantUids: [workerUid, employerUid],
      workerUid,
      employerUid,
      readMarkers: { [workerUid]: null, [employerUid]: null },
      createdAt: now,
      updatedAt: now,
    };
    if (opts.welcomeText) {
      convPayload.lastMessageText = opts.welcomeText;
      convPayload.lastMessageType = 'text';
      convPayload.lastMessageAt = now;
    }
    await convRef.set(convPayload);
    console.log(`Created conversations/${conversationId}`);
  }

  if (opts.welcomeText) {
    const msgRef = convRef.collection('messages').doc();
    await msgRef.set({
      id: msgRef.id,
      conversationId,
      senderUid: employerUid,
      type: 'text',
      text: opts.welcomeText,
      createdAt: now,
    });
    console.log(`Added welcome message in conversations/${conversationId}/messages/${msgRef.id}`);
  }

  const eventSnap = await eventRef.get();
  if (!eventSnap.exists) {
    await eventRef.set({
      eventType: 'match_created',
      matchId,
      pairJobKey,
      workerUid,
      employerUid,
      jobId,
      source: 'seed/create-match.js',
      audit: { createdBy: 'create-match.js', createdAt: now },
    });
  }

  console.log('\n--- Match ready ---');
  console.log(`Worker:  ${worker.name} (${workerUid})`);
  console.log(`Employer: ${employer.company} (${employerUid})`);
  console.log(`Job:     ${job.title} (${jobId})`);
  console.log(`Match:   matches/${matchId}`);
  console.log(`Chat:    conversations/${conversationId}`);
  if (!opts.welcomeText) {
    console.log('(No messages — app shows "New Match!" and "Start chatting…")');
  }
  console.log('\n--- Who can see this in Chat? ---');
  console.log(`  Employer UID: ${employerUid}`);
  console.log(`    → sign in as Meridian seed: talent@meridiantechlabs.com / 12345678`);
  console.log(`  Worker UID:   ${workerUid}`);
  console.log(`    → sign in as Freda (same Firebase Auth account as this profile)`);
  console.log('\nOther accounts (e.g. Borough & Bean) will NOT see this chat.');
  console.log('Verify: npm run seed:verify-chat:gcloud -- --uid YOUR_AUTH_UID');
  console.log('\nHot restart the app after signing in as one of the UIDs above.');
}

main().catch((err) => {
  console.error(err.message || err);
  process.exit(1);
});
