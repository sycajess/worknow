import * as logger from "firebase-functions/logger";
import {FieldValue, Firestore, Timestamp, getFirestore} from "firebase-admin/firestore";

export const FIRESTORE_DATABASE_ID = "default";
export const MAX_FEED_ITEMS = 80;
const MAX_JOBS = 50;
const MAX_WORKERS = 120;
const WORKER_CONTEXT_KEY = "worker_discovery_v1";
const EMPLOYER_CONTEXT_KEY = "employer_discovery_v1";

export type DiscoveryMode = "workerJobs" | "employerWorkers";

export type SwipeDiscoveryFilters = {
  maxDistanceKm: number;
  minPay: number;
  maxPay: number;
  roleCategory: string | null;
  skills: Set<string>;
  availabilityWindows: Set<string>;
  visaStatus: string | null;
  sectorCategory: string | null;
};

type RankedFeedItem = {
  cardId: string;
  payload: Record<string, unknown>;
  precomputedScore: number;
};

type EmployerCandidate = {
  cardId: string;
  distanceKm: number;
  skillMatchCount: number;
  availabilityMatch: boolean;
  ratingScore: number;
  readyPriority: boolean;
  payload: Record<string, unknown>;
};

type WorkerJobCandidate = {
  cardId: string;
  distanceKm: number;
  isRemote: boolean;
  rolePreferenceMatch: boolean;
  skillMatchCount: number;
  payValue: number;
  availabilityMatch: boolean;
  readyPriority: boolean;
  behaviorRoleBoost: number;
  payload: Record<string, unknown>;
};

type GeoPoint = {lat: number; lng: number};

function db(): Firestore {
  return getFirestore(FIRESTORE_DATABASE_ID);
}

function trimmed(value: unknown): string {
  return (typeof value === "string" ? value : "").trim();
}

function normalized(value: unknown): string {
  return trimmed(value).toLowerCase();
}

function timestampMillis(value: unknown): number | null {
  if (value instanceof Timestamp) return value.toMillis();
  if (value && typeof value === "object" && "toMillis" in value) {
    return (value as Timestamp).toMillis();
  }
  return null;
}

export function syncRequestedAtChanged(
  before: Record<string, unknown> | undefined,
  after: Record<string, unknown> | undefined,
): boolean {
  const beforeMs = timestampMillis(before?.syncRequestedAt);
  const afterMs = timestampMillis(after?.syncRequestedAt);
  return afterMs != null && afterMs !== beforeMs;
}

export function needsScheduledRebuild(data: Record<string, unknown>): boolean {
  const requestedMs = timestampMillis(data.syncRequestedAt);
  const builtMs = timestampMillis(data.feedBuiltAt);
  if (requestedMs == null) return false;
  if (builtMs == null) return true;
  return requestedMs > builtMs;
}

function defaultFilters(): SwipeDiscoveryFilters {
  return {
    maxDistanceKm: 50,
    minPay: 0,
    maxPay: 300,
    roleCategory: null,
    skills: new Set(),
    availabilityWindows: new Set(),
    visaStatus: null,
    sectorCategory: null,
  };
}

function filtersFromMap(map: Record<string, unknown> | undefined): SwipeDiscoveryFilters {
  if (!map) return defaultFilters();
  const skills = ((map.skills as unknown[] | undefined) ?? [])
    .filter((v): v is string => typeof v === "string")
    .map((v) => v.trim().toLowerCase())
    .filter((v) => v.length > 0);
  const windows = ((map.availabilityWindows as unknown[] | undefined) ?? [])
    .filter((v): v is string => typeof v === "string")
    .map((v) => v.trim().toLowerCase())
    .filter((v) => v.length > 0);
  return {
    maxDistanceKm: typeof map.maxDistanceKm === "number" ? map.maxDistanceKm : 50,
    minPay: typeof map.minPay === "number" ? map.minPay : 0,
    maxPay: typeof map.maxPay === "number" ? map.maxPay : 300,
    roleCategory: trimmed(map.roleCategory) || null,
    skills: new Set(skills),
    availabilityWindows: new Set(windows),
    visaStatus: trimmed(map.visaStatus) || null,
    sectorCategory: trimmed(map.sectorCategory) || null,
  };
}

