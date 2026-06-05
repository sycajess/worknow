import { t } from '@/global/t';
import { EASE } from '@/lib/motion';
import { motion } from 'framer-motion';

function NavLink({ href, children }) {
  return (
    <motion.a
      href={href}
      className="text-muted-foreground hover:text-foreground transition-colors"
      whileHover={{ y: -2 }}
      transition={{ type: 'spring', stiffness: 400, damping: 22 }}
    >
      {children}
    </motion.a>
  );
}

export default function NavBar() {
  return (
    <motion.nav
      className="sticky top-0 z-50 w-full flex items-center justify-between px-6 md:px-16 py-5 border-b border-border bg-background/90 backdrop-blur-md font-body"
      initial={{ opacity: 0, y: -24 }}
      animate={{ opacity: 1, y: 0 }}
      transition={{ duration: 0.55, ease: EASE }}
    >
      <motion.a
        href="#"
        className="flex items-center gap-2"
        whileHover={{ scale: 1.02 }}
        transition={{ type: 'spring', stiffness: 400, damping: 22 }}
      >
        <div className="w-8 h-8 rounded-md bg-primary flex items-center justify-center">
          <span className="text-primary-foreground font-headings font-bold text-sm">W</span>
        </div>
        <span className="text-foreground font-headings font-bold text-xl tracking-tight">
          {t('WorkNow')}
        </span>
      </motion.a>
      <div className="hidden md:flex items-center gap-8 text-sm font-body">
        <NavLink href="#features">{t('Features')}</NavLink>
        <NavLink href="#how-it-works">{t('How It Works')}</NavLink>
        <NavLink href="#faq">{t('FAQ')}</NavLink>
        <NavLink href="#contact">{t('Contact')}</NavLink>
      </div>
      <div className="flex items-center gap-3">
        <motion.a
          href="#download"
          className="px-5 py-2 rounded-md bg-primary text-primary-foreground text-sm font-body font-medium hover:opacity-90 transition-opacity"
          whileHover={{ scale: 1.04, y: -1 }}
          whileTap={{ scale: 0.98 }}
          transition={{ type: 'spring', stiffness: 400, damping: 22 }}
        >
          {t('Download App')}
        </motion.a>
      </div>
    </motion.nav>
  );
}
