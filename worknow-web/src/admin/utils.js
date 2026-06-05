export function toDate(value) {
  if (!value) return null;
  if (typeof value.toDate === 'function') return value.toDate();
  if (typeof value.seconds === 'number') return new Date(value.seconds * 1000);
  if (value instanceof Date) return value;
  const parsed = new Date(value);
  return Number.isNaN(parsed.getTime()) ? null : parsed;
}

export function last7DayLabels() {
  const labels = [];
  for (let i = 6; i >= 0; i -= 1) {
    const d = new Date();
    d.setDate(d.getDate() - i);
    labels.push(d.toLocaleDateString('en-AU', { weekday: 'narrow' }));
  }
  return labels;
}

export function bucketDocsByLast7Days(docs, dateField = 'createdAt') {
  const labels = last7DayLabels();
  const counts = Array(7).fill(0);
  const start = new Date();
  start.setDate(start.getDate() - 6);
  start.setHours(0, 0, 0, 0);

  docs.forEach((doc) => {
    const date = toDate(doc.data()[dateField]);
    if (!date || date < start) return;
    const index = Math.floor((date - start) / (24 * 60 * 60 * 1000));
    if (index >= 0 && index < 7) counts[index] += 1;
  });

  return labels.map((day, i) => ({ day, value: counts[i] }));
}

export function formatRelativeTime(value) {
  const date = toDate(value);
  if (!date) return '—';
  const diffMs = Date.now() - date.getTime();
  const mins = Math.floor(diffMs / 60000);
  if (mins < 1) return 'Just now';
  if (mins < 60) return `${mins} min ago`;
  const hrs = Math.floor(mins / 60);
  if (hrs < 24) return `${hrs} hr ago`;
  const days = Math.floor(hrs / 24);
  return `${days} d ago`;
}

export function shortUid(uid = '') {
  if (!uid) return '—';
  return uid.length > 10 ? `${uid.slice(0, 6)}…${uid.slice(-4)}` : uid;
}
