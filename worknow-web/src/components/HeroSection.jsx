export const displayName = 'Hero Section';
export const shortDescription = 'Landing page hero with headline, CTA, and phone mockup';

import Image from '@/global/Image';
import { t } from '@/global/t';
import { AppStoreButton, GooglePlayButton } from '@/components/StoreBadgeButton';
import { EASE, fadeUp, staggerContainer } from '@/lib/motion';
import { motion } from 'framer-motion';
import { PartyPopper } from 'lucide-react';

export default function HeroSection() {
  return (
    <section id="hero" className="relative w-full overflow-hidden bg-background">
      <motion.div
        className="absolute top-0 left-1/4 w-96 h-96 rounded-full bg-pink-glow blur-3xl pointer-events-none"
        animate={{ scale: [1, 1.12, 1], opacity: [0.55, 0.85, 0.55] }}
        transition={{ duration: 5, repeat: Infinity, ease: 'easeInOut' }}
      />
      <motion.div
        className="absolute top-24 right-1/4 w-80 h-80 rounded-full bg-cyan-glow blur-3xl pointer-events-none"
        animate={{ scale: [1, 1.1, 1], opacity: [0.45, 0.75, 0.45] }}
        transition={{ duration: 6, repeat: Infinity, ease: 'easeInOut', delay: 0.8 }}
      />

      <div className="relative flex items-center justify-between px-16 pt-24 pb-0 max-w-screen-xl mx-auto">
        <motion.div
          className="flex flex-col gap-6 max-w-xl"
          initial="hidden"
          animate="visible"
          variants={staggerContainer}
        >
          <motion.div
            variants={fadeUp}
            className="inline-flex items-center gap-2 px-3 py-1 rounded-xl bg-muted border border-border w-fit"
          >
            <motion.span
              className="w-2 h-2 rounded-full bg-accent"
              animate={{ scale: [1, 1.35, 1], opacity: [1, 0.65, 1] }}
              transition={{ duration: 2, repeat: Infinity, ease: 'easeInOut' }}
            />
            <span className="text-accent text-xs font-body font-medium">{t('Now live on iOS & Android')}</span>
          </motion.div>
          <motion.h1 variants={fadeUp} className="text-6xl font-headings font-bold text-foreground leading-tight">
            {t('Job Hunting &')}<br />
            <span className="text-primary">{t('Hiring')}</span>{t(' Made Easy')}
          </motion.h1>
          <motion.p variants={fadeUp} className="text-lg text-muted-foreground font-body leading-relaxed">
            {t('Swipe. Match. Work. WorkNow connects job seekers and employers instantly — no cover letters, no waiting, no friction.')}
          </motion.p>
          <motion.div variants={fadeUp} className="flex items-center gap-2 mt-2">
            <span className="text-3xl font-headings font-bold text-accent">{t('Swipe')}</span>
            <motion.span
              className="text-muted-foreground text-2xl"
              animate={{ x: [0, 4, 0], opacity: [0.5, 1, 0.5] }}
              transition={{ duration: 2.2, repeat: Infinity, ease: 'easeInOut' }}
            >
              →
            </motion.span>
            <span className="text-3xl font-headings font-bold text-pink-light">{t('Match')}</span>
            <motion.span
              className="text-muted-foreground text-2xl"
              animate={{ x: [0, 4, 0], opacity: [0.5, 1, 0.5] }}
              transition={{ duration: 2.2, repeat: Infinity, ease: 'easeInOut', delay: 0.3 }}
            >
              →
            </motion.span>
            <span className="text-3xl font-headings font-bold text-foreground">{t('Work')}</span>
          </motion.div>
          <motion.div variants={fadeUp} className="flex flex-wrap items-center gap-4 mt-4">
            <AppStoreButton />
            <GooglePlayButton />
          </motion.div>
        </motion.div>

        <div className="relative flex items-end gap-4 flex-shrink-0 h-[580px]">
          <motion.div
            className="absolute right-32 bottom-0 w-52 rounded-3xl border-2 border-border overflow-hidden"
            initial={{ opacity: 0, scale: 0.92, rotate: -8, y: 30 }}
            animate={{ opacity: 0.6, scale: 1, rotate: -8, y: 30 }}
            transition={{ duration: 0.8, ease: EASE, delay: 0.3 }}
          >
            <Image ar="9:16" prompt="mobile app swipe job card dark UI with pay and role info" className="w-52" />
          </motion.div>
          <motion.div
            className="relative w-60 rounded-3xl border-2 border-primary overflow-hidden"
            style={{ zIndex: 2 }}
            initial={{ opacity: 0, y: 40, scale: 0.94 }}
            animate={{ opacity: 1, y: [0, -10, 0], scale: 1 }}
            transition={{
              opacity: { duration: 0.7, ease: EASE, delay: 0.15 },
              scale: { duration: 0.7, ease: EASE, delay: 0.15 },
              y: { duration: 4, repeat: Infinity, ease: 'easeInOut', delay: 0.7 },
            }}
          >
            <Image ar="9:16" prompt="mobile job matching app swipe interface dark pink UI showing worker profile card with name role and salary" className="w-60" />
          </motion.div>
          <motion.div
            className="absolute top-16 right-8 flex items-center gap-2 px-4 py-2 rounded-xl bg-card border border-border"
            style={{ zIndex: 3 }}
            initial={{ opacity: 0, scale: 0.85, y: 12 }}
            animate={{ opacity: 1, scale: 1, y: [0, -6, 0] }}
            transition={{
              opacity: { duration: 0.55, ease: EASE, delay: 0.55 },
              scale: { type: 'spring', stiffness: 260, damping: 18, delay: 0.55 },
              y: { duration: 3.2, repeat: Infinity, ease: 'easeInOut', delay: 1.2 },
            }}
          >
            <PartyPopper size={18} className="text-primary shrink-0" aria-hidden />
            <div>
              <p className="text-xs text-muted-foreground font-body">{t("It's a Match!")}</p>
              <p className="text-sm text-foreground font-body font-medium">{t('Chat unlocked')}</p>
            </div>
          </motion.div>
          <motion.div
            className="absolute bottom-32 left-0 flex items-center gap-2 px-4 py-2 rounded-xl bg-card border border-accent"
            style={{ zIndex: 3 }}
            initial={{ opacity: 0, x: -16 }}
            animate={{ opacity: 1, x: 0, y: [0, -5, 0] }}
            transition={{
              opacity: { duration: 0.55, ease: EASE, delay: 0.7 },
              x: { duration: 0.55, ease: EASE, delay: 0.7 },
              y: { duration: 3.8, repeat: Infinity, ease: 'easeInOut', delay: 1.4 },
            }}
          >
            <span className="w-2 h-2 rounded-full bg-accent" />
            <span className="text-accent text-xs font-body font-medium">{t('Ready to Work Now')}</span>
          </motion.div>
        </div>
      </div>
    </section>
  );
}
