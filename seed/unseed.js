/* eslint-disable no-console */
/**
 * Remove WorkNow discover seed data from Firebase (Firestore, Auth, Storage).
 *
 *   npm run unseed:gcloud     — gcloud user login (recommended)
 *   npm run unseed            — service account / ADC
 *   npm run unseed:dry-run    — print what would be deleted
 *
 * From repo root.
 */

const fs = require('fs');
const path = require('path');
const { execSync } = require('child_process');
const admin = require('firebase-admin');
const { Firestore: GcloudFirestore } = require('@google-cloud/firestore');

const PROJECT_ID = 'worknow-3af75';
const STORAGE_BUCKET = 'worknow-3af75.firebasestorage.app';
const FIRESTORE_DATABASE_ID = 'default';
const SEED_DIR = __dirname;
const DATA_FILE = path.join(SEED_DIR, 'data.json');
const AUTH_USERS_FILE = path.join(SEED_DIR, 'auth-users.json');

const SEED_ID_PREFIX = 'seed_';

const useGcloudUser =
  process.argv.includes('--gcloud-user') ||
  process.argv.includes('--use-gcloud-token');
const dryRun = process.argv.includes('--dry-run');
const skipAuth = process.argv.includes('--skip-auth');
const skipStorage = process.argv.includes('--skip-storage');

const PRIMARY_COLLECTIONS = [
  { name: 'users', idField: 'uid' },
  { name: 'worker_profiles', idField: 'uid' },
  { name: 'worker_geo_points', idField: 'entityId' },
  { name: 'employer_profiles', idField: 'uid' },
  { name: 'job_postings', idField: 'id' },
  { name: 'job_geo_points', idField: 'entityId' },
];

const RELATED_COLLECTIONS = [
  'swipe_actions',
  'matches',
  'conversations',
  'match_events',
  'employer_worker_access',
  'schedule_proposals',
  'schedule_appointments',
  'ratings',
  'notification_events',
  'video_call_sessions',
];

function gcloudAccessToken() {
  try {
    const token = execSync('gcloud auth print-access-token', {
      encoding: 'utf8',
      stdio: ['ignore', 'pipe', 'pipe'],
    }).trim();
    if (!token) throw new Error('gcloud returned an empty access token.');
    return token;
  } catch (err) {
    const hint =
      'Run:\n' +
      '  gcloud auth login\n' +
      '  gcloud config set project worknow-3af75\n' +
      'Then: npm run unseed:gcloud';
    throw new Error(`${hint}\n\n(${err.message || err})`);
  }
}

function createGcloudAuthClient() {
  return {
    getProjectId: async () => PROJECT_ID,
    getAccessToken: async () => ({ token: gcloudAccessToken() }),
    getRequestHeaders: async () => ({
      Authorization: `Bearer ${gcloudAccessToken()}`,
    }),
  };
}

function createGcloudFirestore() {
  console.log('Using @google-cloud/firestore with gcloud user token.');
  return new GcloudFirestore({
    projectId: PROJECT_ID,
    databaseId: FIRESTORE_DATABASE_ID,
    authClient: createGcloudAuthClient(),
  });
}

function resolveCredential() {
  const candidates = [
    process.env.GOOGLE_APPLICATION_CREDENTIALS,
    process.env.FIREBASE_SERVICE_ACCOUNT,
    path.join(SEED_DIR, 'service-account.json'),
  ].filter(Boolean);

  for (const filePath of candidates) {
    const resolved = path.resolve(filePath);
    if (fs.existsSync(resolved)) {
      console.log(`Using service account key: ${resolved}`);
      // eslint-disable-next-line import/no-dynamic-require, global-require
      return admin.credential.cert(require(resolved));
    }
  }

  console.log('Using Application Default Credentials.\n');
  return admin.credential.applicationDefault();
}

function initAdmin() {
  if (admin.apps.length === 0) {
    admin.initializeApp({
      credential: resolveCredential(),
      projectId: PROJECT_ID,
      storageBucket: STORAGE_BUCKET,
    });
  }
}

