import { Link } from 'react-router-dom';
import { t } from '@/global/t';
import { fadeUp, staggerContainer, viewportOnce } from '@/lib/motion';
import { motion } from 'framer-motion';

function FooterLink({ href, children }) {
  return (
    <motion.a
      href={href}
      className="text-sm text-muted-foreground hover:text-foreground transition-colors"
      whileHover={{ x: 3 }}
      transition={{ type: 'spring', stiffness: 400, damping: 22 }}
    >
      {children}
    </motion.a>
  );
}

export default function Footer() {
  return (
    <footer id="contact" className="w-full bg-card border-t border-border py-16 font-body">
      <motion.div
        className="max-w-screen-xl mx-auto px-6 md:px-16"
        initial="hidden"
        whileInView="visible"
        viewport={viewportOnce}
        variants={staggerContainer}
      >
        <div className="flex flex-col lg:flex-row lg:items-start lg:justify-between gap-12 mb-12">
          <motion.div variants={fadeUp} className="flex flex-col gap-4 max-w-xs">
            <div className="flex items-center gap-2">
              <div className="w-8 h-8 rounded-md bg-primary flex items-center justify-center">
                <span className="text-primary-foreground font-headings font-bold text-sm">W</span>
              </div>
              <span className="text-foreground font-headings font-bold text-xl tracking-tight">
                {t('WorkNow')}
              </span>
            </div>
            <p className="text-sm text-muted-foreground leading-relaxed">
              {t('Job hunting and hiring made easy. Swipe, match, and get to work — instantly.')}
            </p>
            <div className="flex items-center gap-2">
              <motion.span
                className="w-2 h-2 rounded-full bg-accent"
                animate={{ scale: [1, 1.3, 1], opacity: [1, 0.6, 1] }}
                transition={{ duration: 2.2, repeat: Infinity, ease: 'easeInOut' }}
              />
              <span className="text-accent text-xs font-body">{t('Available on iOS & Android')}</span>
            </div>
          </motion.div>
          <motion.div variants={fadeUp} className="flex flex-wrap gap-12 md:gap-20">
            <div className="flex flex-col gap-3">
              <span className="text-xs font-headings font-bold text-foreground uppercase tracking-widest mb-1">
                {t('Product')}
              </span>
              <FooterLink href="#features">{t('Features')}</FooterLink>
              <FooterLink href="#how-it-works">{t('How It Works')}</FooterLink>
              <FooterLink href="#faq">{t('FAQ')}</FooterLink>
            </div>
            <div className="flex flex-col gap-3">
              <span className="text-xs font-headings font-bold text-foreground uppercase tracking-widest mb-1">
                {t('Legal')}
              </span>
              <FooterLink href="#terms">{t('Terms & Conditions')}</FooterLink>
              <FooterLink href="#privacy">{t('Privacy Policy')}</FooterLink>
            </div>
            <div className="flex flex-col gap-3">
              <span className="text-xs font-headings font-bold text-foreground uppercase tracking-widest mb-1">
                {t('Contact')}
              </span>
              <motion.a
                href="mailto:support@worknow.com"
                className="text-sm text-muted-foreground hover:text-foreground transition-colors"
                whileHover={{ x: 3 }}
                transition={{ type: 'spring', stiffness: 400, damping: 22 }}
              >
                support@worknow.com
              </motion.a>
              <motion.div whileHover={{ x: 3 }} transition={{ type: 'spring', stiffness: 400, damping: 22 }}>
                <Link to="/admin" className="text-sm text-muted-foreground hover:text-foreground transition-colors">
                  {t('Admin')}
                </Link>
              </motion.div>
            </div>
          </motion.div>
        </div>
        <motion.div
          variants={fadeUp}
          className="flex flex-col md:flex-row md:items-center md:justify-between gap-4 pt-8 border-t border-border"
        >
          <span className="text-xs text-muted-foreground">
            © 2026 WorkNow. All rights reserved. Governed by the laws of New South Wales, Australia.
          </span>
          <span className="text-xs text-muted-foreground">{t('Built for faster hiring.')}</span>
        </motion.div>
      </motion.div>
    </footer>
  );
}
