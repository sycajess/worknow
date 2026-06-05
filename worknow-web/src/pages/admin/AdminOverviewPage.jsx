import AdminStatCard from '@/components/AdminStatCard';
import AdminLiveChart from '@/components/AdminLiveChart';
import AdminModerationPanel from '@/components/AdminModerationPanel';
import AdminPageHeader from '@/components/AdminPageHeader';
import AdminEmptyState from '@/components/AdminEmptyState';
import { useLiveOverview, useLiveWeeklyChart } from '@/admin/hooks';
import { t } from '@/global/t';

export default function AdminOverviewPage() {
  const { overview, loading, error } = useLiveOverview();
  const matchesChart = useLiveWeeklyChart('matches', 'createdAt');
  const signupsChart = useLiveWeeklyChart('users', 'createdAt');

  return (
    <>
      <AdminPageHeader
        title={t('Dashboard Overview')}
        subtitle={t('Live counts and charts update automatically.')}
      />

      {error ? <AdminEmptyState error={error} /> : null}

      <div className="grid grid-cols-4 gap-4">
        <AdminStatCard
          label={t('Total Users')}
          value={loading ? '…' : String(overview.totalUsers)}
          change="Live"
          icon="users"
          accent
        />
        <AdminStatCard
          label={t('Active Jobs')}
          value={loading ? '…' : String(overview.activeJobs)}
          change="Live"
          icon="briefcase"
        />
        <AdminStatCard
          label={t('Total Matches')}
          value={loading ? '…' : String(overview.totalMatches)}
          change="Live"
          icon="heart"
        />
        <AdminStatCard
          label={t('Open Flags')}
          value={loading ? '…' : String(overview.reportsOpen)}
          change="Live"
          icon="shield-alert"
        />
      </div>

      <div className="grid grid-cols-2 gap-4">
        <AdminLiveChart
          label={t('Matches This Week')}
          data={matchesChart.data}
          loading={matchesChart.loading}
          total={matchesChart.total}
          caption={t('New matches per day over the last week. Updates in real time as people match in the app.')}
        />
        <AdminLiveChart
          label={t('New Signups This Week')}
          data={signupsChart.data}
          loading={signupsChart.loading}
          total={signupsChart.total}
          caption={t(
            'Buckets new user documents from the users collection over the last seven days. Useful for spotting signup spikes after marketing pushes.',
          )}
        />
      </div>

      <AdminModerationPanel live />
    </>
  );
}
