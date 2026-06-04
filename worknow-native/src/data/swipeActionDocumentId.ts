/** Matches Flutter `SwipeActionDocumentId`. */
function normalize(value: string): string {
  const n = value
    .trim()
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, '_')
    .replace(/_+/g, '_')
    .replace(/^_+|_+$/g, '');
  return n.length === 0 ? 'unknown' : n;
}

export function swipeActionDocumentId(params: {
  actorUid: string;
  targetUid: string;
  action: string;
  jobId?: string | null;
}): string {
  const action = normalize(params.action);
  const jobId = params.jobId?.trim();
  if (jobId) {
    return [normalize(params.actorUid), normalize(params.targetUid), action, normalize(jobId)].join('__');
  }
  return [normalize(params.actorUid), normalize(params.targetUid), normalize('pass'), normalize('none')].join('__');
}
