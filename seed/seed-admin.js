/* eslint-disable no-console */
/**
 * Create / update WorkNow admin Firebase Auth users + Firestore role.
 *
 *   npm run seed:admin:gcloud
 *   npm run seed:admin
 */

const fs = require('fs');
const path = require('path');
const { execSync } = require('child_process');
const admin = require('firebase-admin');
const { Firestore: GcloudFirestore, Timestamp: GcloudTimestamp } = require('@google-cloud/firestore');

const PROJECT_ID = 'worknow-3af75';
const FIRESTORE_DATABASE_ID = 'default';
const SEED_DIR = __dirname;

function resolveAdminPassword() {
  const password = process.env.WORKNOW_ADMIN_PASSWORD?.trim();
  if (!password) {
    throw new Error(
      'Set WORKNOW_ADMIN_PASSWORD before running seed:admin (never commit this value).',
    );
  }
  return password;
}

const ADMIN_USERS = [
  {
    uid: 'admin_main_worknow',
    email: 'main@worknow.com',
    displayName: 'WorkNow Admin',
  },
  {
    uid: 'admin_support_worknow',
    email: 'support@worknow.com',
    displayName: 'WorkNow Support',
  },
];

const useGcloudUser =
  process.argv.includes('--gcloud-user') ||
  process.argv.includes('--use-gcloud-token');

let TimestampImpl = admin.firestore.Timestamp;

function gcloudAccessToken() {
  try {
    const token = execSync('gcloud auth print-access-token', {
      encoding: 'utf8',
      stdio: ['ignore', 'pipe', 'pipe'],
    }).trim();
    if (!token) throw new Error('gcloud returned an empty access token.');
    return token;
  } catch (err) {
    throw new Error(
      `Run gcloud auth login && gcloud config set project ${PROJECT_ID}\n(${err.message || err})`,
    );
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
    });
  }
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

async function upsertAdminUserDoc(db, user) {
  const now = TimestampImpl.now();
  await db.collection('users').doc(user.uid).set(
    {
      uid: user.uid,
      email: user.email,
      role: 'admin',
      accountStatus: 'active',
      verified: true,
      displayName: user.displayName,
      updatedAt: now,
      createdAt: now,
    },
    { merge: true },
  );
  console.log(`  - users/${user.uid} role=admin`);
}

async function main() {
  let db;
  if (useGcloudUser) {
    console.log('Using gcloud user credentials.');
    TimestampImpl = GcloudTimestamp;
    db = createGcloudFirestore();
  } else {
    initAdmin();
    db = admin.firestore();
  }

  const adminPassword = resolveAdminPassword();

  console.log(`\nSeeding ${ADMIN_USERS.length} admin accounts...`);
  for (const user of ADMIN_USERS) {
    const args = {
      uid: user.uid,
      email: user.email,
      password: adminPassword,
      displayName: user.displayName,
    };
    if (useGcloudUser) {
      await ensureAuthUserGcloud(args);
    } else {
      await ensureAuthUserAdmin(args);
    }
    await upsertAdminUserDoc(db, user);
  }

  console.log('\nAdmin seed complete.');
  console.log('Sign in at /admin with:');
  for (const user of ADMIN_USERS) {
    console.log(`  - ${user.email}`);
  }
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
