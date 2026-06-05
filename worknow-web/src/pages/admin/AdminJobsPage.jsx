import AdminPageHeader from '@/components/AdminPageHeader';
import AdminEmptyState from '@/components/AdminEmptyState';
import { useLiveCollection } from '@/admin/hooks';
import { formatRelativeTime, shortUid, toDate } from '@/admin/utils';
import { t } from '@/global/t';

const statusColor = {
  active: 'bg-accent text-accent-foreground',
  archived: 'bg-muted text-muted-foreground',
  paused: 'bg-muted text-muted-foreground',
};

export default function AdminJobsPage() {
  const { docs, loading, error } = useLiveCollection('job_postings', {
    orderField: 'updatedAt',
    max: 120,
  });

  return (
    <>
      <AdminPageHeader
        title={t('Job Listings')}
        subtitle={t('Live job postings ordered by updatedAt.')}
      />
      {error ? <AdminEmptyState error={error} /> : null}
      <div className="flex flex-col gap-4 p-5 rounded-lg bg-card border border-border">
        <div className="grid grid-cols-7 gap-3 px-3 py-2 text-xs text-muted-foreground border-b border-border">
          <span className="col-span-2">{t('Job Title')}</span>
          <span>{t('Employer')}</span>
          <span>{t('Pay')}</span>
          <span>{t('Status')}</span>
          <span>{t('Moderation')}</span>
          <span>{t('Updated')}</span>
        </div>
        {loading ? (
          <p className="text-sm text-muted-foreground px-3 py-4">{t('Loading jobs…')}</p>
        ) : docs.length === 0 ? (
          <AdminEmptyState message={t('No job listings found.')} />
        ) : (
          docs.map((doc) => {
            const data = doc.data();
            const status = (data.status || '—').toLowerCase();
            return (
              <div key={doc.id} className="grid grid-cols-7 gap-3 px-3 py-3 border-b border-border last:border-0 items-center">
                <span className="col-span-2 text-sm text-foreground font-medium truncate">
                  {data.title || t('Untitled')}
                </span>
                <span className="text-xs text-muted-foreground truncate">{shortUid(data.employerUid)}</span>
                <span className="text-xs text-accent font-medium">{data.pay || '—'}</span>
                <span className={`text-xs px-2 py-0.5 rounded-md w-fit capitalize ${statusColor[status] || 'bg-muted text-muted-foreground'}`}>
                  {status}
                </span>
                <span className="text-xs text-muted-foreground capitalize">{data.moderationStatus || 'clean'}</span>
                <span className="text-xs text-muted-foreground">{formatRelativeTime(toDate(data.updatedAt))}</span>
              </div>
            );
          })
        )}
      </div>
    </>
  );
}
