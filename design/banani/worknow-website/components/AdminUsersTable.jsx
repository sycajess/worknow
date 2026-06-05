export const displayName = 'Admin Users Table';
export const shortDescription = 'User list table for admin dashboard';

import Icon from '@/global/Icon';
import UserAvatar from '@/global/UserAvatar';

const users = [
  { name: 'Sarah Kowalski', email: 'sarah.k@email.com', role: 'Worker', status: 'Active', joined: '12 Jun 2025', matches: 4, gender: 'female', heritage: 'European', age: '25-35', idx: 0 },
  { name: 'James Okafor', email: 'james.o@email.com', role: 'Worker', status: 'Active', joined: '11 Jun 2025', matches: 2, gender: 'male', heritage: 'African', age: '18-25', idx: 1 },
  { name: 'Mei Lin', email: 'mei.lin@email.com', role: 'Worker', status: 'Ready Now', joined: '10 Jun 2025', matches: 7, gender: 'female', heritage: 'East Asian', age: '25-35', idx: 2 },
  { name: 'Brew & Co.', email: 'hr@brewco.com.au', role: 'Employer', status: 'Active', joined: '9 Jun 2025', matches: 12, gender: 'male', heritage: 'European', age: '35-50', idx: 3 },
  { name: 'Mango Hospitality', email: 'jobs@mangohospitality.com', role: 'Employer', status: 'Active', joined: '8 Jun 2025', matches: 5, gender: 'male', heritage: 'South Asian', age: '35-50', idx: 4 },
  { name: 'Tom Richards', email: 'tom.r@email.com', role: 'Worker', status: 'Suspended', joined: '5 Jun 2025', matches: 0, gender: 'male', heritage: 'North American', age: '18-25', idx: 5 },
];

const statusColor = {
  Active: 'bg-muted text-muted-foreground',
  'Ready Now': 'bg-accent text-accent-foreground',
  Suspended: 'bg-primary text-primary-foreground',
};

import { t } from '@/global/t';
export default function AdminUsersTable() {
  return (
    <div className="flex flex-col gap-4 p-5 rounded-lg bg-card border border-border">
      <div className="flex items-center justify-between">
        <span className="text-sm font-headings font-bold text-foreground">{t('All Users')}</span>
        <div className="flex items-center gap-2">
          <div className="flex items-center gap-2 px-3 py-1.5 rounded-md bg-input border border-border text-sm text-muted-foreground font-body">
            <Icon i="search" size={13} />
            <span>{t('Search users...')}</span>
          </div>
          <button className="px-3 py-1.5 rounded-md bg-primary text-primary-foreground text-xs font-body font-medium">{t('Export')}</button>
        </div>
      </div>
      <div className="flex flex-col">
        <div className="grid grid-cols-6 gap-4 px-3 py-2 text-xs text-muted-foreground font-body border-b border-border">
          <span className="col-span-2">{t('User')}</span>
          <span>{t('Role')}</span>
          <span>{t('Status')}</span>
          <span>{t('Joined')}</span>
          <span>{t('Matches')}</span>
        </div>
        {users.map((u, i) => (
          <div key={i} className="grid grid-cols-6 gap-4 px-3 py-3 border-b border-border last:border-0 items-center">
            <div className="col-span-2 flex items-center gap-2">
              <UserAvatar gender={u.gender} ageGroup={u.age} heritage={u.heritage} index={u.idx} className="w-8 h-8 rounded-full" />
              <div>
                <p className="text-sm text-foreground font-body font-medium">{u.name}</p>
                <p className="text-xs text-muted-foreground font-body">{u.email}</p>
              </div>
            </div>
            <span className={`text-xs font-body px-2 py-0.5 rounded-md w-fit ${u.role === 'Employer' ? 'bg-secondary text-accent' : 'bg-muted text-muted-foreground'}`}>{u.role}</span>
            <span className={`text-xs font-body px-2 py-0.5 rounded-md w-fit ${statusColor[u.status]}`}>{u.status}</span>
            <span className="text-xs text-muted-foreground font-body">{u.joined}</span>
            <span className="text-sm text-foreground font-body font-medium">{u.matches}</span>
          </div>
        ))}
      </div>
    </div>
  );
}
