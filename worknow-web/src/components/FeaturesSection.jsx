export const displayName = 'Features Section';
export const shortDescription = 'Grid of app features for WorkNow landing page';

import FeatureCard from '@/components/FeatureCard';
import { SectionHeader } from '@/components/Reveal';
import { t } from '@/global/t';
import { staggerContainer, staggerItem, viewportOnce } from '@/lib/motion';
import { motion } from 'framer-motion';

export default function FeaturesSection() {
  const features = [
    {
      icon: 'zap',
      title: t('Swipe to Match'),
      description: t('Tinder-style swipe cards highlighting pay, role, and distance. A Match is created only when both sides show interest — no wasted time.'),
      accent: true,
    },
    {
      icon: 'message-circle',
      title: t('Real-Time Chat'),
      description: t('Instant messaging unlocked after a confirmed match. Schedule interviews or trial shifts directly in the chat — fast, direct, no back-and-forth.'),
    },
    {
      icon: 'map-pin',
      title: t('Geolocation Filters'),
      description: t('Radius-based job and candidate discovery. Filter by role, pay, skills, availability, and visa status to find exactly who you need.'),
    },
    {
      icon: 'toggle-right',
      title: t('Ready to Work Now'),
      description: t('Workers can toggle "Ready to Work Now" for 48-hour priority visibility — letting employers know you\'re available immediately.'),
    },
    {
      icon: 'star',
      title: t('Two-Way Ratings'),
      description: t('A 1–5 star review system for both workers and employers after every shift. Build trust and accountability on both sides.'),
    },
    {
      icon: 'video',
      title: t('Built-in Video Calls'),
      description: t('In-app video calls for quick interviews between employers and candidates — no need for third-party apps.'),
    },
  ];

  return (
    <section id="features" className="w-full bg-background py-24 font-body">
      <div className="max-w-screen-xl mx-auto px-16">
        <SectionHeader
          eyebrow={t('Why WorkNow')}
          title={t('Built for Speed.')}
          subtitle={t('Everything you need to hire or get hired — without the friction of traditional job boards.')}
        />
        <motion.div
          className="grid grid-cols-3 gap-6"
          initial="hidden"
          whileInView="visible"
          viewport={viewportOnce}
          variants={staggerContainer}
        >
          {features.map((f) => (
            <FeatureCard key={f.title} {...f} variants={staggerItem} />
          ))}
        </motion.div>
      </div>
    </section>
  );
}
