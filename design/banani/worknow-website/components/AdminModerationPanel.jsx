export const displayName = 'Admin Moderation Panel';
export const shortDescription = 'Reported content and moderation queue for admin';

import Icon from '@/global/Icon';

const flags = [
  { type: 'Profile', user: 'EmployerXYZ', reason: 'Suspected fake listing', severity: 'High', reported: '30 min ago' },
  { type: 'Message', user: 'worker_88', reason: 'Inappropriate language in chat', severity: 'Medium', reported: '2 hrs ago' },
  { type: 'Job Post', user: 'QuickHire Co.', reason: 'Below minimum wage listing', severity: 'High', reported: '3 hrs ago' },
  { type: 'Profile', user: 'tuser_221', reason: 'Duplicate / bot account suspected', severity: 'Low', reported: '5 hrs ago' },
];

const severityColor = { High: 'text-primary', Medium: 'text-pink-light', Low: 'text-muted-foreground' };

import { t } from '@/global/t';
export default function AdminModerationPanel() {
  return (
    <div className="flex flex-col gap-4 p-5 rounded-lg bg-card border border-border">
      <div className="flex items-center justify-between">
        <span className="text-sm font-headings font-bold text-foreground">{t('Moderation Queue')}</span>
        <span className="text-xs text-primary font-body font-medium px-2 py-0.5 rounded-md bg-muted">{t('4 open flags')}</span>
      </div>
      <div className="flex flex-col gap-3">
        {flags.map((f, i) => (
          <div key={i} className="flex items-center gap-4 p-3 rounded-md bg-muted border border-border">
            <div className="w-9 h-9 rounded-md bg-card flex items-center justify-center flex-shrink-0">
              <Icon i="flag" size={15} />
            </div>
            <div className="flex-1">
              <div className="flex items-center gap-2">
                <span className="text-sm text-foreground font-body font-medium">{f.user}</span>
                <span className="text-xs text-muted-foreground font-body px-1.5 py-0.5 rounded bg-card border border-border">{f.type}</span>
                <span className={`text-xs font-body font-medium ml-auto ${severityColor[f.severity]}`}>{f.severity}</span>
              </div>
              <p className="text-xs text-muted-foreground font-body">{f.reason}</p>
            </div>
            <div className="flex flex-col items-end gap-2 flex-shrink-0">
              <span className="text-xs text-muted-foreground font-body">{f.reported}</span>
              <div className="flex gap-2">
                <button className="px-2 py-1 rounded text-xs bg-primary text-primary-foreground font-body">{t('Review')}</button>
                <button className="px-2 py-1 rounded text-xs border border-border text-muted-foreground font-body">{t('Dismiss')}</button>
              </div>
            </div>
          </div>
        ))}
      </div>
    </div>
  );
}
