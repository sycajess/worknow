import type { AppGeoPoint } from './types';

/** Parses "lat,lng" or similar from location text. */
export function tryParseLatLng(text: string): AppGeoPoint | null {
  const trimmed = text.trim();
  const match = trimmed.match(/^(-?\d+(?:\.\d+)?)\s*[,]\s*(-?\d+(?:\.\d+)?)$/);
  if (!match) return null;
  const lat = Number(match[1]);
  const lng = Number(match[2]);
  if (!Number.isFinite(lat) || !Number.isFinite(lng)) return null;
  if (lat < -90 || lat > 90 || lng < -180 || lng > 180) return null;
  return { latitude: lat, longitude: lng };
}

export function fallbackPointFromText(text: string, near?: AppGeoPoint): AppGeoPoint {
  const parsed = tryParseLatLng(text);
  if (parsed) return parsed;
  const normalized = text.trim().toLowerCase();
  if (!normalized) {
    return near ?? { latitude: 0, longitude: 0 };
  }
  let hash = 0;
  for (let i = 0; i < normalized.length; i++) {
    hash = (hash * 31 + normalized.charCodeAt(i)) & 0x7fffffff;
  }
  const lat = -50 + ((hash % 10000) / 10000) * 100;
  const lon = -170 + (((hash / 10000) % 10000) / 10000) * 340;
  if (!near) return { latitude: lat, longitude: lon };
  const jitterLat = (((hash % 2001) - 1000) / 1000) * 0.08;
  const jitterLon = ((((hash / 2001) % 2001) - 1000) / 1000) * 0.08;
  return {
    latitude: Math.min(85, Math.max(-85, near.latitude + jitterLat)),
    longitude: Math.min(179.9, Math.max(-179.9, near.longitude + jitterLon)),
  };
}
