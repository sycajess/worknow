import { NavLink } from 'react-router-dom';
import Icon from '@/global/Icon';
import { t } from '@/global/t';

const navItems = [
  { id: 'overview', path: '/admin', label: t('Overview'), icon: 'layout-dashboard', end: true },
  { id: 'users', path: '/admin/users', label: t('Users'), icon: 'users' },
  { id: 'jobs', path: '/admin/jobs', label: t('Job Listings'), icon: 'briefcase' },
  { id: 'matches', path: '/admin/matches', label: t('Matches'), icon: 'heart' },
  { id: 'chat', path: '/admin/messages', label: t('Messages'), icon: 'message-circle' },
  { id: 'reviews', path: '/admin/reviews', label: t('Reviews'), icon: 'star' },
  { id: 'moderation', path: '/admin/moderation', label: t('Moderation'), icon: 'shield-alert' },
  { id: 'payments', path: '/admin/payments', label: t('Payments'), icon: 'credit-card' },
  { id: 'reports', path: '/admin/reports', label: t('Reports'), icon: 'bar-chart-2' },
  { id: 'settings', path: '/admin/settings', label: t('Settings'), icon: 'settings' },
];

export default function AdminSidebar() {
  return (
    <aside className="flex flex-col w-60 bg-card border-r border-border min-h-full flex-shrink-0">
      <div className="flex items-center gap-2 px-6 py-5 border-b border-border">
        <div className="w-8 h-8 rounded-md bg-primary flex items-center justify-center">
          <span className="text-primary-foreground font-headings font-bold text-sm">W</span>
        </div>
        <div className="flex flex-col">
          <span className="text-foreground font-headings font-bold text-base leading-tight">{t('WorkNow')}</span>
          <span className="text-muted-foreground text-xs font-body">{t('Admin Panel')}</span>
        </div>
      </div>
      <nav className="flex flex-col gap-1 px-3 py-4 flex-1 overflow-y-auto">
        {navItems.map((item) => (
          <NavLink
            key={item.id}
            to={item.path}
            end={item.end}
            className={({ isActive }) =>
              `flex items-center gap-3 px-3 py-2.5 rounded-md text-sm font-body font-medium ${
                isActive ? 'bg-primary text-primary-foreground' : 'text-muted-foreground hover:text-foreground'
              }`
            }
          >
            <Icon i={item.icon} size={16} />
            {item.label}
          </NavLink>
        ))}
      </nav>
    </aside>
  );
}
