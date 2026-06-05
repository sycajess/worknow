import { t } from '@/global/t';
import { scaleIn, staggerContainer, staggerItem, viewportOnce } from '@/lib/motion';
import { motion } from 'framer-motion';

export default function StatsBar() {
  const stats = [
    { value: t('< 5 min'), label: t('Profile Setup') },
    { value: t('< 10 swipes'), label: t('To a Match') },
    { value: t('< 10 min'), label: t('Shift Coordinated') },
    { value: t('48 hrs'), label: t('Priority Visibility') },
  ];
  return (
    <div className="w-full bg-muted border-y border-border py-10 font-body">
      <motion.div
        className="max-w-screen-xl mx-auto px-16 flex items-center justify-between"
        initial="hidden"
        whileInView="visible"
        viewport={viewportOnce}
        variants={staggerContainer}
      >
        {stats.map((s) => (
          <motion.div
            key={s.label}
            variants={staggerItem}
            whileHover={{ y: -4, scale: 1.04 }}
            transition={{ type: 'spring', stiffness: 320, damping: 22 }}
            className="flex flex-col items-center gap-1"
          >
            <motion.span
              className="text-4xl font-headings font-bold text-primary"
              variants={scaleIn}
            >
              {s.value}
            </motion.span>
            <span className="text-sm text-muted-foreground">{s.label}</span>
          </motion.div>
        ))}
      </motion.div>
    </div>
  );
}
