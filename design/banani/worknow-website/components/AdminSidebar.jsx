export const displayName = 'Admin Sidebar';
export const shortDescription = 'Sidebar navigation for WorkNow admin dashboard';

import Icon from '@/global/Icon';

import { t } from '@/global/t';
export default function AdminSidebar({ active = 'overview' }) {
  const navItems = [
    { id: 'overview', label: t('Overview'), icon: 'layout-dashboard' },
    { id: 'users', label: t('Users'), icon: 'users' },
    { id: 'jobs', label: t('Job Listings'), icon: 'briefcase' },
    { id: 'matches', label: t('Matches'), icon: 'heart' },
    { id: 'chat', label: t('Messages'), icon: 'message-circle' },
    { id: 'reviews', label: t('Reviews'), icon: 'star' },
    { id: 'moderation', label: t('Moderation'), icon: 'shield-alert' },
    { id: 'payments', label: t('Payments'), icon: 'credit-card' },
    { id: 'reports', label: t('Reports'), icon: 'bar-chart-2' },
    { id: 'settings', label: t('Settings'), icon: 'settings' },
  ];
  return (
    <aside className="flex flex-col w-60 bg-card border-r border-border min-h-full flex-shrink-0">
      {/* Logo */}
      <div className="flex items-center gap-2 px-6 py-5 border-b border-border">
        <div className="w-8 h-8 rounded-md bg-primary flex items-center justify-center">
          <span className="text-primary-foreground font-headings font-bold text-sm">{t('W')}</span>
        </div>
        <div className="flex flex-col">
          <span className="text-foreground font-headings font-bold text-base leading-tight">{t('WorkNow')}</span>
          <span className="text-muted-foreground text-xs font-body">{t('Admin Panel')}</span>
        </div>
      </div>
      {/* Nav */}
      <nav className="flex flex-col gap-1 px-3 py-4 flex-1">
        {navItems.map((item) => (
          <a key={item.id} className={`flex items-center gap-3 px-3 py-2.5 rounded-md text-sm font-body font-medium ${item.id === active ? 'bg-primary text-primary-foreground' : 'text-muted-foreground'}`}>
            <Icon i={item.icon} size={16} />
            {item.label}
          </a>
        ))}
      </nav>
      {/* Admin user */}
      <div className="flex items-center gap-3 px-5 py-4 border-t border-border">
        <div className="w-8 h-8 rounded-full bg-muted flex items-center justify-center">
          <Icon i="user" size={16} />
        </div>
        <div className="flex flex-col">
          <span className="text-foreground text-xs font-body font-medium">{t('Admin User')}</span>
          <span className="text-muted-foreground text-xs font-body">{t('admin@worknow.com')}</span>
        </div>
        <a className="ml-auto text-muted-foreground"><Icon i="log-out" size={14} /></a>
      </div>
    </aside>
  );
}
