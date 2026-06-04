/* eslint-disable no-console */
/**
 * Seed Firestore (+ optional Auth users) for WorkNow discover testing.
 *
 *   npm run seed:gcloud     — gcloud user login (no service-account JSON)
 *   npm run seed            — service account JSON or Application Default Credentials
 *
 * From repo root.
 */

const fs = require('fs');
const path = require('path');
const crypto = require('crypto');
const { execSync } = require('child_process');
const admin = require('firebase-admin');
const { Firestore: GcloudFirestore, Timestamp: GcloudTimestamp } = require('@google-cloud/firestore');

const PROJECT_ID = 'worknow-3af75';
const STORAGE_BUCKET = 'worknow-3af75.firebasestorage.app';
const FIRESTORE_DATABASE_ID = 'default';
const SEED_DIR = __dirname;
const IMAGES_DIR = path.join(SEED_DIR, 'images');
const DATA_FILE = path.join(SEED_DIR, 'data.json');

const SEED_PASSWORD = '12345678';

const useGcloudUser =
  process.argv.includes('--gcloud-user') ||
  process.argv.includes('--use-gcloud-token');

const skipAuth = process.argv.includes('--skip-auth');

/** @type {typeof admin.firestore.Timestamp} */
let TimestampImpl = admin.firestore.Timestamp;

const PHOTO_FILES = {
  __UPLOAD_PHOTO_worker_us__: {
    localFile: 'worker_us_alex.jpg',
    storagePath: 'worker_profiles/seed_worker_us_001/photos/seed_photo.jpg',
    contentType: 'image/jpeg',
  },
  __UPLOAD_PHOTO_worker_uk__: {
    localFile: 'worker_uk_priya.jpg',
    storagePath: 'worker_profiles/seed_worker_uk_001/photos/seed_photo.jpg',
    contentType: 'image/jpeg',
  },
  __UPLOAD_PHOTO_worker1__: {
    localFile: 'worker1_james_harrison.jpg',
    storagePath: 'worker_profiles/seed_worker_001/photos/seed_photo.jpg',
    contentType: 'image/jpeg',
  },
  __UPLOAD_PHOTO_worker2__: {
    localFile: 'worker2_olivia_bennett.jpg',
    storagePath: 'worker_profiles/seed_worker_002/photos/seed_photo.jpg',
    contentType: 'image/jpeg',
  },
};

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
      'Then: npm run seed:gcloud';
    throw new Error(`${hint}\n\n(${err.message || err})`);
  }
}

