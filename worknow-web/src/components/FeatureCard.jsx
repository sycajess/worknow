import Icon from '@/global/Icon';
import { motion } from 'framer-motion';

export default function FeatureCard({ icon, title, description, accent = false, variants }) {
  return (
    <motion.div
      variants={variants}
      whileHover={{ y: -6, scale: 1.02 }}
      transition={{ type: 'spring', stiffness: 320, damping: 22 }}
      className={`flex flex-col gap-4 p-6 rounded-lg bg-card border ${
        accent ? 'border-primary shadow-[0_0_40px_var(--color-pink-glow)]' : 'border-border'
      }`}
    >
      <motion.div
        className={`w-11 h-11 rounded-md flex items-center justify-center ${
          accent ? 'bg-primary text-primary-foreground' : 'bg-muted text-primary'
        }`}
        whileHover={{ rotate: [0, -8, 8, 0], scale: 1.08 }}
        transition={{ duration: 0.45 }}
      >
        <Icon i={icon} size={20} />
      </motion.div>
      <h3 className="text-lg font-headings font-bold text-foreground">{title}</h3>
      <p className="text-sm text-muted-foreground leading-relaxed">{description}</p>
    </motion.div>
  );
}