function hasActiveEmployerDiscoveryFilters(filters: SwipeDiscoveryFilters): boolean {
  const defaults = defaultFilters();
  return filters.maxDistanceKm !== defaults.maxDistanceKm ||
    (filters.roleCategory?.length ?? 0) > 0 ||
    filters.skills.size > 0 ||
    filters.availabilityWindows.size > 0 ||
    (filters.visaStatus?.length ?? 0) > 0 ||
    (filters.sectorCategory?.length ?? 0) > 0;
}

function hasActiveWorkerDistanceFilter(filters: SwipeDiscoveryFilters): boolean {
  return filters.maxDistanceKm < defaultFilters().maxDistanceKm;
}

function haversineKm(a: GeoPoint, b: GeoPoint): number {
  const toRad = (deg: number) => (deg * Math.PI) / 180;
  const dLat = toRad(b.lat - a.lat);
  const dLng = toRad(b.lng - a.lng);
  const lat1 = toRad(a.lat);
  const lat2 = toRad(b.lat);
  const h =
    Math.sin(dLat / 2) ** 2 +
    Math.cos(lat1) * Math.cos(lat2) * Math.sin(dLng / 2) ** 2;
  return 6371 * 2 * Math.asin(Math.min(1, Math.sqrt(h)));
}

function distanceLabelKm(distanceKm: number): string {
  if (distanceKm < 1) return "< 1 km away";
  return `${distanceKm.toFixed(1)} km away`;
}

function paySortValue(pay: string): number {
  const match = pay.replace(/,/g, "").match(/(\d+(\.\d+)?)/);
  return match ? Number.parseFloat(match[1]) : 0;
}

function passesPayFilter(pay: string, filters: SwipeDiscoveryFilters): boolean {
  const value = paySortValue(pay);
  return value >= filters.minPay && value <= filters.maxPay;
}

function splitSkillsLabel(label: string): Set<string> {
  return new Set(
    label.split(/[,·•]/).map((s) => s.trim().toLowerCase()).filter((s) => s.length > 0),
  );
}

function isRemoteLocation(location: string): boolean {
  return normalized(location).includes("remote");
}

async function loadUserRole(userId: string): Promise<string | null> {
  const snap = await db().collection("users").doc(userId).get();
  return trimmed(snap.data()?.role) || null;
}

async function loadFilters(userId: string, contextKey: string): Promise<SwipeDiscoveryFilters> {
  const snap = await db().collection("users").doc(userId).get();
  const prefs = snap.data()?.discoveryFilters as Record<string, unknown> | undefined;
  const contextMap = prefs?.[contextKey] as Record<string, unknown> | undefined;
  return filtersFromMap(contextMap);
}

async function fetchSwipeHistory(actorUid: string): Promise<{
  jobIds: Set<string>;
  targetIds: Set<string>;
  hiddenJobIds: Set<string>;
}> {
  const jobIds = new Set<string>();
  const targetIds = new Set<string>();
  const hiddenJobIds = new Set<string>();
  const likedJobs = new Set<string>();
  const passedJobs = new Set<string>();

  try {
    const snapshot = await db().collection("swipe_actions")
      .where("actorUid", "==", actorUid)
      .get();
    for (const doc of snapshot.docs) {
      const data = doc.data();
      const jobId = trimmed(data.jobId);
      const targetUid = trimmed(data.targetUid);
      const action = normalized(data.action);
      if (jobId) {
        jobIds.add(jobId);
        if (action === "like") likedJobs.add(jobId);
        if (action === "pass") passedJobs.add(jobId);
      }
      if (targetUid) targetIds.add(targetUid);
    }
  } catch (err) {
    logger.warn("swipe_feed_builder_swipe_history_failed", {actorUid, err});
  }

  for (const id of likedJobs) hiddenJobIds.add(id);
  for (const id of passedJobs) hiddenJobIds.add(id);

  return {jobIds, targetIds, hiddenJobIds};
}

