export const displayName = 'Download CTA Section';
export const shortDescription = 'Bold download call-to-action section';

import { t } from '@/global/t';
export default function DownloadCTASection() {
  return (
    <section className="w-full bg-background py-24 font-body">
      <div className="max-w-screen-xl mx-auto px-16 flex flex-col items-center text-center gap-8">
        <div className="relative">
          <div className="absolute inset-0 bg-pink-glow blur-3xl rounded-full" />
          <h2 className="relative text-6xl font-headings font-bold text-foreground leading-tight">
            {t('Your Next Job is')} <span className="text-primary">{t('One Swipe')}</span> {t('Away.')}
          </h2>
        </div>
        <p className="text-lg text-muted-foreground max-w-xl">{t('Join thousands of workers and employers already moving faster with WorkNow. Download the app today.')}</p>
        <div className="flex items-center gap-5">
          <button className="flex items-center gap-3 px-7 py-4 bg-foreground rounded-lg">
            <svg width="26" height="26" viewBox="0 0 24 24" fill="none"><path d="M18.71 19.5c-.83 1.24-1.71 2.45-3.05 2.47-1.34.03-1.77-.79-3.29-.79-1.53 0-2 .77-3.27.82-1.31.05-2.3-1.32-3.14-2.53C4.25 17 2.94 12.45 4.7 9.39c.87-1.52 2.43-2.48 4.12-2.51 1.28-.02 2.5.87 3.29.87.78 0 2.26-1.07 3.8-.91.65.03 2.47.26 3.64 1.98-.09.06-2.17 1.28-2.15 3.81.03 3.02 2.65 4.03 2.68 4.04-.03.07-.42 1.44-1.38 2.83M13 3.5c.73-.83 1.94-1.46 2.94-1.5.13 1.17-.34 2.35-1.04 3.19-.69.85-1.83 1.51-2.95 1.42-.15-1.15.41-2.35 1.05-3.11z" fill="#0c0c0e"/></svg>
            <div className="flex flex-col items-start">
              <span className="text-background text-xs font-body leading-none">{t('Download on the')}</span>
              <span className="text-background text-lg font-headings font-bold leading-tight">{t('App Store')}</span>
            </div>
          </button>
          <button className="flex items-center gap-3 px-7 py-4 bg-foreground rounded-lg">
            <svg width="26" height="26" viewBox="0 0 24 24" fill="none"><path d="M3.18 23.76c.3.17.65.19.97.07l11.5-6.63-2.5-2.5-9.97 9.06zM.44 1.34A1.45 1.45 0 0 0 0 2.36v19.28c0 .38.14.74.44 1.02l.05.05 10.8-10.8v-.25L.49 1.29l-.05.05zM22.09 10.27l-2.72-1.57-3.06 3.06 3.06 3.06 2.74-1.58c.78-.45.78-1.52-.02-1.97zM3.18.24l11.5 6.63-2.5 2.5L2.21.3c.32-.12.67-.1.97-.06z" fill="#0c0c0e"/></svg>
            <div className="flex flex-col items-start">
              <span className="text-background text-xs font-body leading-none">{t('Get it on')}</span>
              <span className="text-background text-lg font-headings font-bold leading-tight">{t('Google Play')}</span>
            </div>
          </button>
        </div>
        <p className="text-xs text-muted-foreground font-body">{t('Available for iOS and Android. Download links activate on launch.')}</p>
      </div>
    </section>
  );
}