function loadSeedCatalog() {
  if (!fs.existsSync(DATA_FILE)) {
    throw new Error(`Missing data file: ${DATA_FILE}`);
  }
  const seed = JSON.parse(fs.readFileSync(DATA_FILE, 'utf8'));

  const uids = new Set();
  const jobIds = new Set();

  for (const u of seed.users || []) {
    if (u.uid && u.uid.startsWith(SEED_ID_PREFIX)) uids.add(u.uid);
  }
  for (const wp of seed.worker_profiles || []) {
    if (wp.uid && wp.uid.startsWith(SEED_ID_PREFIX)) uids.add(wp.uid);
  }
  for (const ep of seed.employer_profiles || []) {
    if (ep.uid && ep.uid.startsWith(SEED_ID_PREFIX)) uids.add(ep.uid);
  }
  for (const j of seed.job_postings || []) {
    if (j.id && j.id.startsWith(SEED_ID_PREFIX)) jobIds.add(j.id);
    if (j.employerUid && j.employerUid.startsWith(SEED_ID_PREFIX)) {
      uids.add(j.employerUid);
    }
  }

  if (fs.existsSync(AUTH_USERS_FILE)) {
    const authExport = JSON.parse(fs.readFileSync(AUTH_USERS_FILE, 'utf8'));
    const users = authExport.users || [];
    for (const u of users) {
      if (u.localId && u.localId.startsWith(SEED_ID_PREFIX)) {
        uids.add(u.localId);
      }
    }
  }

  const docIdsByCollection = {};
  for (const { name, idField } of PRIMARY_COLLECTIONS) {
    const items = seed[collectionToSeedKey(name)] || [];
    docIdsByCollection[name] = items
      .map((item) => item[idField])
      .filter((id) => typeof id === 'string' && id.startsWith(SEED_ID_PREFIX));
  }

  return { uids: [...uids], jobIds: [...jobIds], docIdsByCollection };
}

function collectionToSeedKey(collectionName) {
  if (collectionName === 'users') return 'users';
  return collectionName;
}

function isSeedRelatedId(id) {
  return typeof id === 'string' && id.includes(SEED_ID_PREFIX);
}

function docTouchesSeed(data, seedUidSet, seedJobSet) {
  if (!data || typeof data !== 'object') return false;
  for (const value of Object.values(data)) {
    if (typeof value === 'string') {
      if (seedUidSet.has(value) || seedJobSet.has(value)) return true;
      if (value.includes(SEED_ID_PREFIX)) return true;
    } else if (Array.isArray(value)) {
      for (const item of value) {
        if (typeof item === 'string') {
          if (seedUidSet.has(item) || seedJobSet.has(item)) return true;
          if (item.includes(SEED_ID_PREFIX)) return true;
        }
      }
    } else if (value && typeof value === 'object') {
      if (docTouchesSeed(value, seedUidSet, seedJobSet)) return true;
    }
  }
  return false;
}

function chunk(items, size) {
  const out = [];
  for (let i = 0; i < items.length; i += size) {
    out.push(items.slice(i, i + size));
  }
  return out;
}

async function commitDeletes(db, refs, label) {
  if (refs.length === 0) return 0;
  const unique = [...new Map(refs.map((r) => [r.path, r])).values()];
  console.log(`\n${label}: ${unique.length} document(s)`);
  if (dryRun) {
    for (const ref of unique.slice(0, 30)) {
      console.log(`  [dry-run] delete ${ref.path}`);
    }
    if (unique.length > 30) {
      console.log(`  ... and ${unique.length - 30} more`);
    }
    return unique.length;
  }

  let deleted = 0;
  for (const group of chunk(unique, 400)) {
    const batch = db.batch();
    for (const ref of group) {
      batch.delete(ref);
      console.log(`  - delete ${ref.path}`);
    }
    await batch.commit();
    deleted += group.length;
  }
  return deleted;
}

