export const displayName = 'Stats Bar';
export const shortDescription = 'Key stats strip for WorkNow';

import { t } from '@/global/t';
export default function StatsBar() {
  const stats = [
    { value: t('< 5 min'), label: t('Profile Setup') },
    { value: t('< 10 swipes'), label: t('To a Match') },
    { value: t('< 10 min'), label: t('Shift Coordinated') },
    { value: t('48 hrs'), label: t('Priority Visibility') },
  ];
  return (
    <div className="w-full bg-muted border-y border-border py-10 font-body">
      <div className="max-w-screen-xl mx-auto px-16 flex items-center justify-between">
        {stats.map((s, i) => (
          <div key={i} className="flex flex-col items-center gap-1">
            <span className="text-4xl font-headings font-bold text-primary">{s.value}</span>
            <span className="text-sm text-muted-foreground">{s.label}</span>
          </div>
        ))}
      </div>
    </div>
  );
}
