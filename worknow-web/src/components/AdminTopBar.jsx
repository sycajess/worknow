import Icon from '@/global/Icon';
import { t } from '@/global/t';
import { useAdminAuth } from '@/admin/AdminAuthContext';

export default function AdminTopBar() {
  const { user, signOut } = useAdminAuth();

  return (
    <div className="flex items-center justify-between px-8 py-4 border-b border-border bg-card">
      <div>
        <h1 className="text-xl font-headings font-bold text-foreground">{t('Admin Panel')}</h1>
      </div>
      <div className="flex items-center gap-3">
        <span className="text-xs text-muted-foreground hidden md:inline">{user?.email}</span>
        <button
          type="button"
          onClick={() => signOut()}
          className="px-3 py-2 rounded-md border border-border text-xs text-muted-foreground hover:text-foreground"
        >
          {t('Sign out')}
        </button>
        <button type="button" className="relative w-9 h-9 rounded-md bg-muted flex items-center justify-center">
          <Icon i="bell" size={16} />
        </button>
      </div>
    </div>
  );
}
