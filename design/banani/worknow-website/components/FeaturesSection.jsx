export const displayName = 'Features Section';
export const shortDescription = 'Grid of app features for WorkNow landing page';

import FeatureCard from '@/components/FeatureCard';

import { t } from '@/global/t';
export default function FeaturesSection() {
  return (
    <section className="w-full bg-background py-24 font-body">
      <div className="max-w-screen-xl mx-auto px-16">
        <div className="flex flex-col items-center gap-3 mb-16 text-center">
          <span className="text-xs text-accent font-body font-medium uppercase tracking-widest">{t('Why WorkNow')}</span>
          <h2 className="text-5xl font-headings font-bold text-foreground">{t('Built for Speed.')}</h2>
          <p className="text-lg text-muted-foreground max-w-lg">{t('Everything you need to hire or get hired â without the friction of traditional job boards.')}</p>
        </div>
        <div className="grid grid-cols-3 gap-6">
          <FeatureCard
            icon="zap"
            title={t('Swipe to Match')}
            description={t('Tinder-style swipe cards highlighting pay, role, and distance. A Match is created only when both sides show interest â no wasted time.')}
            accent={true}
          />
          <FeatureCard
            icon="message-circle"
            title={t('Real-Time Chat')}
            description={t('Instant messaging unlocked after a confirmed match. Schedule interviews or trial shifts directly in the chat â fast, direct, no back-and-forth.')}
          />
          <FeatureCard
            icon="map-pin"
            title={t('Geolocation Filters')}
            description={t('Radius-based job and candidate discovery. Filter by role, pay, skills, availability, and visa status to find exactly who you need.')}
          />
          <FeatureCard
            icon="toggle-right"
            title={t('Ready to Work Now')}
            description={t('Workers can toggle "Ready to Work Now" for 48-hour priority visibility â letting employers know you\'re available immediately.')}
          />
          <FeatureCard
            icon="star"
            title={t('Two-Way Ratings')}
            description={t('A 1â5 star review system for both workers and employers after every shift. Build trust and accountability on both sides.')}
          />
          <FeatureCard
            icon="video"
            title={t('Built-in Video Calls')}
            description={t('In-app video calls for quick interviews between employers and candidates â no need for third-party apps.')}
          />
        </div>
      </div>
    </section>
  );
}
