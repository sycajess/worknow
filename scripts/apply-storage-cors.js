/* eslint-disable no-console */
/**
 * Apply CORS on the default Firebase Storage bucket (needed for Image.network on web).
 *
 *   npm run storage:apply-cors
 *   npm run storage:apply-cors:gcloud
 */
const fs = require('fs');
const path = require('path');
const { execSync } = require('child_process');
const admin = require('firebase-admin');

const PROJECT_ID = 'worknow-3af75';
const STORAGE_BUCKET = 'worknow-3af75.firebasestorage.app';
const CORS_FILE = path.join(__dirname, '..', 'storage.cors.json');

const useGcloudUser =
  process.argv.includes('--gcloud-user') || process.argv.includes('--use-gcloud-token');

function gcloudAccessToken() {
  return execSync('gcloud auth print-access-token', { encoding: 'utf8' }).trim();
}

function resolveCredential() {
  const candidates = [
    process.env.GOOGLE_APPLICATION_CREDENTIALS,
    process.env.FIREBASE_SERVICE_ACCOUNT,
    path.join(__dirname, '..', 'seed', 'service-account.json'),
  ].filter(Boolean);

  for (const filePath of candidates) {
    const resolved = path.resolve(filePath);
    if (fs.existsSync(resolved)) {
      console.log(`Using service account: ${resolved}`);
      // eslint-disable-next-line import/no-dynamic-require, global-require
      return admin.credential.cert(require(resolved));
    }
  }
  return admin.credential.applicationDefault();
}

async function main() {
  const cors = JSON.parse(fs.readFileSync(CORS_FILE, 'utf8'));
  console.log(`Setting CORS on gs://${STORAGE_BUCKET} from ${CORS_FILE}`);

  if (useGcloudUser) {
    try {
      execSync(`gsutil cors set "${CORS_FILE}" gs://${STORAGE_BUCKET}`, {
        stdio: 'inherit',
      });
      console.log('CORS applied via gsutil. Hard-refresh the Flutter web app (Ctrl+Shift+R).');
      return;
    } catch (err) {
      console.warn('gsutil failed, trying REST with gcloud token...', err.message || err);
    }
    const token = gcloudAccessToken();
    const res = await fetch(
      `https://storage.googleapis.com/storage/v1/b/${STORAGE_BUCKET}?fields=cors`,
      {
        method: 'PATCH',
        headers: {
          Authorization: `Bearer ${token}`,
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({ cors }),
      },
    );
    if (!res.ok) {
      const body = await res.text();
      throw new Error(`Storage API ${res.status}: ${body}`);
    }
  } else {
    if (admin.apps.length === 0) {
      admin.initializeApp({
        credential: resolveCredential(),
        storageBucket: STORAGE_BUCKET,
      });
    }
    await admin.storage().bucket().setMetadata({ cors });
  }

  console.log('CORS applied. Hard-refresh the Flutter web app (Ctrl+Shift+R).');
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
