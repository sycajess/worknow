export const displayName = 'Hero Section';
export const shortDescription = 'Landing page hero with headline, CTA, and phone mockup';

import Image from '@/global/Image';

import { t } from '@/global/t';
export default function HeroSection() {
  return (
    <section className="relative w-full overflow-hidden bg-background">
      {/* Background glows */}
      <div className="absolute top-0 left-1/4 w-96 h-96 rounded-full bg-pink-glow blur-3xl pointer-events-none" />
      <div className="absolute top-24 right-1/4 w-80 h-80 rounded-full bg-cyan-glow blur-3xl pointer-events-none" />

      <div className="relative flex items-center justify-between px-16 pt-24 pb-0 max-w-screen-xl mx-auto">
        {/* Left: Text */}
        <div className="flex flex-col gap-6 max-w-xl">
          <div className="inline-flex items-center gap-2 px-3 py-1 rounded-xl bg-muted border border-border w-fit">
            <span className="w-2 h-2 rounded-full bg-accent" />
            <span className="text-accent text-xs font-body font-medium">{t('Now live on iOS & Android')}</span>
          </div>
          <h1 className="text-6xl font-headings font-bold text-foreground leading-tight">
            {t('Job Hunting &')}<br />
            <span className="text-primary">{t('Hiring')}</span>{t(' Made Easy')}
          </h1>
          <p className="text-lg text-muted-foreground font-body leading-relaxed">
            {t('Swipe. Match. Work. WorkNow connects job seekers and employers instantly â no cover letters, no waiting, no friction.')}
          </p>
          <div className="flex items-center gap-2 mt-2">
            <span className="text-3xl font-headings font-bold text-accent">{t('Swipe')}</span>
            <span className="text-muted-foreground text-2xl">â</span>
            <span className="text-3xl font-headings font-bold text-pink-light">{t('Match')}</span>
            <span className="text-muted-foreground text-2xl">â</span>
            <span className="text-3xl font-headings font-bold text-foreground">{t('Work')}</span>
          </div>
          <div className="flex items-center gap-4 mt-4">
            {/* App Store */}
            <button className="flex items-center gap-3 px-5 py-3 bg-foreground rounded-lg">
              <svg width="22" height="22" viewBox="0 0 24 24" fill="none"><path d="M18.71 19.5c-.83 1.24-1.71 2.45-3.05 2.47-1.34.03-1.77-.79-3.29-.79-1.53 0-2 .77-3.27.82-1.31.05-2.3-1.32-3.14-2.53C4.25 17 2.94 12.45 4.7 9.39c.87-1.52 2.43-2.48 4.12-2.51 1.28-.02 2.5.87 3.29.87.78 0 2.26-1.07 3.8-.91.65.03 2.47.26 3.64 1.98-.09.06-2.17 1.28-2.15 3.81.03 3.02 2.65 4.03 2.68 4.04-.03.07-.42 1.44-1.38 2.83M13 3.5c.73-.83 1.94-1.46 2.94-1.5.13 1.17-.34 2.35-1.04 3.19-.69.85-1.83 1.51-2.95 1.42-.15-1.15.41-2.35 1.05-3.11z" fill="#0c0c0e"/></svg>
              <div className="flex flex-col items-start">
                <span className="text-background text-xs font-body leading-none">{t('Download on the')}</span>
                <span className="text-background text-base font-headings font-bold leading-tight">{t('App Store')}</span>
              </div>
            </button>
            {/* Google Play */}
            <button className="flex items-center gap-3 px-5 py-3 bg-foreground rounded-lg">
              <svg width="22" height="22" viewBox="0 0 24 24" fill="none"><path d="M3.18 23.76c.3.17.65.19.97.07l11.5-6.63-2.5-2.5-9.97 9.06zM.44 1.34A1.45 1.45 0 0 0 0 2.36v19.28c0 .38.14.74.44 1.02l.05.05 10.8-10.8v-.25L.49 1.29l-.05.05zM22.09 10.27l-2.72-1.57-3.06 3.06 3.06 3.06 2.74-1.58c.78-.45.78-1.52-.02-1.97zM3.18.24l11.5 6.63-2.5 2.5L2.21.3c.32-.12.67-.1.97-.06z" fill="#0c0c0e"/></svg>
              <div className="flex flex-col items-start">
                <span className="text-background text-xs font-body leading-none">{t('Get it on')}</span>
                <span className="text-background text-base font-headings font-bold leading-tight">{t('Google Play')}</span>
              </div>
            </button>
          </div>
          <p className="text-xs text-muted-foreground font-body mt-1">{t('Links activate once the app is live on stores.')}</p>
        </div>

        {/* Right: Phone mockups */}
        <div className="relative flex items-end gap-4 flex-shrink-0 h-[580px]">
          {/* Back phone */}
          <div className="absolute right-32 bottom-0 w-52 rounded-3xl border-2 border-border overflow-hidden opacity-60" style={{transform:'rotate(-8deg) translateY(30px)'}}>
            <Image ar="9:16" prompt="mobile app swipe job card dark UI with pay and role info" className="w-52" />
          </div>
          {/* Front phone */}
          <div className="relative w-60 rounded-3xl border-2 border-primary overflow-hidden" style={{zIndex:2}}>
            <Image ar="9:16" prompt="mobile job matching app swipe interface dark pink UI showing worker profile card with name role and salary" className="w-60" />
          </div>
          {/* Floating badge: match */}
          <div className="absolute top-16 right-8 flex items-center gap-2 px-4 py-2 rounded-xl bg-card border border-border" style={{zIndex:3}}>
            <span className="text-lg">ð</span>
            <div>
              <p className="text-xs text-muted-foreground font-body">{t("It's a Match!")}</p>
              <p className="text-sm text-foreground font-body font-medium">{t('Chat unlocked')}</p>
            </div>
          </div>
          {/* Floating badge: ready */}
          <div className="absolute bottom-32 left-0 flex items-center gap-2 px-4 py-2 rounded-xl bg-card border border-accent" style={{zIndex:3}}>
            <span className="w-2 h-2 rounded-full bg-accent" />
            <span className="text-accent text-xs font-body font-medium">{t('Ready to Work Now')}</span>
          </div>
        </div>
      </div>
    </section>
  );
}
