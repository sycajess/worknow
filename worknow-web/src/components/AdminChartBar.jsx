export const displayName = 'Admin Chart Bar';
export const shortDescription = 'Simple CSS bar chart for admin dashboard';

import { t } from '@/global/t';
export default function AdminChartBar({ data = [], label = t('Activity') }) {
  const max = Math.max(...data.map(d => d.value), 1);
  return (
    <div className="flex flex-col gap-4 p-5 rounded-lg bg-card border border-border">
      <span className="text-sm font-headings font-bold text-foreground">{label}</span>
      <div className="flex items-end gap-2 h-28">
        {data.map((d, i) => (
          <div key={i} className="flex flex-col items-center gap-1 flex-1">
            <div
              className="w-full rounded-sm bg-primary"
              style={{ height: `${Math.round((d.value / max) * 100)}%`, minHeight: '4px', opacity: i === data.length - 1 ? 1 : 0.5 }}
            />
            <span className="text-xs text-muted-foreground font-body">{d.day}</span>
          </div>
        ))}
      </div>
    </div>
  );
}
