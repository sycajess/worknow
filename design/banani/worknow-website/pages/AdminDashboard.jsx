export const displayName = 'Admin Dashboard Overview';
export const screenSize = 'desktop';

import AdminSidebar from '@/components/AdminSidebar';
import AdminStatCard from '@/components/AdminStatCard';
import AdminChartBar from '@/components/AdminChartBar';
import AdminRecentActivity from '@/components/AdminRecentActivity';
import AdminUsersTable from '@/components/AdminUsersTable';
import AdminJobsTable from '@/components/AdminJobsTable';
import AdminModerationPanel from '@/components/AdminModerationPanel';
import Icon from '@/global/Icon';

const weeklyMatches = [
  { day: 'M', value: 18 },
  { day: 'T', value: 32 },
  { day: 'W', value: 27 },
  { day: 'T', value: 41 },
  { day: 'F', value: 55 },
  { day: 'S', value: 38 },
  { day: 'S', value: 62 },
];
const weeklySignups = [
  { day: 'M', value: 12 },
  { day: 'T', value: 20 },
  { day: 'W', value: 15 },
  { day: 'T', value: 29 },
  { day: 'F', value: 35 },
  { day: 'S', value: 22 },
  { day: 'S', value: 44 },
];

import { t } from '@/global/t';
export default function AdminDashboard() {
  return (
    <div className="flex bg-background font-body min-h-full">
      <AdminSidebar active="overview" />

      {/* Main Content */}
      <div className="flex-1 flex flex-col">
        {/* Top bar */}
        <div className="flex items-center justify-between px-8 py-4 border-b border-border bg-card">
          <div>
            <h1 className="text-xl font-headings font-bold text-foreground">{t('Dashboard Overview')}</h1>
            <p className="text-xs text-muted-foreground font-body">{t('Monday, 16 June 2025')}</p>
          </div>
          <div className="flex items-center gap-3">
            <div className="flex items-center gap-2 px-3 py-2 rounded-md bg-input border border-border text-sm text-muted-foreground font-body">
              <Icon i="search" size={14} />
              <span>{t('Search...')}</span>
            </div>
            <button className="relative w-9 h-9 rounded-md bg-muted flex items-center justify-center">
              <Icon i="bell" size={16} />
              <span className="absolute top-1.5 right-1.5 w-2 h-2 rounded-full bg-primary" />
            </button>
          </div>
        </div>

        {/* Body */}
        <div className="flex-1 px-8 py-7 flex flex-col gap-6 overflow-hidden bg-background">

          {/* Stats row */}
          <div className="grid grid-cols-4 gap-4">
            <AdminStatCard label={t('Total Users')} value="2,847" change="+14%" icon="users" accent={true} />
            <AdminStatCard label={t('Active Jobs')} value="312" change="+8%" icon="briefcase" />
            <AdminStatCard label={t('Total Matches')} value="1,094" change="+22%" icon="heart" />
            <AdminStatCard label={t('Open Flags')} value="4" change="-3%" icon="shield-alert" />
          </div>

          {/* Charts row */}
          <div className="grid grid-cols-2 gap-4">
            <AdminChartBar data={weeklyMatches} label={t('Matches This Week')} />
            <AdminChartBar data={weeklySignups} label={t('New Signups This Week')} />
          </div>

          {/* Activity + Moderation */}
          <div className="grid grid-cols-2 gap-4">
            <AdminRecentActivity />
            <AdminModerationPanel />
          </div>

          {/* Users Table */}
          <AdminUsersTable />

          {/* Jobs Table */}
          <AdminJobsTable />

        </div>
      </div>
    </div>
  );
}
