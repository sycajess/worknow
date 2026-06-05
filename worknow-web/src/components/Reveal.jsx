import { motion } from 'framer-motion';
import { EASE, fadeUp, staggerContainer } from '@/lib/motion';

const variants = {
  hidden: { opacity: 0, y: 36 },
  visible: {
    opacity: 1,
    y: 0,
    transition: { duration: 0.65, ease: EASE },
  },
};

export default function Reveal({ children, className = '', delay = 0 }) {
  return (
    <motion.div
      className={className}
      initial="hidden"
      whileInView="visible"
      viewport={{ once: true, amount: 0.15 }}
      variants={variants}
      transition={{ delay }}
    >
      {children}
    </motion.div>
  );
}

export function SectionHeader({ eyebrow, title, subtitle, className = 'mb-16' }) {
  return (
    <motion.div
      className={`flex flex-col items-center gap-3 text-center ${className}`}
      initial="hidden"
      whileInView="visible"
      viewport={{ once: true, amount: 0.3 }}
      variants={staggerContainer}
    >
      <motion.span
        variants={fadeUp}
        className="text-xs text-accent font-body font-medium uppercase tracking-widest"
      >
        {eyebrow}
      </motion.span>
      <motion.h2
        variants={fadeUp}
        className="text-5xl font-headings font-bold text-foreground"
      >
        {title}
      </motion.h2>
      {subtitle ? (
        <motion.p variants={fadeUp} className="text-lg text-muted-foreground max-w-lg">
          {subtitle}
        </motion.p>
      ) : null}
    </motion.div>
  );
}
