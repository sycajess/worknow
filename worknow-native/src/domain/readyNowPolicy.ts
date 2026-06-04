/** Aligned with Flutter `ReadyNowPolicy` / `firebase_worker_profile_repository`. */
export const READY_NOW_WINDOW_MS = 48 * 60 * 60 * 1000;

export function calculatedExpiry(
  activatedAt: Date,
  windowMs: number = READY_NOW_WINDOW_MS,
): Date {
  return new Date(activatedAt.getTime() + windowMs);
}

export function isReadyNowExpired(
  now: Date,
  activatedAt: Date,
  windowMs: number = READY_NOW_WINDOW_MS,
): boolean {
  return now.getTime() > activatedAt.getTime() + windowMs;
}

export function isReadyNowActive(params: {
  isReadyNow: boolean;
  activatedAt: Date | null;
  now?: Date;
}): boolean {
  if (!params.isReadyNow || !params.activatedAt) return false;
  return !isReadyNowExpired(params.now ?? new Date(), params.activatedAt);
}

export function formatReadyNowRemaining(activatedAt: Date, now = new Date()): string {
  const expires = calculatedExpiry(activatedAt);
  const ms = expires.getTime() - now.getTime();
  if (ms <= 0) return 'Expired';
  const hours = Math.floor(ms / (60 * 60 * 1000));
  if (hours >= 24) {
    const days = Math.floor(hours / 24);
    return `${days}d ${hours % 24}h left`;
  }
  return `${hours}h left`;
}
