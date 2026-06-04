import { toDate } from './firestoreUtils';

const PASS_COOLDOWN_MS = 48 * 60 * 60 * 1000;
const MAX_PASSES = 3;

type JobSwipeState = {
  liked: boolean;
  passCount: number;
  lastPassAt: Date | null;
};

function isHidden(state: JobSwipeState, now: Date): boolean {
  if (state.liked) return true;
  if (state.passCount >= MAX_PASSES) return true;
  if (state.lastPassAt && now.getTime() - state.lastPassAt.getTime() < PASS_COOLDOWN_MS) {
    return true;
  }
  return false;
}

export function buildWorkerJobSwipeHistory(
  docs: Iterable<{ jobId?: string; action?: string; timestamp?: unknown }>,
): { shouldHideJob: (jobId: string, now?: Date) => boolean } {
  const byJob = new Map<string, JobSwipeState>();
  for (const data of docs) {
    const jobId = String(data.jobId ?? '').trim();
    if (!jobId) continue;
    const action = String(data.action ?? '').trim().toLowerCase();
    const state = byJob.get(jobId) ?? { liked: false, passCount: 0, lastPassAt: null };
    if (action === 'like') {
      state.liked = true;
    } else if (action === 'pass') {
      state.passCount += 1;
      const ts = data.timestamp ? toDate(data.timestamp) : null;
      if (ts && (!state.lastPassAt || ts > state.lastPassAt)) {
        state.lastPassAt = ts;
      }
    }
    byJob.set(jobId, state);
  }
  return {
    shouldHideJob(jobId: string, now = new Date()) {
      const state = byJob.get(jobId);
      if (!state) return false;
      return isHidden(state, now);
    },
  };
}
