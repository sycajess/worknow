export const displayName = 'Admin Stat Card';
export const shortDescription = 'Single stat card for admin dashboard';

import Icon from '@/global/Icon';

import { t } from '@/global/t';
export default function AdminStatCard({ label = t('Total Users'), value = '0', change = '+0%', icon = 'users', accent = false }) {
  return (
    <div className={`flex flex-col gap-3 p-5 rounded-lg bg-card border ${accent ? 'border-primary' : 'border-border'}`}>
      <div className="flex items-center justify-between">
        <span className="text-sm text-muted-foreground font-body">{label}</span>
        <div className={`w-9 h-9 rounded-md flex items-center justify-center ${accent ? 'bg-primary' : 'bg-muted'}`}>
          <Icon i={icon} size={16} />
        </div>
      </div>
      <span className="text-4xl font-headings font-bold text-foreground">{value}</span>
      <span className="text-xs text-accent font-body">{change} {t('vs last month')}</span>
    </div>
  );
}