async function fetchGeoPoints(
  collectionName: string,
  ids: string[],
): Promise<Map<string, GeoPoint>> {
  const out = new Map<string, GeoPoint>();
  const unique = [...new Set(ids.filter((id) => id.length > 0))];
  for (let i = 0; i < unique.length; i += 30) {
    const batch = unique.slice(i, i + 30);
    const refs = batch.map((id) => db().collection(collectionName).doc(id));
    const snaps = await db().getAll(...refs);
    for (const snap of snaps) {
      if (!snap.exists) continue;
      const data = snap.data() ?? {};
      const lat = data.lat as number | undefined;
      const lng = data.lng as number | undefined;
      if (typeof lat === "number" && typeof lng === "number") {
        out.set(snap.id, {lat, lng});
      }
    }
  }
  return out;
}

async function resolveEmployerCenter(employerUid: string): Promise<GeoPoint | null> {
  try {
    const jobPoints = await db().collection("job_geo_points")
      .where("ownerUid", "==", employerUid)
      .orderBy("updatedAt", "desc")
      .limit(1)
      .get();
    if (!jobPoints.empty) {
      const data = jobPoints.docs[0].data();
      const lat = data.lat as number | undefined;
      const lng = data.lng as number | undefined;
      if (typeof lat === "number" && typeof lng === "number") {
        return {lat, lng};
      }
    }
  } catch (err) {
    logger.debug("swipe_feed_builder_employer_center_geo_fallback", {employerUid, err});
  }

  const employerDoc = await db().collection("employer_profiles").doc(employerUid).get();
  const location = trimmed(employerDoc.data()?.location);
  if (location) return null;

  return null;
}

async function resolveEmployerDefaults(employerUid: string): Promise<{
  skills: Set<string>;
  scheduleHints: Set<string>;
}> {
  const skills = new Set<string>();
  const scheduleHints = new Set<string>();
  try {
    const jobs = await db().collection("job_postings")
      .where("employerUid", "==", employerUid)
      .where("status", "==", "active")
      .limit(5)
      .get();
    for (const doc of jobs.docs) {
      const data = doc.data();
      for (const skill of splitSkillsLabel(trimmed(data.requiredSkills))) {
        skills.add(skill);
      }
      const schedule = normalized(data.schedule);
      if (schedule) scheduleHints.add(schedule);
    }
  } catch (err) {
    logger.debug("swipe_feed_builder_employer_defaults_failed", {employerUid, err});
  }
  return {skills, scheduleHints};
}

async function fetchEmployerMedia(
  employerUids: string[],
): Promise<Map<string, {companyName: string; imageUrl: string | null}>> {
  const out = new Map<string, {companyName: string; imageUrl: string | null}>();
  const unique = [...new Set(employerUids.filter((id) => id.length > 0))];
  for (let i = 0; i < unique.length; i += 30) {
    const batch = unique.slice(i, i + 30);
    const refs = batch.map((id) => db().collection("employer_profiles").doc(id));
    const snaps = await db().getAll(...refs);
    for (const snap of snaps) {
      if (!snap.exists) continue;
      const data = snap.data() ?? {};
      out.set(snap.id, {
        companyName: trimmed(data.companyName ?? data.name),
        imageUrl: trimmed(data.logoUrl ?? data.imageUrl) || null,
      });
    }
  }
  return out;
}

