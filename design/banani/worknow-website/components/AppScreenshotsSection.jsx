export const displayName = 'App Screenshots Section';
export const shortDescription = 'Visual app showcase section with screenshots';

import Image from '@/global/Image';

import { t } from '@/global/t';
export default function AppScreenshotsSection() {
  return (
    <section className="w-full bg-background py-24 font-body overflow-hidden">
      <div className="max-w-screen-xl mx-auto px-16">
        <div className="flex flex-col items-center gap-3 mb-16 text-center">
          <span className="text-xs text-accent font-body font-medium uppercase tracking-widest">{t('The App')}</span>
          <h2 className="text-5xl font-headings font-bold text-foreground">{t('See It In Action.')}</h2>
          <p className="text-lg text-muted-foreground max-w-lg">{t('Clean, fast, intuitive. A mobile-first experience built for instant decision-making.')}</p>
        </div>
        <div className="flex items-end justify-center gap-6">
          {/* Screen 1 */}
          <div className="w-48 rounded-3xl border border-border overflow-hidden" style={{transform:'rotate(-5deg) translateY(24px)'}}>
            <Image ar="9:16" prompt="dark mobile app screen showing job seeker profile with photo skills and availability toggle" className="w-48" />
          </div>
          {/* Screen 2 - center */}
          <div className="w-56 rounded-3xl border-2 border-primary overflow-hidden" style={{zIndex:2}}>
            <Image ar="9:16" prompt="dark pink mobile app swipe job card with match button showing employer and salary details" className="w-56" />
          </div>
          {/* Screen 3 - center */}
          <div className="w-56 rounded-3xl border-2 border-accent overflow-hidden" style={{zIndex:2}}>
            <Image ar="9:16" prompt="dark mobile app chat screen with match celebration and scheduling messages pink UI" className="w-56" />
          </div>
          {/* Screen 4 */}
          <div className="w-48 rounded-3xl border border-border overflow-hidden" style={{transform:'rotate(5deg) translateY(24px)'}}>
            <Image ar="9:16" prompt="dark mobile app employer dashboard showing candidate profiles with rating stars and filters" className="w-48" />
          </div>
        </div>
      </div>
    </section>
  );
}
