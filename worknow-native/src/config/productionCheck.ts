import { isLiveBackendMode } from './dataMode';

/** Logs once when the app boots in live backend mode. */
export function logProductionBackendMode(): void {
  if (!isLiveBackendMode()) return;
  if (__DEV__) {
    console.info('[WorkNow] Live backend: Firestore, Storage, Functions (worknow-3af75)');
  }
}