function compareEmployerWorkers(a: EmployerCandidate, b: EmployerCandidate): number {
  if (b.skillMatchCount !== a.skillMatchCount) {
    return b.skillMatchCount - a.skillMatchCount;
  }
  const avail = Number(b.availabilityMatch) - Number(a.availabilityMatch);
  if (avail !== 0) return avail;
  if (a.distanceKm !== b.distanceKm) return a.distanceKm - b.distanceKm;
  if (b.ratingScore !== a.ratingScore) return b.ratingScore - a.ratingScore;
  return Number(b.readyPriority) - Number(a.readyPriority);
}

function compareWorkerJobs(a: WorkerJobCandidate, b: WorkerJobCandidate): number {
  if (a.distanceKm !== b.distanceKm) return a.distanceKm - b.distanceKm;
  const role = Number(b.rolePreferenceMatch) - Number(a.rolePreferenceMatch);
  if (role !== 0) return role;
  if (b.skillMatchCount !== a.skillMatchCount) {
    return b.skillMatchCount - a.skillMatchCount;
  }
  if (b.payValue !== a.payValue) return b.payValue - a.payValue;
  const ready = Number(b.readyPriority) - Number(a.readyPriority);
  if (ready !== 0) return ready;
  return b.behaviorRoleBoost - a.behaviorRoleBoost;
}

function workerDisplayName(data: Record<string, unknown>): string {
  return trimmed(data.displayName ?? data.name ?? data.fullName);
}

function workerPhotoUrl(data: Record<string, unknown>): string | null {
  return trimmed(data.photoUrl ?? data.profileImageUrl ?? data.avatarUrl) || null;
}

async function buildEmployerWorkerItems(
  employerUid: string,
  filters: SwipeDiscoveryFilters,
  swipeHistory: {targetIds: Set<string>},
): Promise<RankedFeedItem[]> {
  const applyHardFilters = hasActiveEmployerDiscoveryFilters(filters);
  const defaults = await resolveEmployerDefaults(employerUid);
  const center = await resolveEmployerCenter(employerUid);

  let workerDocs;
  try {
    workerDocs = await db().collection("worker_profiles").limit(MAX_WORKERS).get();
  } catch (err) {
    logger.error("swipe_feed_builder_worker_profiles_failed", {employerUid, err});
    return [];
  }

  const workerIds = workerDocs.docs.map((d) => d.id);
  const workerGeo = await fetchGeoPoints("worker_geo_points", workerIds);

  const scoringSkills = filters.skills.size > 0 ? filters.skills : defaults.skills;
  const scoringAvailability = filters.availabilityWindows.size > 0 ?
    filters.availabilityWindows :
    defaults.scheduleHints;

  const candidates: EmployerCandidate[] = [];
  const roleFilter = normalized(filters.roleCategory);

  for (const doc of workerDocs.docs) {
    if (doc.id === employerUid) continue;
    if (swipeHistory.targetIds.has(doc.id)) continue;

    const data = doc.data();
    const name = workerDisplayName(data);
    const photoUrl = workerPhotoUrl(data);
    const location = trimmed(data.location);
    const availability = trimmed(data.availability);
    const isReadyNow = data.isReadyNow === true;
    const roleInterests = ((data.roleInterests as unknown[] | undefined) ?? [])
      .filter((v): v is string => typeof v === "string")
      .map((v) => v.trim())
      .filter((v) => v.length > 0);
    const skills = ((data.skills as unknown[] | undefined) ?? [])
      .filter((v): v is string => typeof v === "string")
      .map((v) => v.trim())
      .filter((v) => v.length > 0);
    const normalizedWorkerSkills = new Set(skills.map((s) => s.toLowerCase()));

    if (applyHardFilters) {
      if (roleFilter && !roleInterests.map((r) => r.toLowerCase()).includes(roleFilter)) {
        continue;
      }
      if (filters.sectorCategory) {
        const workerSector = normalized(data.sector);
        if (workerSector !== normalized(filters.sectorCategory)) continue;
      }
      if (filters.skills.size > 0) {
        const ok = [...filters.skills].every((s) => normalizedWorkerSkills.has(s));
        if (!ok) continue;
      }
      if (filters.availabilityWindows.size > 0) {
        const avail = normalized(availability);
        const match = [...filters.availabilityWindows].some((w) => avail.includes(w));
        if (!match) continue;
      }
      if (filters.visaStatus) {
        if (normalized(data.visaStatus) !== normalized(filters.visaStatus)) continue;
      }
    }

    const point = workerGeo.get(doc.id);
    const distanceKm = center && point ? haversineKm(center, point) : 0;
    const skillMatchCount = scoringSkills.size === 0 ?
      normalizedWorkerSkills.size :
      [...scoringSkills].filter((s) => normalizedWorkerSkills.has(s)).length;
    const availabilityMatch = scoringAvailability.size === 0 ?
      true :
      [...scoringAvailability].some((w) => normalized(availability).includes(w));
    const primaryRole = roleInterests[0] ?? "Worker";

    candidates.push({
      cardId: doc.id,
      distanceKm,
      skillMatchCount,
      availabilityMatch,
      ratingScore: 0,
      readyPriority: isReadyNow,
      payload: {
        id: doc.id,
        title: name || "Worker profile",
        role: primaryRole,
        pay: "Pay negotiable",
        location: center && point ? distanceLabelKm(distanceKm) : (location || "Location available"),
        availability: availability || "Availability not set",
        skills: skills.length > 0 ? skills.join(", ") : "Skills not listed",
        image: photoUrl,
        subjectUid: doc.id,
        isReadyNow,
        discoveryMode: "employerWorkers",
      },
    });
  }

  let filtered = candidates;
  if (applyHardFilters && filtered.length > 0) {
    filtered = filtered.filter((c) => c.distanceKm <= filters.maxDistanceKm);
  }

  filtered.sort(compareEmployerWorkers);
  const slice = filtered.slice(0, MAX_FEED_ITEMS);
  return slice.map((c, index) => ({
    cardId: c.cardId,
    precomputedScore: MAX_FEED_ITEMS - index,
    payload: {
      ...c.payload,
      precomputedScore: MAX_FEED_ITEMS - index,
      builtAt: FieldValue.serverTimestamp(),
    },
  }));
}

