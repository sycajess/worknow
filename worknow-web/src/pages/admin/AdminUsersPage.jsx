import AdminPageHeader from '@/components/AdminPageHeader';
import AdminEmptyState from '@/components/AdminEmptyState';
import UserAvatar from '@/global/UserAvatar';
import { useLiveCollection } from '@/admin/hooks';
import { formatRelativeTime, shortUid, toDate } from '@/admin/utils';
import { t } from '@/global/t';

const statusColor = {
  active: 'bg-muted text-muted-foreground',
  suspended: 'bg-primary text-primary-foreground',
  removed_fake: 'bg-primary text-primary-foreground',
};

export default function AdminUsersPage() {
  const { docs, loading, error } = useLiveCollection('users', { max: 120 });

  return (
    <>
      <AdminPageHeader
        title={t('Users')}
        subtitle={t('Live list from the users collection (most recent 120).')}
      />
      {error ? <AdminEmptyState error={error} /> : null}
      <div className="flex flex-col gap-4 p-5 rounded-lg bg-card border border-border">
        <div className="grid grid-cols-6 gap-4 px-3 py-2 text-xs text-muted-foreground border-b border-border">
          <span className="col-span-2">{t('User')}</span>
          <span>{t('Role')}</span>
          <span>{t('Status')}</span>
          <span>{t('Joined')}</span>
          <span>{t('Verified')}</span>
        </div>
        {loading ? (
          <p className="text-sm text-muted-foreground px-3 py-4">{t('Loading users…')}</p>
        ) : docs.length === 0 ? (
          <AdminEmptyState message={t('No users found.')} />
        ) : (
          docs.map((doc, i) => {
            const data = doc.data();
            const email = data.email || shortUid(doc.id);
            const role = data.role || '—';
            const status = (data.accountStatus || 'active').toLowerCase();
            const joined = formatRelativeTime(toDate(data.createdAt));
            return (
              <div key={doc.id} className="grid grid-cols-6 gap-4 px-3 py-3 border-b border-border last:border-0 items-center">
                <div className="col-span-2 flex items-center gap-2 min-w-0">
                  <UserAvatar name={email} index={i} className="w-8 h-8 rounded-full shrink-0" />
                  <div className="min-w-0">
                    <p className="text-sm text-foreground font-medium truncate">{email}</p>
                    <p className="text-xs text-muted-foreground truncate">{shortUid(doc.id)}</p>
                  </div>
                </div>
                <span className="text-xs px-2 py-0.5 rounded-md w-fit bg-muted text-muted-foreground capitalize">{role}</span>
                <span className={`text-xs px-2 py-0.5 rounded-md w-fit capitalize ${statusColor[status] || statusColor.active}`}>
                  {status}
                </span>
                <span className="text-xs text-muted-foreground">{joined}</span>
                <span className="text-xs text-foreground">{data.verified ? t('Yes') : t('No')}</span>
              </div>
            );
          })
        )}
      </div>
    </>
  );
}