async function deleteSubcollections(db, docRef) {
  const refs = [];
  const collections = await docRef.listCollections();
  for (const sub of collections) {
    const snap = await sub.get();
    for (const doc of snap.docs) {
      refs.push(...(await collectNestedDeletes(db, doc.ref)));
    }
  }
  return refs;
}

async function collectNestedDeletes(db, docRef) {
  const refs = await deleteSubcollections(db, docRef);
  refs.push(docRef);
  return refs;
}

async function deletePrimaryDocs(db, docIdsByCollection) {
  const refs = [];
  for (const [collectionName, ids] of Object.entries(docIdsByCollection)) {
    for (const id of ids) {
      refs.push(db.collection(collectionName).doc(id));
    }
  }
  return commitDeletes(db, refs, 'Primary seed documents');
}

async function deleteDocsWithSeedId(db, collectionName, seedUidSet, seedJobSet) {
  const snap = await db.collection(collectionName).get();
  const refs = [];
  for (const doc of snap.docs) {
    if (!isSeedRelatedId(doc.id) && !docTouchesSeed(doc.data(), seedUidSet, seedJobSet)) {
      continue;
    }
    refs.push(...(await collectNestedDeletes(db, doc.ref)));
  }
  return commitDeletes(db, refs, `Related "${collectionName}" documents`);
}

async function deleteSwipeActionsForSeed(db, seedUids, seedJobIds) {
  const refs = [];
  const seen = new Set();

  function addRef(ref) {
    if (!seen.has(ref.path)) {
      seen.add(ref.path);
      refs.push(ref);
    }
  }

  for (const uid of seedUids) {
    for (const field of ['actorUid', 'targetUid']) {
      const snap = await db
        .collection('swipe_actions')
        .where(field, '==', uid)
        .get();
      for (const doc of snap.docs) addRef(doc.ref);
    }
  }

  for (const jobId of seedJobIds) {
    const snap = await db
      .collection('swipe_actions')
      .where('jobId', '==', jobId)
      .get();
    for (const doc of snap.docs) addRef(doc.ref);
  }

  const allSnap = await db.collection('swipe_actions').get();
  for (const doc of allSnap.docs) {
    if (isSeedRelatedId(doc.id)) addRef(doc.ref);
  }

  return commitDeletes(db, refs, 'Swipe actions');
}

async function deleteStorageSeedObjects() {
  if (skipStorage || useGcloudUser) {
    console.log('\n--- Storage: skipped (use service account unseed for Storage) ---');
    return;
  }

  initAdmin();
  const bucket = admin.storage().bucket();
  const prefixes = [
    'worker_profiles/seed_',
    'employer_profiles/seed_',
  ];

  let total = 0;
  for (const prefix of prefixes) {
    const [files] = await bucket.getFiles({ prefix });
    if (files.length === 0) continue;
    console.log(`\nStorage prefix "${prefix}": ${files.length} file(s)`);
    for (const file of files) {
      if (dryRun) {
        console.log(`  [dry-run] delete gs://${STORAGE_BUCKET}/${file.name}`);
      } else {
        await file.delete();
        console.log(`  - delete gs://${STORAGE_BUCKET}/${file.name}`);
      }
      total += 1;
    }
  }
  if (total === 0) {
    console.log('\n--- Storage: no seed objects found ---');
  }
}

function gcloudAuthHeaders() {
  return {
    Authorization: `Bearer ${gcloudAccessToken()}`,
    'Content-Type': 'application/json',
    'X-Goog-User-Project': PROJECT_ID,
  };
}