async function buildWorkerJobItems(
  workerUid: string,
  filters: SwipeDiscoveryFilters,
  swipeHistory: {hiddenJobIds: Set<string>},
): Promise<RankedFeedItem[]> {
  const needsDistance = hasActiveWorkerDistanceFilter(filters);

  const workerProfile = await db().collection("worker_profiles").doc(workerUid).get();
  const workerData = workerProfile.data() ?? {};
  const preferredRoles = new Set(
    ((workerData.roleInterests as unknown[] | undefined) ?? [])
      .filter((v): v is string => typeof v === "string")
      .map((v) => v.trim().toLowerCase())
      .filter((v) => v.length > 0),
  );
  const workerSkills = new Set(
    ((workerData.skills as unknown[] | undefined) ?? [])
      .filter((v): v is string => typeof v === "string")
      .map((v) => v.trim().toLowerCase())
      .filter((v) => v.length > 0),
  );
  const workerAvailability = normalized(workerData.availability);

  let center: GeoPoint | null = null;
  if (needsDistance) {
    const geo = await db().collection("worker_geo_points").doc(workerUid).get();
    const lat = geo.data()?.lat as number | undefined;
    const lng = geo.data()?.lng as number | undefined;
    if (typeof lat === "number" && typeof lng === "number") {
      center = {lat, lng};
    }
  }

  let jobSnapshot;
  try {
    jobSnapshot = await db().collection("job_postings")
      .where("status", "==", "active")
      .orderBy("updatedAt", "desc")
      .limit(MAX_JOBS)
      .get();
  } catch (err) {
    logger.error("swipe_feed_builder_jobs_failed", {workerUid, err});
    return [];
  }

  const jobIds = jobSnapshot.docs.map((d) => d.id);
  const employerUids = jobSnapshot.docs
    .map((d) => trimmed(d.data().employerUid))
    .filter((id) => id.length > 0);
  const jobGeo = needsDistance ? await fetchGeoPoints("job_geo_points", jobIds) : new Map();
  const employerMedia = await fetchEmployerMedia(employerUids);

  const roleFilter = normalized(filters.roleCategory);
  const sectorFilter = normalized(filters.sectorCategory);
  const requiredSkills = new Set([...filters.skills].map((s) => s.toLowerCase()));
  const scheduleFilters = new Set([...filters.availabilityWindows]);

  const candidates: WorkerJobCandidate[] = [];

  for (const doc of jobSnapshot.docs) {
    if (swipeHistory.hiddenJobIds.has(doc.id)) continue;

    const data = doc.data();
    const role = trimmed(data.role);
    const pay = trimmed(data.pay);
    const schedule = trimmed(data.schedule);
    const location = trimmed(data.location);
    const requiredSkillsLabel = trimmed(data.requiredSkills);
    const description = trimmed(data.description);
    const title = trimmed(data.title);
    const employerUid = trimmed(data.employerUid);

    const normalizedRole = role.toLowerCase();
    const normalizedJobSkills = splitSkillsLabel(requiredSkillsLabel);

    if (roleFilter && normalizedRole !== roleFilter) continue;
    if (sectorFilter && normalized(data.sector) !== sectorFilter) continue;
    if (!passesPayFilter(pay, filters)) continue;
    if (scheduleFilters.size > 0) {
      const sched = schedule.toLowerCase();
      if (![...scheduleFilters].some((v) => sched.includes(v))) continue;
    }
    if (requiredSkills.size > 0) {
      const ok = [...requiredSkills].every((s) => normalizedJobSkills.has(s));
      if (!ok) continue;
    }

    const point = jobGeo.get(doc.id);
    const distanceKm = center && point ? haversineKm(center, point) : 0;
    const isRemote = isRemoteLocation(location);
    const rolePreferenceMatch =
      preferredRoles.size > 0 && preferredRoles.has(normalizedRole);
    const skillMatchCount = workerSkills.size === 0 ?
      0 :
      [...workerSkills].filter((s) => normalizedJobSkills.has(s)).length;
    const availabilityMatch =
      workerAvailability.length > 0 &&
      schedule.toLowerCase().includes(workerAvailability);
    const readyPriority =
      data.readyToHire === true || normalized(data.status) === "active";

    const media = employerMedia.get(employerUid);
    const distanceLabel = center && point ?
      distanceLabelKm(distanceKm) :
      (location || "Location available");

    candidates.push({
      cardId: doc.id,
      distanceKm,
      isRemote,
      rolePreferenceMatch,
      skillMatchCount,
      payValue: paySortValue(pay),
      availabilityMatch,
      readyPriority,
      behaviorRoleBoost: 0,
      payload: {
        id: doc.id,
        title: title || "Job Posting",
        role: role || "General role",
        pay: pay || "Pay not set",
        location: distanceLabel,
        schedule: schedule || "Schedule not set",
        skills: requiredSkillsLabel || "Skills not specified",
        bio: description || null,
        employerName: media?.companyName ?? null,
        image: media?.imageUrl ?? (trimmed(data.imageUrl) || null),
        subjectUid: employerUid || null,
        discoveryMode: "workerJobs",
      },
    });
  }

  let filtered = candidates;
  if (needsDistance) {
    filtered = filtered.filter((c) => c.isRemote || c.distanceKm <= filters.maxDistanceKm);
  }

  filtered.sort(compareWorkerJobs);
  const slice = filtered.slice(0, MAX_FEED_ITEMS);
  return slice.map((c, index) => ({
    cardId: c.cardId,
    precomputedScore: MAX_FEED_ITEMS - index,
    payload: {
      ...c.payload,
      precomputedScore: MAX_FEED_ITEMS - index,
      builtAt: FieldValue.serverTimestamp(),
    },
  }));
}

