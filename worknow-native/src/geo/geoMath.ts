import type { AppGeoPoint } from './types';

const EARTH_RADIUS_KM = 6371;

function degToRad(deg: number): number {
  return (deg * Math.PI) / 180;
}

function hav(rad: number): number {
  return (1 - Math.cos(rad)) / 2;
}

export function distanceKm(a: AppGeoPoint, b: AppGeoPoint): number {
  const dLat = degToRad(b.latitude - a.latitude);
  const dLon = degToRad(b.longitude - a.longitude);
  const lat1 = degToRad(a.latitude);
  const lat2 = degToRad(b.latitude);
  const h = hav(dLat) + hav(dLon) * Math.cos(lat1) * Math.cos(lat2);
  const arc = 2 * Math.asin(Math.sqrt(Math.min(1, Math.max(0, h))));
  return EARTH_RADIUS_KM * arc;
}

export function formatDistanceKm(km: number): string {
  if (km < 1) return `${Math.round(km * 1000)} m`;
  if (km < 10) return `${km.toFixed(1)} km`;
  return `${Math.round(km)} km`;
}
