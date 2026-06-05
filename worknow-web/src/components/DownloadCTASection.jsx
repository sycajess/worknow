export const displayName = 'Download CTA Section';
export const shortDescription = 'Bold download call-to-action section';

import { t } from '@/global/t';
import { AppStoreButton, GooglePlayButton } from '@/components/StoreBadgeButton';
import { fadeUp, staggerContainer, viewportOnce } from '@/lib/motion';
import { motion } from 'framer-motion';

export default function DownloadCTASection() {
  return (
    <section id="download" className="w-full bg-background py-24 font-body">
      <motion.div
        className="max-w-screen-xl mx-auto px-16 flex flex-col items-center text-center gap-8"
        initial="hidden"
        whileInView="visible"
        viewport={viewportOnce}
        variants={staggerContainer}
      >
        <motion.div variants={fadeUp} className="relative">
          <motion.div
            className="absolute inset-0 bg-pink-glow blur-3xl rounded-full"
            animate={{ scale: [1, 1.15, 1], opacity: [0.5, 0.9, 0.5] }}
            transition={{ duration: 4.5, repeat: Infinity, ease: 'easeInOut' }}
          />
          <h2 className="relative text-6xl font-headings font-bold text-foreground leading-tight">
            {t('Your Next Job is')} <span className="text-primary">{t('One Swipe')}</span> {t('Away.')}
          </h2>
        </motion.div>
        <motion.p variants={fadeUp} className="text-lg text-muted-foreground max-w-xl">
          {t('Join thousands of workers and employers already moving faster with WorkNow. Download the app today.')}
        </motion.p>
        <motion.div variants={fadeUp} className="flex flex-wrap items-center justify-center gap-5">
          <AppStoreButton size="lg" />
          <GooglePlayButton size="lg" />
        </motion.div>
      </motion.div>
    </section>
  );
}