function createGcloudAuthClient() {
  return {
    getProjectId: async () => PROJECT_ID,
    getAccessToken: async () => ({
      token: gcloudAccessToken(),
    }),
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

function trimmed(value) {
  return typeof value === 'string' ? value.trim() : '';
}

function displayNameFor(user, seed) {
  if (user.role === 'worker') {
    const wp = (seed.worker_profiles || []).find((p) => p.uid === user.uid);
    if (wp) {
      const f = trimmed(wp.firstName);
      const m = trimmed(wp.middleName);
      const l = trimmed(wp.lastName);
      if (f && l) return [f, m, l].filter(Boolean).join(' ');
      if (trimmed(wp.name)) return trimmed(wp.name);
    }
  }
  if (user.role === 'employer') {
    const ep = (seed.employer_profiles || []).find((p) => p.uid === user.uid);
    if (ep && ep.contactName) return ep.contactName;
  }
  return undefined;
}

async function ensureAuthUserAdmin({ uid, email, password, displayName }) {
  const auth = admin.auth();
  try {
    await auth.updateUser(uid, {
      email,
      password,
      emailVerified: true,
      displayName,
      disabled: false,
    });
    console.log(`  - updated  auth/${uid}  (${email})`);
  } catch (err) {
    if (err && err.code === 'auth/user-not-found') {
      await auth.createUser({
        uid,
        email,
        password,
        emailVerified: true,
        displayName,
        disabled: false,
      });
      console.log(`  - created  auth/${uid}  (${email})`);
    } else {
      throw err;
    }
  }
}

function gcloudAuthHeaders() {
  const token = gcloudAccessToken();
  return {
    Authorization: `Bearer ${token}`,
    'Content-Type': 'application/json',
    // Required when using user OAuth tokens (not service accounts).
    'X-Goog-User-Project': PROJECT_ID,
  };
}

async function ensureAuthUserGcloud({ uid, email, password, displayName }) {
  const headers = gcloudAuthHeaders();
  const payload = {
    localId: uid,
    email,
    password,
    emailVerified: true,
    displayName,
    disabled: false,
  };

  const createUrl = `https://identitytoolkit.googleapis.com/v1/projects/${PROJECT_ID}/accounts`;
  let res = await fetch(createUrl, {
    method: 'POST',
    headers,
    body: JSON.stringify(payload),
  });

  if (res.ok) {
    console.log(`  - created  auth/${uid}  (${email})`);
    return;
  }

  const errBody = await res.json().catch(() => ({}));
  const errMsg = JSON.stringify(errBody);
  const exists =
    errMsg.includes('EMAIL_EXISTS') ||
    errMsg.includes('ALREADY_EXISTS') ||
    errMsg.includes('DUPLICATE');

  if (!exists) {
    throw new Error(`Auth create ${uid} failed (${res.status}): ${errMsg}`);
  }

  const updateUrl = `https://identitytoolkit.googleapis.com/v1/projects/${PROJECT_ID}/accounts:update`;
  res = await fetch(updateUrl, {
    method: 'POST',
    headers,
    body: JSON.stringify(payload),
  });

  if (res.ok) {
    console.log(`  - updated  auth/${uid}  (${email})`);
    return;
  }

  const updateErr = await res.json().catch(() => ({}));
  throw new Error(`Auth update ${uid} failed (${res.status}): ${JSON.stringify(updateErr)}`);
}

async function seedAuthUsers(seedData) {
  console.log(
    `\nCreating/updating ${seedData.users.length} Firebase Auth users (password: "${SEED_PASSWORD}")...`,
  );
  for (const u of seedData.users) {
    const args = {
      uid: u.uid,
      email: u.email,
      password: SEED_PASSWORD,
      displayName: displayNameFor(u, seedData),
    };
    if (useGcloudUser) {
      await ensureAuthUserGcloud(args);
    } else {
      await ensureAuthUserAdmin(args);
    }
  }
}

function toTimestamp(value) {
  if (value === null || value === undefined) return null;
  if (typeof value === 'string') {
    const d = new Date(value);
    if (Number.isNaN(d.getTime())) {
      throw new Error(`Bad ISO date: ${value}`);
    }
    return TimestampImpl.fromDate(d);
  }
  return value;
}

const TIMESTAMP_KEYS = new Set([
  'createdAt',
  'updatedAt',
  'activatedAt',
  'expiresAt',
]);

function convertTimestamps(obj) {
  const out = {};
  for (const [k, v] of Object.entries(obj)) {
    if (TIMESTAMP_KEYS.has(k)) {
      out[k] = toTimestamp(v);
    } else {
      out[k] = v;
    }
  }
  return out;
}

function resolvePhotoUrl(raw, urlMap) {
  if (typeof raw !== 'string') return raw;
  return urlMap[raw] ?? raw;
}

async function uploadPhotos(bucket) {
  const urlMap = {};
  for (const [placeholder, cfg] of Object.entries(PHOTO_FILES)) {
    const localPath = path.join(IMAGES_DIR, cfg.localFile);
    if (!fs.existsSync(localPath)) {
      console.log(`  - skip upload (no file): ${cfg.localFile}`);
      continue;
    }

    console.log(`Uploading ${cfg.localFile} -> gs://${STORAGE_BUCKET}/${cfg.storagePath}`);

    const downloadToken = crypto.randomUUID();

    await bucket.upload(localPath, {
      destination: cfg.storagePath,
      metadata: {
        contentType: cfg.contentType,
        cacheControl: 'public, max-age=86400',
        metadata: {
          firebaseStorageDownloadTokens: downloadToken,
        },
      },
      resumable: false,
    });

    const downloadUrl =
      `https://firebasestorage.googleapis.com/v0/b/${STORAGE_BUCKET}` +
      `/o/${encodeURIComponent(cfg.storagePath)}?alt=media&token=${downloadToken}`;
    urlMap[placeholder] = downloadUrl;
    console.log(`  -> ${downloadUrl}`);
  }
  return urlMap;
}

async function writeCollection(db, collectionName, items, idField, urlMap) {
  if (!items || items.length === 0) {
    console.log(`\nSkipping empty collection "${collectionName}".`);
    return;
  }
  console.log(`\nWriting ${items.length} docs to "${collectionName}"...`);
  const batch = db.batch();
  for (const raw of items) {
    const id = raw[idField];
    if (!id) {
      throw new Error(`Missing id field "${idField}" in ${collectionName}`);
    }
    const converted = convertTimestamps(raw);

    if (collectionName === 'worker_profiles' && converted.photoUrl) {
      converted.photoUrl = resolvePhotoUrl(converted.photoUrl, urlMap);
    }

    const ref = db.collection(collectionName).doc(id);
    batch.set(ref, converted, { merge: true });
    console.log(`  - ${collectionName}/${id}`);
  }
  await batch.commit();
}

async function main() {
  if (!fs.existsSync(DATA_FILE)) {
    throw new Error(`Missing data file: ${DATA_FILE}`);
  }
  const seed = JSON.parse(fs.readFileSync(DATA_FILE, 'utf8'));

  console.log(`Project: ${PROJECT_ID}`);
  console.log(`Bucket : ${STORAGE_BUCKET}`);

  let db;
  let urlMap = {};

  if (useGcloudUser) {
    TimestampImpl = GcloudTimestamp;
    db = createGcloudFirestore();
  } else {
    initAdmin();
    TimestampImpl = admin.firestore.Timestamp;
    db = admin.firestore();
    if (typeof db.settings === 'function') {
      db.settings({ databaseId: FIRESTORE_DATABASE_ID });
    }
  }

  if (skipAuth) {
    console.log('\n--- Step 1: skipped (--skip-auth) ---');
  } else {
    console.log('\n--- Step 1: Firebase Auth users ---');
    try {
      await seedAuthUsers(seed);
    } catch (authErr) {
      console.warn('\n⚠ Auth seeding failed — continuing with Firestore data.');
      console.warn(`  ${authErr.message}`);
      console.warn(
        '  Demo logins may not work. Firestore jobs will still appear in Discover.',
      );
      console.warn(
        '  Fix: gcloud auth application-default set-quota-project worknow-3af75',
      );
      console.warn('  Or run: npm run seed:firestore:gcloud\n');
    }
  }

  if (useGcloudUser) {
    console.log(
      '\n--- Step 2: skipped Storage uploads (--gcloud-user; job images use URLs in data.json) ---',
    );
  } else {
    console.log('\n--- Step 2: Worker photos (optional local files) ---');
    const bucket = admin.storage().bucket();
    urlMap = await uploadPhotos(bucket);
  }

  console.log('\n--- Step 3: Firestore collections ---');
  await writeCollection(db, 'users', seed.users, 'uid', urlMap);
  await writeCollection(db, 'worker_profiles', seed.worker_profiles, 'uid', urlMap);
  await writeCollection(db, 'worker_geo_points', seed.worker_geo_points, 'entityId', urlMap);
  await writeCollection(db, 'employer_profiles', seed.employer_profiles, 'uid', urlMap);
  await writeCollection(db, 'job_postings', seed.job_postings, 'id', urlMap);
  await writeCollection(db, 'job_geo_points', seed.job_geo_points, 'entityId', urlMap);

  console.log('\nSeeding complete.');
  if (!skipAuth) {
    console.log(`\nLogin credentials (password "${SEED_PASSWORD}" for all):`);
    for (const u of seed.users) {
      console.log(`  ${u.role.padEnd(8)}  ${u.email}`);
    }
  }
  console.log('\nDiscover tips:');
  console.log('  - Sign in as alex.morgan@example.com or priya.sharma@example.co.uk');
  console.log('  - Or widen Discover distance filter if using your own worker account.');
}

main().catch((err) => {
  console.error('\nSeeding failed:', err);
  process.exit(1);
});
