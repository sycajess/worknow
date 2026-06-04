# WorkNow Firebase seed (Discover demo)

Seeds **2 employers**, **6 active jobs** (with photos + geo), and **2 demo workers** for worker **Discover** testing.

## Employers & jobs

| Employer | Region | Jobs |
|----------|--------|------|
| **Meridian Tech Labs** | US (Austin, NYC, remote) | Software Developer, DevOps Engineer, Product Designer |
| **Borough & Bean Collective** | UK (London) | Head Barista, Sous Chef, Weekend Retail |

Job cards use **Unsplash** URLs in `imageUrl`. Geo pins are in `job_geo_points`.

## Prerequisites

```powershell
npm install
```

Install [Google Cloud SDK](https://cloud.google.com/sdk/docs/install) (`gcloud` in PATH).

---

## If service account keys are blocked (org policy)

Many orgs show: *"Key creation is not allowed on this service account."*

**Use your Google user account via gcloud instead** (no JSON key file):

```powershell
gcloud auth login
gcloud config set project worknow-3af75
gcloud auth application-default set-quota-project worknow-3af75
npm run seed:gcloud
```

If Auth user creation fails with **quota project** / **identitytoolkit** errors, Firestore seeding still runs. Use demo emails only after Auth succeeds, or run `npm run seed:firestore:gcloud` and sign in with your own account.

You need **Owner**, **Editor**, or **Firebase Admin** on the project (ask your admin if permission denied).

Firestore only (skip demo Auth users):

```powershell
npm run seed:firestore:gcloud
```

---

## Alternative: Google Cloud Shell

If local `gcloud` still fails, use [Cloud Shell](https://console.cloud.google.com/?cloudshell=true) (browser):

```bash
git clone <your-repo-url> worknow && cd worknow
npm install
npm run seed:gcloud
```

Cloud Shell uses your Google identity in GCP’s environment and often avoids `invalid_rapt`.

---

## Remove all seed data

When you want to test with **your own** workers, employers, and jobs (no demo accounts):

```powershell
gcloud auth login
gcloud config set project worknow-3af75
gcloud auth application-default set-quota-project worknow-3af75
npm run unseed:gcloud
```

Preview first:

```powershell
npm run unseed:dry-run
```

This deletes Firestore seed docs (`seed_*` users, profiles, jobs, geo), related swipes/matches/chats, Firebase Auth users whose UID starts with `seed_`, and Storage files under `worker_profiles/seed_*` (service-account `npm run unseed` only).

---

## Other credential options

| Command | When to use |
|---------|-------------|
| `npm run seed:gcloud` | **Default when SA keys blocked** |
| `npm run seed` | You have `seed/service-account.json` |
| `npm run seed:firestore:gcloud` | Firestore data only, no Auth users |

Service account file path (if your org allows keys):

- Save JSON as `seed/service-account.json`, or
- `$env:GOOGLE_APPLICATION_CREDENTIALS="C:\path\to\key.json"`

---

## Test logins (password: `12345678`)

Only created when full seed succeeds (`npm run seed:gcloud`):

| Role | Email |
|------|--------|
| Worker (US) | `alex.morgan@example.com` |
| Worker (UK) | `priya.sharma@example.co.uk` |
| Employer (US) | `talent@meridiantechlabs.com` |
| Employer (UK) | `people@boroughandbean.co.uk` |

**Discover:** sign in as a seed worker, or set your profile location and widen the distance filter.

## Data file

[`data.json`](./data.json) — re-running overwrites the same document IDs.
