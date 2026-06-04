import {
  collection,
  doc,
  documentId,
  getDoc,
  getDocs,
  limit,
  orderBy,
  query,
  where,
  type DocumentData,
} from 'firebase/firestore';
import { isMockDataMode } from '../config/dataMode';
import type { DiscoverCandidate, JobPosting } from '../domain/types';
import { distanceKm, formatDistanceKm } from '../geo/geoMath';
import { fallbackPointFromText } from '../geo/geoPointParser';
import type { AppGeoPoint } from '../geo/types';
import { db } from '../firebase/config';
import { mapJobPosting, toDate } from './firestoreUtils';
import { mockJobs, mockWorkers, mockWorkerProfile } from './mock/fixtures';
import {
  defaultSwipeFilters,
  hasActiveEmployerDiscoveryFilters,
  hasActiveWorkerDistanceFilter,
  type SwipeDiscoveryFilters,
} from './swipeDiscoveryFilters';
import { buildWorkerJobSwipeHistory } from './workerJobSwipeVisibility';

const MAX_FEED = 50;
const MAX_WORKERS = 120;
const MIN_WORKER_JOBS_EXPAND = 6;
const MIN_EMPLOYER_WORKERS_EXPAND = 3;
const MAX_AUTO_EXPAND_KM = 500;

export type WorkerJobFeedItem = JobPosting & {
  distanceKm: number;
  distanceLabel: string;
  companyName?: string | null;
};

export type TalentFeedItem = DiscoverCandidate & {
  distanceKm: number;
  subjectUid: string;
  isReadyNow?: boolean;
  ratingLabel?: string | null;
  ratingCount?: number;
};

function mapGeoPoint(data: DocumentData): AppGeoPoint {
  return {
    latitude: Number(data.lat ?? 0),
    longitude: Number(data.lng ?? 0),
  };
}

async function fetchGeoMap(
  collectionName: 'job_geo_points' | 'worker_geo_points',
  ids: string[],
): Promise<Map<string, AppGeoPoint>> {
  const out = new Map<string, AppGeoPoint>();
  if (ids.length === 0) return out;
  const chunkSize = 30;
  for (let i = 0; i < ids.length; i += chunkSize) {
    const chunk = ids.slice(i, i + chunkSize);
    try {
      const snap = await getDocs(
        query(collection(db, collectionName), where(documentId(), 'in', chunk)),
      );
      for (const d of snap.docs) {
        out.set(d.id, mapGeoPoint(d.data()));
      }
    } catch {
      // permission or index — skip
    }
  }
  return out;
}

function parsePayNumber(pay: string): number {
  const m = pay.match(/(\d+(?:\.\d+)?)/);
  return m ? Number(m[1]) : 0;
}

function isRemoteLocation(location: string): boolean {
  const n = location.trim().toLowerCase();
  return n.includes('remote') || n.includes('work from home');
}

function workerDisplayName(data: DocumentData): string {
  const first = String(data.firstName ?? '').trim();
  const middle = String(data.middleName ?? '').trim();
  const last = String(data.lastName ?? '').trim();
  const parts = [first, middle, last].filter(Boolean);
  if (parts.length) return parts.join(' ');
  return String(data.name ?? '').trim();
}

function applyWorkerDistanceFilter<T extends { distanceKm: number; isRemote?: boolean; id: string }>(
  candidates: T[],
  filters: SwipeDiscoveryFilters,
  getId: (c: T) => string,
): T[] {
  if (!candidates.length) return candidates;
  const pick = (maxKm: number) => {
    const seen = new Set<string>();
    const picked: T[] = [];
    for (const c of candidates) {
      const id = getId(c);
      if (seen.has(id)) continue;
      if (c.isRemote || c.distanceKm <= maxKm) {
        seen.add(id);
        picked.push(c);
      }
    }
    return picked;
  };
  let maxKm = filters.maxDistanceKm;
  let filtered = pick(maxKm);
  while (filtered.length < MIN_WORKER_JOBS_EXPAND && maxKm < MAX_AUTO_EXPAND_KM) {
    let nextKm = maxKm * 2;
    if (nextKm < maxKm + 25) nextKm = maxKm + 25;
    if (nextKm > MAX_AUTO_EXPAND_KM) nextKm = MAX_AUTO_EXPAND_KM;
    if (nextKm <= maxKm) break;
    maxKm = nextKm;
    filtered = pick(maxKm);
  }
  if (!filtered.length) {
    return [...candidates].sort((a, b) => a.distanceKm - b.distanceKm);
  }
  return filtered;
}

