import AdminPageHeader from '@/components/AdminPageHeader';
import AdminEmptyState from '@/components/AdminEmptyState';
import { useLiveCollection } from '@/admin/hooks';
import { formatRelativeTime, shortUid, toDate } from '@/admin/utils';
import { t } from '@/global/t';

export default function AdminMessagesPage() {
  const { docs, loading, error } = useLiveCollection('conversations', {
    orderField: 'updatedAt',
    max: 120,
  });

  return (
    <>
      <AdminPageHeader
        title={t('Messages')}
        subtitle={t('Conversation metadata only — message bodies stay in subcollections.')}
      />
      {error ? <AdminEmptyState error={error} /> : null}
      <div className="flex flex-col gap-4 p-5 rounded-lg bg-card border border-border">
        <div className="grid grid-cols-6 gap-3 px-3 py-2 text-xs text-muted-foreground border-b border-border">
          <span>{t('Conversation')}</span>
          <span>{t('Match')}</span>
          <span className="col-span-2">{t('Last message')}</span>
          <span>{t('Flags')}</span>
          <span>{t('Updated')}</span>
        </div>
        {loading ? (
          <p className="text-sm text-muted-foreground px-3 py-4">{t('Loading conversations…')}</p>
        ) : docs.length === 0 ? (
          <AdminEmptyState message={t('No conversations yet.')} />
        ) : (
          docs.map((doc) => {
            const data = doc.data();
            const flags = [
              data.isLocked ? t('Locked') : null,
              data.isFlagged ? t('Flagged') : null,
            ].filter(Boolean);
            return (
              <div key={doc.id} className="grid grid-cols-6 gap-3 px-3 py-3 border-b border-border last:border-0 items-center">
                <span className="text-xs text-foreground">{shortUid(doc.id)}</span>
                <span className="text-xs text-muted-foreground">{shortUid(data.matchId)}</span>
                <span className="col-span-2 text-xs text-muted-foreground truncate">
                  {data.lastMessageText || data.lastMessageType || '—'}
                </span>
                <span className="text-xs text-primary">{flags.join(', ') || '—'}</span>
                <span className="text-xs text-muted-foreground">{formatRelativeTime(toDate(data.updatedAt))}</span>
              </div>
            );
          })
        )}
      </div>
    </>
  );
}
