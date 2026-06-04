import { deleteField, doc, serverTimestamp, setDoc, Timestamp } from 'firebase/firestore';
import { isMockDataMode } from '../config/dataMode';
import {
  calculatedExpiry,
  isReadyNowActive,
  isReadyNowExpired,
} from '../domain/readyNowPolicy';
import type { WorkerProfile } from '../domain/types';
import { db } from '../firebase/config';
import { toDate } from './firestoreUtils';
import { mockWorkerProfile } from './mock/fixtures';

let mockProfileState = { ...mockWorkerProfile };

export function getMockWorkerProfileState(): WorkerProfile {
  return { ...mockProfileState };
}

export function mapWorkerProfileDoc(uid: string, data: Record<string, unknown>): WorkerProfile {
  const activatedAtRaw = data.activatedAt;
  const activatedAt =
    activatedAtRaw != null && activatedAtRaw !== ''
      ? toDate(activatedAtRaw)
      : null;
  const expiresAtRaw = data.expiresAt;
  const expiresAt =
    expiresAtRaw != null && expiresAtRaw !== '' ? toDate(expiresAtRaw) : null;

  return {
    uid,
    firstName: String(data.firstName ?? ''),
    middleName: String(data.middleName ?? ''),
    lastName: String(data.lastName ?? ''),
    roleInterests: Array.isArray(data.roleInterests)
      ? (data.roleInterests as string[]).map(String)
      : [],
    skills: Array.isArray(data.skills) ? (data.skills as string[]).map(String) : [],
    availability: String(data.availability ?? ''),
    location: String(data.location ?? ''),
    photoUrl: data.photoUrl ? String(data.photoUrl) : null,
    videoUrl: data.videoUrl ? String(data.videoUrl) : null,
    showcasePhotoUrls: Array.isArray(data.showcasePhotoUrls)
      ? (data.showcasePhotoUrls as string[]).map(String).filter((u) => u.trim())
      : [],
    showcaseVideoUrls: Array.isArray(data.showcaseVideoUrls)
      ? (data.showcaseVideoUrls as string[]).map(String).filter((u) => u.trim())
      : (data.videoUrl ? [String(data.videoUrl)] : []),
    documents: Array.isArray(data.documents)
      ? (data.documents as Record<string, unknown>[]).map((d) => ({
          url: String(d.url ?? ''),
          name: String(d.name ?? ''),
          sizeBytes: Number(d.sizeBytes ?? 0),
          uploadedAtMs: Number(d.uploadedAtMs ?? 0),
        }))
      : [],
    isReadyNow: Boolean(data.isReadyNow),
    activatedAt,
    expiresAt,
    createdAt: toDate(data.createdAt),
    updatedAt: toDate(data.updatedAt),
  };
}

/** Clears stale ready-now on read (Flutter `_expireIfStale`). */
export async function expireReadyNowIfStale(profile: WorkerProfile): Promise<WorkerProfile> {
  if (!profile.isReadyNow || !profile.activatedAt) {
    return profile;
  }
  const now = new Date();
  const expiry = calculatedExpiry(profile.activatedAt);
  if (!isReadyNowExpired(now, profile.activatedAt)) {
    return { ...profile, expiresAt: expiry };
  }

  if (isMockDataMode()) {
    mockProfileState = {
      ...profile,
      isReadyNow: false,
      expiresAt: expiry,
      updatedAt: now,
    };
    return mockProfileState;
  }

  await setDoc(
    doc(db, 'worker_profiles', profile.uid),
    {
      isReadyNow: false,
      expiresAt: Timestamp.fromDate(expiry),
      updatedAt: serverTimestamp(),
    },
    { merge: true },
  );

  return { ...profile, isReadyNow: false, expiresAt: expiry, updatedAt: now };
}

export function isReadyNowEligible(profile: WorkerProfile): boolean {
  return (
    profile.firstName.trim().length > 0 &&
    profile.lastName.trim().length > 0 &&
    profile.location.trim().length > 0 &&
    profile.availability.trim().length > 0
  );
}

export async function setWorkerReadyNowStatus(uid: string, enabled: boolean): Promise<void> {
  if (isMockDataMode()) {
    const now = new Date();
    if (enabled) {
      mockProfileState = {
        ...mockProfileState,
        uid,
        isReadyNow: true,
        activatedAt: now,
        expiresAt: calculatedExpiry(now),
        updatedAt: now,
      };
    } else {
      mockProfileState = {
        ...mockProfileState,
        uid,
        isReadyNow: false,
        activatedAt: null,
        expiresAt: null,
        updatedAt: now,
      };
    }
    return;
  }

  if (enabled) {
    await setDoc(
      doc(db, 'worker_profiles', uid),
      {
        isReadyNow: true,
        activatedAt: serverTimestamp(),
        expiresAt: deleteField(),
        updatedAt: serverTimestamp(),
      },
      { merge: true },
    );
    return;
  }

  await setDoc(
    doc(db, 'worker_profiles', uid),
    {
      isReadyNow: false,
      activatedAt: deleteField(),
      expiresAt: deleteField(),
      updatedAt: serverTimestamp(),
    },
    { merge: true },
  );
}

export { isReadyNowActive };