function applyEmployerDistanceFilter<T extends { distanceKm: number; subjectUid: string }>(
  candidates: T[],
  filters: SwipeDiscoveryFilters,
): T[] {
  if (!candidates.length) return candidates;
  const pick = (maxKm: number) => candidates.filter((c) => c.distanceKm <= maxKm);
  let maxKm = filters.maxDistanceKm;
  let filtered = pick(maxKm);
  while (filtered.length < MIN_EMPLOYER_WORKERS_EXPAND && maxKm < MAX_AUTO_EXPAND_KM) {
    let nextKm = maxKm * 2;
    if (nextKm < maxKm + 25) nextKm = maxKm + 25;
    if (nextKm > MAX_AUTO_EXPAND_KM) nextKm = MAX_AUTO_EXPAND_KM;
    if (nextKm <= maxKm) break;
    maxKm = nextKm;
    filtered = pick(maxKm);
  }
  if (!filtered.length) {
    return [...candidates].sort((a, b) => a.distanceKm - b.distanceKm);
  }
  return filtered;
}

export async function fetchWorkerJobFeed(
  requesterUid: string,
  filters: SwipeDiscoveryFilters = defaultSwipeFilters(),
): Promise<WorkerJobFeedItem[]> {
  if (isMockDataMode()) {
    const center = fallbackPointFromText(mockWorkerProfile.location);
    return mockJobs
      .filter((j) => j.status === 'active')
      .map((job) => {
        const point = fallbackPointFromText(job.location, center);
        const km = distanceKm(center, point);
        return {
          ...job,
          distanceKm: km,
          distanceLabel: `${formatDistanceKm(km)} away`,
          companyName: 'Blue Bottle Coffee',
        };
      })
      .sort((a, b) => a.distanceKm - b.distanceKm);
  }

  const needsDistance = hasActiveWorkerDistanceFilter(filters);
  let workerGeo: AppGeoPoint | null = null;
  let workerData: DocumentData = {};

  if (needsDistance) {
    const [geoSnap, profileSnap] = await Promise.all([
      getDoc(doc(db, 'worker_geo_points', requesterUid)).catch(() => null),
      getDoc(doc(db, 'worker_profiles', requesterUid)),
    ]);
    workerData = profileSnap.data() ?? {};
    if (geoSnap?.exists()) {
      workerGeo = mapGeoPoint(geoSnap.data()!);
    } else {
      const loc = String(workerData.location ?? '').trim();
      if (loc) workerGeo = fallbackPointFromText(loc);
    }
  }

  const jobSnap = await getDocs(
    query(
      collection(db, 'job_postings'),
      where('status', '==', 'active'),
      orderBy('updatedAt', 'desc'),
      limit(MAX_FEED),
    ),
  ).catch(async () =>
    getDocs(query(collection(db, 'job_postings'), where('status', '==', 'active'), limit(MAX_FEED))),
  );

  const swipeSnap = await getDocs(
    query(collection(db, 'swipe_actions'), where('actorUid', '==', requesterUid)),
  ).catch(() => ({ docs: [] as { data: () => DocumentData }[] }));

  const swipeHistory = buildWorkerJobSwipeHistory(swipeSnap.docs.map((d) => d.data()));
  const now = new Date();
  const rawJobs = jobSnap.docs;
  if (!rawJobs.length) return [];

  const jobIds = rawJobs.map((d) => d.id);
  const employerUids = new Set(
    rawJobs.map((d) => String(d.data().employerUid ?? '').trim()).filter(Boolean),
  );

  const jobGeoMap = needsDistance ? await fetchGeoMap('job_geo_points', jobIds) : new Map();
  const employerMedia = await fetchEmployerMedia(employerUids);

  if (!needsDistance) {
    const profileSnap = await getDoc(doc(db, 'worker_profiles', requesterUid));
    workerData = profileSnap.data() ?? {};
    const loc = String(workerData.location ?? '').trim();
    if (loc) workerGeo = fallbackPointFromText(loc);
  }

  const preferredRoles = new Set(
    (workerData.roleInterests as string[] | undefined)?.map((r) => r.trim().toLowerCase()).filter(Boolean) ??
      [],
  );

  type Scored = WorkerJobFeedItem & {
    rolePreferenceMatch: boolean;
    skillMatchCount: number;
    payValue: number;
    readyPriority: boolean;
    isRemote: boolean;
  };

  const scored: Scored[] = [];

  for (const docSnap of rawJobs) {
    if (swipeHistory.shouldHideJob(docSnap.id, now)) continue;
    const data = docSnap.data();
    const role = String(data.role ?? '').trim();
    const pay = String(data.pay ?? '').trim();
    const schedule = String(data.schedule ?? '').trim();
    const location = String(data.location ?? '').trim();
    const employerUid = String(data.employerUid ?? '').trim();
    const normalizedRole = role.toLowerCase();

    if (filters.roleCategory?.trim() && normalizedRole !== filters.roleCategory.trim().toLowerCase()) {
      continue;
    }
    if (filters.sectorCategory?.trim()) {
      const sector = String(data.sector ?? '').trim().toLowerCase();
      if (sector !== filters.sectorCategory.trim().toLowerCase()) continue;
    }

    const point =
      jobGeoMap.get(docSnap.id) ??
      fallbackPointFromText(location, workerGeo ?? undefined);
    const km = workerGeo ? distanceKm(workerGeo, point) : 0;
    const media = employerMedia.get(employerUid);
    const imageUrl =
      String(data.imageUrl ?? '').trim() ||
      String(data.coverImageUrl ?? '').trim() ||
      media?.imageUrl ||
      null;

    scored.push({
      ...mapJobPosting(docSnap.id, data),
      imageUrl,
      distanceKm: km,
      distanceLabel: workerGeo
        ? `${formatDistanceKm(km)} away`
        : location || 'Location available',
      companyName: media?.companyName ?? null,
      rolePreferenceMatch: preferredRoles.has(normalizedRole),
      skillMatchCount: 0,
      payValue: parsePayNumber(pay),
      readyPriority: data.readyToHire === true || String(data.status ?? '').toLowerCase() === 'active',
      isRemote: isRemoteLocation(location),
    });
  }

  scored.sort((a, b) => {
    const d = a.distanceKm - b.distanceKm;
    if (d !== 0) return d;
    if (b.rolePreferenceMatch !== a.rolePreferenceMatch) {
      return (b.rolePreferenceMatch ? 1 : 0) - (a.rolePreferenceMatch ? 1 : 0);
    }
    return b.payValue - a.payValue;
  });

  const base = scored.map(({ rolePreferenceMatch: _r, skillMatchCount: _s, payValue: _p, readyPriority: _rd, isRemote, ...item }) => ({
    ...item,
    isRemote,
  }));

  if (needsDistance) {
    return applyWorkerDistanceFilter(
      base as (WorkerJobFeedItem & { isRemote?: boolean })[],
      filters,
      (c) => c.id,
    );
  }
  return base;
}

