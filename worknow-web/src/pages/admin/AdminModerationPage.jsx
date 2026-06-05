import AdminModerationPanel from '@/components/AdminModerationPanel';
import AdminPageHeader from '@/components/AdminPageHeader';
import { t } from '@/global/t';

export default function AdminModerationPage() {
  return (
    <>
      <AdminPageHeader
        title={t('Moderation')}
        subtitle={t('Open reports from moderation_reports, updated live.')}
      />
      <AdminModerationPanel live full />
    </>
  );
}
