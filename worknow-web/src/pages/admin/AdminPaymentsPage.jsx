import AdminPageHeader from '@/components/AdminPageHeader';
import AdminEmptyState from '@/components/AdminEmptyState';
import { useLiveCollection } from '@/admin/hooks';
import { shortUid } from '@/admin/utils';
import { t } from '@/global/t';

export default function AdminPaymentsPage() {
  const { docs, loading, error } = useLiveCollection('shift_logs', {
    orderField: 'updatedAt',
    max: 120,
  });

  return (
    <>
      <AdminPageHeader
        title={t('Payments')}
        subtitle={t('Shift payroll rows from shift_logs.')}
      />
      {error ? <AdminEmptyState error={error} /> : null}
      <div className="flex flex-col gap-4 p-5 rounded-lg bg-card border border-border">
        <div className="grid grid-cols-6 gap-3 px-3 py-2 text-xs text-muted-foreground border-b border-border">
          <span>{t('Shift')}</span>
          <span>{t('Employer')}</span>
          <span>{t('Worker')}</span>
          <span>{t('Shift status')}</span>
          <span>{t('Payment')}</span>
          <span>{t('Total pay')}</span>
        </div>
        {loading ? (
          <p className="text-sm text-muted-foreground px-3 py-4">{t('Loading shifts…')}</p>
        ) : docs.length === 0 ? (
          <AdminEmptyState message={t('No shift logs yet.')} />
        ) : (
          docs.map((doc) => {
            const data = doc.data();
            return (
              <div key={doc.id} className="grid grid-cols-6 gap-3 px-3 py-3 border-b border-border last:border-0 items-center">
                <span className="text-xs text-foreground">{shortUid(doc.id)}</span>
                <span className="text-xs text-muted-foreground">{shortUid(data.employerUid)}</span>
                <span className="text-xs text-muted-foreground">{shortUid(data.workerUid)}</span>
                <span className="text-xs text-muted-foreground capitalize">{data.shiftStatus || '—'}</span>
                <span className="text-xs text-accent capitalize">{data.paymentStatus || '—'}</span>
                <span className="text-xs text-foreground font-medium">
                  ${Number(data.totalPay || 0).toFixed(2)}
                </span>
              </div>
            );
          })
        )}
      </div>
    </>
  );
}
