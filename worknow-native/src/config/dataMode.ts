/**
 * Production default: live Firestore/Storage/Functions (Flutter parity).
 * Set EXPO_PUBLIC_USE_MOCK_DATA=true only for offline UI demos.
 */
export function isMockDataMode(): boolean {
  const raw = (process.env.EXPO_PUBLIC_USE_MOCK_DATA ?? '').trim().toLowerCase();
  return raw === 'true' || raw === '1' || raw === 'yes';
}

export function isLiveBackendMode(): boolean {
  return !isMockDataMode();
}
