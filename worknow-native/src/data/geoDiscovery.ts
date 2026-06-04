import { doc, serverTimestamp, setDoc } from 'firebase/firestore';
import { isMockDataMode } from '../config/dataMode';
import type { AppGeoPoint } from '../geo/types';
import { fallbackPointFromText } from '../geo/geoPointParser';
import { db } from '../firebase/config';

export async function saveJobGeoPoint(params: {
  jobId: string;
  employerUid: string;
  point: AppGeoPoint;
}): Promise<void> {
  if (isMockDataMode()) return;
  await setDoc(
    doc(db, 'job_geo_points', params.jobId),
    {
      entityId: params.jobId,
      ownerUid: params.employerUid,
      lat: params.point.latitude,
      lng: params.point.longitude,
      updatedAt: serverTimestamp(),
    },
    { merge: true },
  );
}

export async function saveWorkerGeoPoint(params: {
  workerUid: string;
  point: AppGeoPoint;
}): Promise<void> {
  if (isMockDataMode()) return;
  await setDoc(
    doc(db, 'worker_geo_points', params.workerUid),
    {
      entityId: params.workerUid,
      ownerUid: params.workerUid,
      lat: params.point.latitude,
      lng: params.point.longitude,
      updatedAt: serverTimestamp(),
    },
    { merge: true },
  );
}

/** Resolve geo for job save — GPS when permitted, else parse/hash location label. */
export async function resolveGeoPointFromLocationLabel(
  locationLabel: string,
): Promise<AppGeoPoint | null> {
  const trimmed = locationLabel.trim();
  if (!trimmed) return null;
  try {
    const Location = await import('expo-location');
    const enabled = await Location.hasServicesEnabledAsync();
    if (enabled) {
      const { status } = await Location.getForegroundPermissionsAsync();
      if (status === 'granted') {
        const pos = await Location.getCurrentPositionAsync({
          accuracy: Location.Accuracy.Balanced,
        });
        return { latitude: pos.coords.latitude, longitude: pos.coords.longitude };
      }
    }
  } catch {
    // fall through
  }
  return fallbackPointFromText(trimmed);
}
