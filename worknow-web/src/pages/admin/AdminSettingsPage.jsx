import AdminPageHeader from '@/components/AdminPageHeader';

import { useAdminAuth } from '@/admin/AdminAuthContext';

import { t } from '@/global/t';



export default function AdminSettingsPage() {

  const { user, signOut } = useAdminAuth();



  return (

    <>

      <AdminPageHeader

        title={t('Settings')}

        subtitle={t('Your admin account.')}

      />

      <div className="max-w-md">

        <div className="p-5 rounded-lg bg-card border border-border flex flex-col gap-3">

          <span className="text-sm font-headings font-bold text-foreground">{t('Signed in')}</span>

          <p className="text-sm text-muted-foreground">{user?.email}</p>

          <button

            type="button"

            onClick={() => signOut()}

            className="self-start px-3 py-2 rounded-md border border-border text-xs text-muted-foreground hover:text-foreground"

          >

            {t('Sign out')}

          </button>

        </div>

      </div>

    </>

  );

}

