import { openStore } from '@/config/storeLinks';
import { motion } from 'framer-motion';

const AppleIcon = () => (
  <svg width="22" height="22" viewBox="0 0 24 24" fill="none" aria-hidden>
    <path
      d="M18.71 19.5c-.83 1.24-1.71 2.45-3.05 2.47-1.34.03-1.77-.79-3.29-.79-1.53 0-2 .77-3.27.82-1.31.05-2.3-1.32-3.14-2.53C4.25 17 2.94 12.45 4.7 9.39c.87-1.52 2.43-2.48 4.12-2.51 1.28-.02 2.5.87 3.29.87.78 0 2.26-1.07 3.8-.91.65.03 2.47.26 3.64 1.98-.09.06-2.17 1.28-2.15 3.81.03 3.02 2.65 4.03 2.68 4.04-.03.07-.42 1.44-1.38 2.83M13 3.5c.73-.83 1.94-1.46 2.94-1.5.13 1.17-.34 2.35-1.04 3.19-.69.85-1.83 1.51-2.95 1.42-.15-1.15.41-2.35 1.05-3.11z"
      fill="#0c0c0e"
    />
  </svg>
);

const PlayIcon = () => (
  <svg width="22" height="22" viewBox="0 0 24 24" fill="none" aria-hidden>
    <path
      d="M3.18 23.76c.3.17.65.19.97.07l11.5-6.63-2.5-2.5-9.97 9.06zM.44 1.34A1.45 1.45 0 0 0 0 2.36v19.28c0 .38.14.74.44 1.02l.05.05 10.8-10.8v-.25L.49 1.29l-.05.05zM22.09 10.27l-2.72-1.57-3.06 3.06 3.06 3.06 2.74-1.58c.78-.45.78-1.52-.02-1.97zM3.18.24l11.5 6.63-2.5 2.5L2.21.3c.32-.12.67-.1.97-.06z"
      fill="#0c0c0e"
    />
  </svg>
);

export function AppStoreButton({ size = 'md', className = '' }) {
  const pad = size === 'lg' ? 'px-7 py-4' : 'px-5 py-3';
  const titleSize = size === 'lg' ? 'text-lg' : 'text-base';
  return (
    <motion.button
      type="button"
      onClick={() => openStore('ios')}
      className={`flex items-center gap-3 bg-foreground rounded-lg transition-transform hover:scale-[1.03] ${pad} ${className}`}
      whileHover={{ scale: 1.05, y: -2 }}
      whileTap={{ scale: 0.97 }}
      transition={{ type: 'spring', stiffness: 400, damping: 22 }}
    >
      <AppleIcon />
      <div className="flex flex-col items-start">
        <span className="text-background text-xs font-body leading-none">Download on the</span>
        <span className={`text-background font-headings font-bold leading-tight ${titleSize}`}>
          App Store
        </span>
      </div>
    </motion.button>
  );
}

export function GooglePlayButton({ size = 'md', className = '' }) {
  const pad = size === 'lg' ? 'px-7 py-4' : 'px-5 py-3';
  const titleSize = size === 'lg' ? 'text-lg' : 'text-base';
  return (
    <motion.button
      type="button"
      onClick={() => openStore('android')}
      className={`flex items-center gap-3 bg-foreground rounded-lg transition-transform hover:scale-[1.03] ${pad} ${className}`}
      whileHover={{ scale: 1.05, y: -2 }}
      whileTap={{ scale: 0.97 }}
      transition={{ type: 'spring', stiffness: 400, damping: 22 }}
    >
      <PlayIcon />
      <div className="flex flex-col items-start">
        <span className="text-background text-xs font-body leading-none">Get it on</span>
        <span className={`text-background font-headings font-bold leading-tight ${titleSize}`}>
          Google Play
        </span>
      </div>
    </motion.button>
  );
}
