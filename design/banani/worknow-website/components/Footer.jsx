export const displayName = 'Footer';
export const shortDescription = 'Site footer for WorkNow landing page';

import { t } from '@/global/t';
export default function Footer() {
  return (
    <footer className="w-full bg-card border-t border-border py-16 font-body">
      <div className="max-w-screen-xl mx-auto px-16">
        <div className="flex items-start justify-between mb-12">
          <div className="flex flex-col gap-4 max-w-xs">
            <div className="flex items-center gap-2">
              <div className="w-8 h-8 rounded-md bg-primary flex items-center justify-center">
                <span className="text-primary-foreground font-headings font-bold text-sm">{t('W')}</span>
              </div>
              <span className="text-foreground font-headings font-bold text-xl tracking-tight">{t('WorkNow')}</span>
            </div>
            <p className="text-sm text-muted-foreground leading-relaxed">{t('Job hunting and hiring made easy. Swipe, match, and get to work â instantly.')}</p>
            <div className="flex items-center gap-2">
              <span className="w-2 h-2 rounded-full bg-accent" />
              <span className="text-accent text-xs font-body">{t('Available on iOS & Android')}</span>
            </div>
          </div>
          <div className="flex gap-20">
            <div className="flex flex-col gap-3">
              <span className="text-xs font-headings font-bold text-foreground uppercase tracking-widest mb-1">{t('Product')}</span>
              <a className="text-sm text-muted-foreground">{t('Features')}</a>
              <a className="text-sm text-muted-foreground">{t('How It Works')}</a>
              <a className="text-sm text-muted-foreground">{t('FAQ')}</a>
            </div>
            <div className="flex flex-col gap-3">
              <span className="text-xs font-headings font-bold text-foreground uppercase tracking-widest mb-1">{t('Legal')}</span>
              <a className="text-sm text-muted-foreground">{t('Terms & Conditions')}</a>
              <a className="text-sm text-muted-foreground">{t('Privacy Policy')}</a>
            </div>
            <div className="flex flex-col gap-3">
              <span className="text-xs font-headings font-bold text-foreground uppercase tracking-widest mb-1">{t('Contact')}</span>
              <a className="text-sm text-muted-foreground">{t('support@worknow.com')}</a>
            </div>
          </div>
        </div>
        <div className="flex items-center justify-between pt-8 border-t border-border">
          <span className="text-xs text-muted-foreground">{t('Â© 2025 WorkNow. All rights reserved. Governed by the laws of New South Wales, Australia.')}</span>
          <div className="flex items-center gap-2">
            <span className="text-xs text-muted-foreground">{t('Built with â¤ï¸ for faster hiring.')}</span>
          </div>
        </div>
      </div>
    </footer>
  );
}
