import AdminPageHeader from '@/components/AdminPageHeader';
import AdminEmptyState from '@/components/AdminEmptyState';
import { useLiveCollection } from '@/admin/hooks';
import { formatRelativeTime, shortUid, toDate } from '@/admin/utils';
import { t } from '@/global/t';

export default function AdminMatchesPage() {
  const { docs, loading, error } = useLiveCollection('matches', { max: 120 });

  return (
    <>
      <AdminPageHeader
        title={t('Matches')}
        subtitle={t('Mutual matches from the matches collection.')}
      />
      {error ? <AdminEmptyState error={error} /> : null}
      <div className="flex flex-col gap-4 p-5 rounded-lg bg-card border border-border">
        <div className="grid grid-cols-5 gap-4 px-3 py-2 text-xs text-muted-foreground border-b border-border">
          <span>{t('Match ID')}</span>
          <span>{t('Worker')}</span>
          <span>{t('Employer')}</span>
          <span>{t('Job')}</span>
          <span>{t('Created')}</span>
        </div>
        {loading ? (
          <p className="text-sm text-muted-foreground px-3 py-4">{t('Loading matches…')}</p>
        ) : docs.length === 0 ? (
          <AdminEmptyState message={t('No matches yet.')} />
        ) : (
          docs.map((doc) => {
            const data = doc.data();
            return (
              <div key={doc.id} className="grid grid-cols-5 gap-4 px-3 py-3 border-b border-border last:border-0 items-center">
                <span className="text-xs text-foreground font-medium">{shortUid(doc.id)}</span>
                <span className="text-xs text-muted-foreground">{shortUid(data.workerUid)}</span>
                <span className="text-xs text-muted-foreground">{shortUid(data.employerUid)}</span>
                <span className="text-xs text-muted-foreground">{shortUid(data.jobId)}</span>
                <span className="text-xs text-muted-foreground">{formatRelativeTime(toDate(data.createdAt))}</span>
              </div>
            );
          })
        )}
      </div>
    </>
  );
}