async function deleteExistingItemsForMode(
  userId: string,
  mode: DiscoveryMode,
): Promise<void> {
  const itemsRef = db().collection("swipe_feed").doc(userId).collection("items");
  let snapshot;
  try {
    snapshot = await itemsRef
      .where("discoveryMode", "==", mode)
      .limit(500)
      .get();
  } catch (err) {
    logger.warn("swipe_feed_builder_delete_query_fallback", {userId, mode, err});
    snapshot = await itemsRef.limit(500).get();
  }

  const toDelete = snapshot.docs.filter((doc) => {
    const dm = trimmed(doc.data().discoveryMode);
    return dm === mode || dm.length === 0;
  });

  for (let i = 0; i < toDelete.length; i += 400) {
    const batch = db().batch();
    const chunk = toDelete.slice(i, i + 400);
    for (const doc of chunk) {
      batch.delete(doc.ref);
    }
    await batch.commit();
  }
}

async function writeFeedItems(
  userId: string,
  mode: DiscoveryMode,
  items: RankedFeedItem[],
): Promise<void> {
  await deleteExistingItemsForMode(userId, mode);
  const itemsRef = db().collection("swipe_feed").doc(userId).collection("items");

  for (let i = 0; i < items.length; i += 400) {
    const batch = db().batch();
    const chunk = items.slice(i, i + 400);
    for (const item of chunk) {
      const docId = item.cardId.replace(/\//g, "_");
      batch.set(itemsRef.doc(docId), item.payload, {merge: false});
    }
    await batch.commit();
  }
}

export async function buildSwipeFeedForUser(
  userId: string,
  mode?: DiscoveryMode,
): Promise<{itemCount: number; modes: DiscoveryMode[]}> {
  const uid = trimmed(userId);
  if (!uid) return {itemCount: 0, modes: []};

  const parentRef = db().collection("swipe_feed").doc(uid);
  await parentRef.set({
    buildInProgress: true,
    buildStartedAt: FieldValue.serverTimestamp(),
  }, {merge: true});

  const started = Date.now();
  const modes: DiscoveryMode[] = [];

  try {
    const role = await loadUserRole(uid);
    const requestedMode = mode;
    const modesToBuild: DiscoveryMode[] = [];
    if (requestedMode) {
      modesToBuild.push(requestedMode);
    } else if (role === "employer") {
      modesToBuild.push("employerWorkers");
    } else if (role === "worker") {
      modesToBuild.push("workerJobs");
    } else {
      modesToBuild.push("workerJobs", "employerWorkers");
    }

    const swipeHistory = await fetchSwipeHistory(uid);
    let totalItems = 0;

    for (const discoveryMode of modesToBuild) {
      const contextKey = discoveryMode === "workerJobs" ?
        WORKER_CONTEXT_KEY :
        EMPLOYER_CONTEXT_KEY;
      const filters = await loadFilters(uid, contextKey);

      const items = discoveryMode === "employerWorkers" ?
        await buildEmployerWorkerItems(uid, filters, swipeHistory) :
        await buildWorkerJobItems(uid, filters, swipeHistory);

      await writeFeedItems(uid, discoveryMode, items);
      modes.push(discoveryMode);
      totalItems += items.length;
    }

    await parentRef.set({
      buildInProgress: false,
      feedBuiltAt: FieldValue.serverTimestamp(),
      lastBuildDurationMs: Date.now() - started,
      lastBuildItemCount: totalItems,
      lastBuildModes: modes,
    }, {merge: true});

    logger.info("swipe_feed_built", {
      userId: uid,
      modes,
      itemCount: totalItems,
      durationMs: Date.now() - started,
    });

    return {itemCount: totalItems, modes};
  } catch (err) {
    await parentRef.set({
      buildInProgress: false,
      lastBuildError: err instanceof Error ? err.message : String(err),
      lastBuildFailedAt: FieldValue.serverTimestamp(),
    }, {merge: true});
    throw err;
  }
}
