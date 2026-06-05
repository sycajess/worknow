import AdminPageHeader from '@/components/AdminPageHeader';
import AdminEmptyState from '@/components/AdminEmptyState';
import { useLiveCollection } from '@/admin/hooks';
import { shortUid } from '@/admin/utils';
import { t } from '@/global/t';

export default function AdminReviewsPage() {
  const { docs, loading, error } = useLiveCollection('ratings', { max: 120 });

  return (
    <>
      <AdminPageHeader
        title={t('Reviews')}
        subtitle={t('Two-way ratings from the ratings collection.')}
      />
      {error ? <AdminEmptyState error={error} /> : null}
      <div className="flex flex-col gap-4 p-5 rounded-lg bg-card border border-border">
        <div className="grid grid-cols-5 gap-4 px-3 py-2 text-xs text-muted-foreground border-b border-border">
          <span>{t('Rating')}</span>
          <span>{t('From')}</span>
          <span>{t('To')}</span>
          <span className="col-span-2">{t('Review')}</span>
        </div>
        {loading ? (
          <p className="text-sm text-muted-foreground px-3 py-4">{t('Loading reviews…')}</p>
        ) : docs.length === 0 ? (
          <AdminEmptyState message={t('No reviews yet.')} />
        ) : (
          docs.map((doc) => {
            const data = doc.data();
            return (
              <div key={doc.id} className="grid grid-cols-5 gap-4 px-3 py-3 border-b border-border last:border-0 items-center">
                <span className="text-sm text-accent font-bold">{data.rating ?? '—'}★</span>
                <span className="text-xs text-muted-foreground">{shortUid(data.raterUid)}</span>
                <span className="text-xs text-muted-foreground">{shortUid(data.rateeUid)}</span>
                <span className="col-span-2 text-xs text-muted-foreground truncate">
                  {data.isDeletedByAdmin ? t('[Removed by moderation]') : data.review || '—'}
                </span>
              </div>
            );
          })
        )}
      </div>
    </>
  );
}
