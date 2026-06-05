import Icon from '@/global/Icon';
import AdminEmptyState from '@/components/AdminEmptyState';
import { useLiveCollection } from '@/admin/hooks';
import { formatRelativeTime, shortUid, toDate } from '@/admin/utils';
import { t } from '@/global/t';

const severityColor = { high: 'text-primary', medium: 'text-pink-light', low: 'text-muted-foreground' };

const mockFlags = [
  { type: 'Profile', user: 'EmployerXYZ', reason: 'Suspected fake listing', severity: 'High', reported: '30 min ago' },
  { type: 'Message', user: 'worker_88', reason: 'Inappropriate language in chat', severity: 'Medium', reported: '2 hrs ago' },
];

export default function AdminModerationPanel({ live = false, full = false }) {
  const { docs, loading, error } = useLiveCollection('moderation_reports', { max: full ? 120 : 20 });
  const openStatuses = new Set(['open', 'pending', 'in_review']);
  const liveFlags = docs
    .filter((doc) => openStatuses.has((doc.data().status || 'open').toLowerCase()))
    .map((doc) => {
      const data = doc.data();
      const severity = (data.severity || 'medium').toLowerCase();
      return {
        id: doc.id,
        type: data.type || 'Report',
        user: shortUid(data.targetUid || data.reporterUid),
        reason: data.evidenceSummary || data.type || '—',
        severity: severity.charAt(0).toUpperCase() + severity.slice(1),
        reported: formatRelativeTime(toDate(data.createdAt)),
      };
    });

  const flags = live ? liveFlags : mockFlags;
  const openCount = live ? liveFlags.length : 4;

  return (
    <div className="flex flex-col gap-4 p-5 rounded-lg bg-card border border-border">
      <div className="flex items-center justify-between">
        <span className="text-sm font-headings font-bold text-foreground">{t('Moderation Queue')}</span>
        <span className="text-xs text-primary font-body font-medium px-2 py-0.5 rounded-md bg-muted">
          {openCount} {t('open flags')}
        </span>
      </div>
      {error ? <AdminEmptyState error={error} /> : null}
      {loading && live ? (
        <p className="text-sm text-muted-foreground">{t('Loading reports…')}</p>
      ) : flags.length === 0 ? (
        <AdminEmptyState message={t('No open moderation reports.')} />
      ) : (
        <div className="flex flex-col gap-3">
          {flags.map((f, i) => (
            <div key={f.id || i} className="flex items-center gap-4 p-3 rounded-md bg-muted border border-border">
              <div className="w-9 h-9 rounded-md bg-card flex items-center justify-center flex-shrink-0">
                <Icon i="flag" size={15} />
              </div>
              <div className="flex-1 min-w-0">
                <div className="flex items-center gap-2 flex-wrap">
                  <span className="text-sm text-foreground font-body font-medium">{f.user}</span>
                  <span className="text-xs text-muted-foreground font-body px-1.5 py-0.5 rounded bg-card border border-border">
                    {f.type}
                  </span>
                  <span className={`text-xs font-body font-medium ml-auto ${severityColor[f.severity?.toLowerCase()] || 'text-muted-foreground'}`}>
                    {f.severity}
                  </span>
                </div>
                <p className="text-xs text-muted-foreground font-body truncate">{f.reason}</p>
              </div>
              <div className="flex flex-col items-end gap-2 flex-shrink-0">
                <span className="text-xs text-muted-foreground font-body">{f.reported}</span>
                <div className="flex gap-2">
                  <button type="button" className="px-2 py-1 rounded text-xs bg-primary text-primary-foreground font-body">
                    {t('Review')}
                  </button>
                  <button type="button" className="px-2 py-1 rounded text-xs border border-border text-muted-foreground font-body">
                    {t('Dismiss')}
                  </button>
                </div>
              </div>
            </div>
          ))}
        </div>
      )}
    </div>
  );
}