async function fetchEmployerMedia(
  uids: Set<string>,
): Promise<Map<string, { imageUrl?: string; companyName?: string }>> {
  const out = new Map<string, { imageUrl?: string; companyName?: string }>();
  if (!uids.size || isMockDataMode()) return out;
  const list = [...uids];
  for (let i = 0; i < list.length; i += 10) {
    const chunk = list.slice(i, i + 10);
    try {
      const snap = await getDocs(
        query(collection(db, 'employer_profiles'), where(documentId(), 'in', chunk)),
      );
      for (const d of snap.docs) {
        const data = d.data();
        const companyName = String(data.companyName ?? '').trim();
        const logo = String(data.logoUrl ?? '').trim();
        out.set(d.id, {
          companyName: companyName || undefined,
          imageUrl: logo || undefined,
        });
      }
    } catch {
      // skip
    }
  }
  return out;
}

export async function fetchEmployerTalentFeed(
  requesterUid: string,
  filters: SwipeDiscoveryFilters = defaultSwipeFilters(),
): Promise<TalentFeedItem[]> {
  if (isMockDataMode()) {
    const center = fallbackPointFromText('SOMA, San Francisco');
    return mockWorkers.map((w) => {
      const km = 2.1;
      return {
        ...w,
        distanceKm: km,
        location: `${formatDistanceKm(km)} away`,
        subjectUid: w.uid,
        ratingLabel: w.ratingLabel ?? null,
        ratingCount: w.ratingCount ?? 0,
      };
    });
  }

  const center = await resolveEmployerCenter(requesterUid);
  const hardFilters = hasActiveEmployerDiscoveryFilters(filters);

  let workerDocs = await getDocs(
    query(collection(db, 'worker_profiles'), orderBy('updatedAt', 'desc'), limit(MAX_WORKERS)),
  ).catch(() => getDocs(query(collection(db, 'worker_profiles'), limit(MAX_WORKERS))));

  const swipeSnap = await getDocs(
    query(collection(db, 'swipe_actions'), where('actorUid', '==', requesterUid)),
  ).catch(() => ({ docs: [] as { data: () => DocumentData }[] }));

  const swipedTargets = new Set<string>();
  for (const d of swipeSnap.docs) {
    const tid = String(d.data().targetUid ?? '').trim();
    if (tid) swipedTargets.add(tid);
  }

  const workerUids = workerDocs.docs.map((d) => d.id);
  const workerGeoMap = await fetchGeoMap('worker_geo_points', workerUids);

  const items: (TalentFeedItem & { skillMatchCount: number; availabilityMatch: boolean; ratingScore: number; readyPriority: boolean })[] =
    [];

  for (const docSnap of workerDocs.docs) {
    if (docSnap.id === requesterUid) continue;
    // Always hide workers this employer already swiped on (likes and passes).
    if (swipedTargets.has(docSnap.id)) continue;

    const data = docSnap.data();
    const name = workerDisplayName(data);
    const photoUrl = String(data.photoUrl ?? '').trim();
    const showcasePhotoUrls = Array.isArray(data.showcasePhotoUrls)
      ? (data.showcasePhotoUrls as string[]).map(String).filter((u) => u.trim())
      : [];
    const location = String(data.location ?? '').trim();
    const availability = String(data.availability ?? '').trim();
    const isReadyNow = Boolean(data.isReadyNow);
    const roleInterests = ((data.roleInterests as string[]) ?? []).filter(Boolean);
    const skills = ((data.skills as string[]) ?? []).filter(Boolean);
    const primaryRole = roleInterests[0] ?? 'Worker';

    if (hardFilters && filters.roleCategory?.trim()) {
      const rf = filters.roleCategory.trim().toLowerCase();
      if (!roleInterests.map((r) => r.toLowerCase()).includes(rf)) continue;
    }

    const point =
      workerGeoMap.get(docSnap.id) ?? fallbackPointFromText(location, center ?? undefined);
    const km = center ? distanceKm(center, point) : 0;

    items.push({
      uid: docSnap.id,
      subjectUid: docSnap.id,
      displayName: name || 'Worker profile',
      subtitle: `${primaryRole}${skills.length ? ` • ${skills.slice(0, 2).join(', ')}` : ''}`,
      location: `${formatDistanceKm(km)} away`,
      pay: 'Pay negotiable',
      tags: skills.length ? skills.slice(0, 4) : ['Skills not listed'],
      imageUri: photoUrl || undefined,
      galleryUris: [photoUrl, ...showcasePhotoUrls].filter((u) => u.trim()),
      distanceKm: km,
      isReadyNow,
      skillMatchCount: skills.length,
      availabilityMatch: true,
      ratingScore: 0,
      readyPriority: isReadyNow,
    });
  }

  items.sort((a, b) => {
    const sk = b.skillMatchCount - a.skillMatchCount;
    if (sk !== 0) return sk;
    return a.distanceKm - b.distanceKm;
  });

  const mapped = items.map(
    ({ skillMatchCount: _s, availabilityMatch: _a, ratingScore: _r, readyPriority: _p, ...rest }) => rest,
  );

  if (hardFilters) {
    return applyEmployerDistanceFilter(mapped, filters);
  }
  return mapped;
}

async function resolveEmployerCenter(employerUid: string): Promise<AppGeoPoint | null> {
  try {
    const jobPoints = await getDocs(
      query(
        collection(db, 'job_geo_points'),
        where('ownerUid', '==', employerUid),
        orderBy('updatedAt', 'desc'),
        limit(1),
      ),
    );
    if (jobPoints.docs[0]) {
      return mapGeoPoint(jobPoints.docs[0].data());
    }
  } catch {
    // fallback
  }

  const employerDoc = await getDoc(doc(db, 'employer_profiles', employerUid));
  const loc = String(employerDoc.data()?.location ?? '').trim();
  if (loc) return fallbackPointFromText(loc);

  const jobs = await getDocs(
    query(
      collection(db, 'job_postings'),
      where('employerUid', '==', employerUid),
      where('status', '==', 'active'),
      limit(1),
    ),
  );
  const jobLoc = String(jobs.docs[0]?.data()?.location ?? '').trim();
  if (jobLoc) return fallbackPointFromText(jobLoc);
  return null;
}
