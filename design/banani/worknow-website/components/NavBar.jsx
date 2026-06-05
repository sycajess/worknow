export const displayName = 'Nav Bar';
export const shortDescription = 'Top navigation bar for WorkNow landing page';

import { t } from '@/global/t';
export default function NavBar() {
  return (
    <nav className="w-full flex items-center justify-between px-16 py-5 border-b border-border bg-background font-body">
      <div className="flex items-center gap-2">
        <div className="w-8 h-8 rounded-md bg-primary flex items-center justify-center">
          <span className="text-primary-foreground font-headings font-bold text-sm">W</span>
        </div>
        <span className="text-foreground font-headings font-bold text-xl tracking-tight">{t('WorkNow')}</span>
      </div>
      <div className="flex items-center gap-8 text-sm text-muted-foreground font-body">
        <a className="text-muted-foreground">{t('Features')}</a>
        <a className="text-muted-foreground">{t('How It Works')}</a>
        <a className="text-muted-foreground">{t('FAQ')}</a>
        <a className="text-muted-foreground">{t('Contact')}</a>
      </div>
      <div className="flex items-center gap-3">
        <button className="px-5 py-2 rounded-md border border-border text-foreground text-sm font-body font-medium">{t('Log In')}</button>
        <button className="px-5 py-2 rounded-md bg-primary text-primary-foreground text-sm font-body font-medium">{t('Download App')}</button>
      </div>
    </nav>
  );
}
