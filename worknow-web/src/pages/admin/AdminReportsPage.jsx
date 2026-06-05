import AdminLiveChart from '@/components/AdminLiveChart';

import AdminPageHeader from '@/components/AdminPageHeader';

import AdminStatCard from '@/components/AdminStatCard';

import AdminEmptyState from '@/components/AdminEmptyState';

import {

  useAnalyticsEventsChart,

  useLiveCollection,

  useLiveWeeklyChart,

} from '@/admin/hooks';

import { t } from '@/global/t';



export default function AdminReportsPage() {

  const matchesChart = useLiveWeeklyChart('matches', 'createdAt', 500);

  const signupsChart = useLiveWeeklyChart('users', 'createdAt', 500);

  const eventsChart = useAnalyticsEventsChart(400);

  const shifts = useLiveCollection('shift_logs', { orderField: 'updatedAt', max: 300 });

  const completed = shifts.docs.filter((d) => d.data().shiftStatus === 'completed').length;

  const paid = shifts.docs.filter((d) => d.data().paymentStatus === 'paid').length;



  return (

    <>

      <AdminPageHeader

        title={t('Reports & Analytics')}

        subtitle={t('Activity and trends update in real time.')}

      />



      {(matchesChart.error || signupsChart.error || eventsChart.error) && (

        <AdminEmptyState error={matchesChart.error || signupsChart.error || eventsChart.error} />

      )}



      <div className="grid grid-cols-3 gap-4">

        <AdminStatCard label={t('Completed shifts')} value={String(completed)} change="Live" icon="briefcase" />

        <AdminStatCard label={t('Paid shifts')} value={String(paid)} change="Live" icon="credit-card" />

        <AdminStatCard label={t('App events (snapshot)')} value={String(eventsChart.total)} change="Live" icon="bar-chart-2" />

      </div>



      <div className="grid grid-cols-2 gap-4">

        <AdminLiveChart

          label={t('Matches — last 7 days')}

          data={matchesChart.data}

          loading={matchesChart.loading}

          total={matchesChart.total}

          caption={t('Daily match volume. Updates automatically when new matches are created.')}

        />

        <AdminLiveChart

          label={t('Signups — last 7 days')}

          data={signupsChart.data}

          loading={signupsChart.loading}

          total={signupsChart.total}

          caption={t('New worker and employer registrations over the last week.')}

        />

        <AdminLiveChart

          label={t('In-app events — last 7 days')}

          data={eventsChart.data}

          loading={eventsChart.loading}

          total={eventsChart.total}

          caption={t('Swipes, chat opens, shifts completed, and other in-app activity.')}

        />

      </div>

    </>

  );

}

