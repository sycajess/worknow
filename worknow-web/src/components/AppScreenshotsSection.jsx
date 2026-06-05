import Image from '@/global/Image';
import { SectionHeader } from '@/components/Reveal';
import { t } from '@/global/t';
import { EASE, floatY, viewportOnce } from '@/lib/motion';
import { motion } from 'framer-motion';

const screens = [
  {
    prompt: 'dark mobile app screen showing job seeker profile with photo skills and availability toggle',
    className: 'w-48 rounded-3xl border border-border overflow-hidden',
    style: { transform: 'rotate(-5deg) translateY(24px)' },
    delay: 0,
  },
  {
    prompt: 'dark pink mobile app swipe job card with match button showing employer and salary details',
    className: 'w-56 rounded-3xl border-2 border-primary overflow-hidden',
    style: { zIndex: 2 },
    delay: 0.12,
    float: true,
  },
  {
    prompt: 'dark mobile app chat screen with match celebration and scheduling messages pink UI',
    className: 'w-56 rounded-3xl border-2 border-accent overflow-hidden',
    style: { zIndex: 2 },
    delay: 0.24,
    float: true,
  },
  {
    prompt: 'dark mobile app employer dashboard showing candidate profiles with rating stars and filters',
    className: 'w-48 rounded-3xl border border-border overflow-hidden',
    style: { transform: 'rotate(5deg) translateY(24px)' },
    delay: 0.36,
  },
];

export default function AppScreenshotsSection() {
  return (
    <section className="w-full bg-background py-24 font-body overflow-hidden">
      <div className="max-w-screen-xl mx-auto px-16">
        <SectionHeader
          eyebrow={t('The App')}
          title={t('See It In Action.')}
          subtitle={t('Clean, fast, intuitive. A mobile-first experience built for instant decision-making.')}
        />
        <div className="flex items-end justify-center gap-6">
          {screens.map((s, i) => (
            <motion.div
              key={i}
              className={s.className}
              style={s.style}
              initial={s.float ? { opacity: 0, y: 48, scale: 0.9 } : { opacity: 0, scale: 0.88 }}
              whileInView={s.float ? { opacity: 1, y: 0, scale: 1 } : { opacity: 1, scale: 1 }}
              viewport={viewportOnce}
              transition={{ delay: s.delay, duration: 0.75, ease: EASE }}
              animate={s.float ? floatY(7, 4 + i * 0.4) : undefined}
              whileHover={{ scale: 1.04, transition: { type: 'spring', stiffness: 320, damping: 22 } }}
            >
              <Image
                ar="9:16"
                prompt={s.prompt}
                className={s.className.includes('w-56') ? 'w-56' : 'w-48'}
              />
            </motion.div>
          ))}
        </div>
      </div>
    </section>
  );
}
