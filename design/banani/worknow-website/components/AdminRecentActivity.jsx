export const displayName = 'Admin Recent Activity';
export const shortDescription = 'Recent activity / event feed for admin dashboard';

import Icon from '@/global/Icon';

const activities = [
  { icon: 'heart', color: 'text-primary', text: t('New match between Sarah K. and Brew & Co.'), time: t('2 min ago') },
  { icon: 'user-plus', color: 'text-accent', text: t('New worker registered: James Okafor'), time: t('5 min ago') },
  { icon: 'briefcase', color: 'text-pink-light', text: t('New job posted: Barista â Melbourne CBD'), time: t('12 min ago') },
  { icon: 'flag', color: 'text-primary', text: t('Content reported: Suspicious employer profile'), time: t('28 min ago') },
  { icon: 'star', color: 'text-accent', text: t('New review: 5â from Employer â Worker'), time: t('1 hr ago') },
  { icon: 'user-plus', color: 'text-accent', text: t('New employer registered: Mango Hospitality'), time: t('1 hr ago') },
  { icon: 'message-circle', color: 'text-muted-foreground', text: t('Chat initiated: match #2847'), time: t('2 hrs ago') },
];

import { t } from '@/global/t';
export default function AdminRecentActivity() {
  return (
    <div className="flex flex-col gap-3 p-5 rounded-lg bg-card border border-border">
      <span className="text-sm font-headings font-bold text-foreground">{t('Recent Activity')}</span>
      <div className="flex flex-col gap-1">
        {activities.map((a, i) => (
          <div key={i} className="flex items-center gap-3 py-2.5 border-b border-border last:border-0">
            <div className="w-8 h-8 rounded-md bg-muted flex items-center justify-center flex-shrink-0">
              <span className={a.color}><Icon i={a.icon} size={14} /></span>
            </div>
            <span className="text-sm text-foreground font-body flex-1">{a.text}</span>
            <span className="text-xs text-muted-foreground font-body flex-shrink-0">{a.time}</span>
          </div>
        ))}
      </div>
    </div>
  );
}