async function deleteAuthUserGcloud(uid) {
  const url = `https://identitytoolkit.googleapis.com/v1/projects/${PROJECT_ID}/accounts:delete`;
  const res = await fetch(url, {
    method: 'POST',
    headers: gcloudAuthHeaders(),
    body: JSON.stringify({ localId: uid }),
  });
  if (res.ok) {
    console.log(`  - deleted auth/${uid}`);
    return;
  }
  const body = await res.json().catch(() => ({}));
  const msg = JSON.stringify(body);
  if (msg.includes('USER_NOT_FOUND') || msg.includes('NOT_FOUND')) {
    console.log(`  - skip auth/${uid} (not found)`);
    return;
  }
  throw new Error(`Auth delete ${uid} failed (${res.status}): ${msg}`);
}

async function listAllAuthUidsAdmin() {
  const auth = admin.auth();
  const uids = [];
  let pageToken;
  do {
    // eslint-disable-next-line no-await-in-loop
    const result = await auth.listUsers(1000, pageToken);
    for (const user of result.users) {
      if (user.uid.startsWith(SEED_ID_PREFIX)) uids.push(user.uid);
    }
    pageToken = result.pageToken;
  } while (pageToken);
  return uids;
}

async function deleteAuthUsers(seedUids) {
  if (skipAuth) {
    console.log('\n--- Auth: skipped (--skip-auth) ---');
    return;
  }

  const uidSet = new Set(seedUids);
  if (!useGcloudUser) {
    for (const uid of await listAllAuthUidsAdmin()) {
      uidSet.add(uid);
    }
  }

  const uids = [...uidSet].sort();
  console.log(`\n--- Auth: ${uids.length} seed user(s) ---`);
  if (uids.length === 0) return;

  for (const uid of uids) {
    if (dryRun) {
      console.log(`  [dry-run] delete auth/${uid}`);
      continue;
    }
    if (useGcloudUser) {
      // eslint-disable-next-line no-await-in-loop
      await deleteAuthUserGcloud(uid);
    } else {
      try {
        // eslint-disable-next-line no-await-in-loop
        await admin.auth().deleteUser(uid);
        console.log(`  - deleted auth/${uid}`);
      } catch (err) {
        if (err && err.code === 'auth/user-not-found') {
          console.log(`  - skip auth/${uid} (not found)`);
        } else {
          throw err;
        }
      }
    }
  }
}

async function main() {
  const catalog = loadSeedCatalog();
  const seedUidSet = new Set(catalog.uids);
  const seedJobSet = new Set(catalog.jobIds);

  console.log(`Project: ${PROJECT_ID}`);
  console.log(`Mode   : ${dryRun ? 'DRY RUN' : 'DELETE'}`);
  console.log(`Seed UIDs (${catalog.uids.length}): ${catalog.uids.join(', ')}`);
  console.log(`Seed jobs (${catalog.jobIds.length}): ${catalog.jobIds.join(', ')}`);

  let db;
  if (useGcloudUser) {
    db = createGcloudFirestore();
  } else {
    initAdmin();
    db = admin.firestore();
    if (typeof db.settings === 'function') {
      db.settings({ databaseId: FIRESTORE_DATABASE_ID });
    }
  }

  console.log('\n--- Step 1: Related Firestore (matches, swipes, chats, …) ---');
  await deleteSwipeActionsForSeed(db, catalog.uids, catalog.jobIds);
  for (const collectionName of RELATED_COLLECTIONS) {
    await deleteDocsWithSeedId(db, collectionName, seedUidSet, seedJobSet);
  }

  console.log('\n--- Step 2: Primary seed Firestore documents ---');
  await deletePrimaryDocs(db, catalog.docIdsByCollection);

  console.log('\n--- Step 3: Any remaining docs with seed_ ids ---');
  for (const { name } of PRIMARY_COLLECTIONS) {
    await deleteDocsWithSeedId(db, name, seedUidSet, seedJobSet);
  }

  await deleteStorageSeedObjects();
  await deleteAuthUsers(catalog.uids);

  console.log(
    dryRun
      ? '\nDry run complete. Re-run without --dry-run to delete.'
      : '\nUnseed complete. Create your own workers, employers, and jobs in the app.',
  );
}

main().catch((err) => {
  console.error('\nUnseed failed:', err);
  process.exit(1);
});
