import { Link } from 'react-router-dom';
import { motion } from 'framer-motion';
import { ShieldAlert } from 'lucide-react';
import { EASE } from '@/lib/motion';
import { t } from '@/global/t';
import { useAdminAuth } from '@/admin/AdminAuthContext';

export function AdminLoadingScreen() {
  return (
    <div className="min-h-screen bg-background flex flex-col items-center justify-center gap-4 font-body">
      <motion.div
        className="w-10 h-10 rounded-lg bg-primary flex items-center justify-center"
        animate={{ scale: [1, 1.06, 1] }}
        transition={{ duration: 1.2, repeat: Infinity, ease: 'easeInOut' }}
      >
        <span className="text-primary-foreground font-headings font-bold">W</span>
      </motion.div>
      <p className="text-sm text-muted-foreground">{t('Loading admin panel…')}</p>
    </div>
  );
}

export function AdminAccessDenied() {
  const { signOut, user } = useAdminAuth();

  return (
    <div className="relative min-h-screen bg-background overflow-hidden font-body flex items-center justify-center px-6">
      <motion.div
        className="absolute top-1/3 left-1/3 w-72 h-72 rounded-full bg-pink-glow blur-3xl pointer-events-none opacity-50"
        animate={{ scale: [1, 1.1, 1] }}
        transition={{ duration: 5, repeat: Infinity, ease: 'easeInOut' }}
      />
      <motion.div
        initial={{ opacity: 0, y: 20 }}
        animate={{ opacity: 1, y: 0 }}
        transition={{ duration: 0.6, ease: EASE }}
        className="relative max-w-md w-full flex flex-col items-center gap-5 p-10 rounded-2xl bg-card border border-border text-center"
      >
        <div className="w-14 h-14 rounded-xl bg-muted border border-border flex items-center justify-center">
          <ShieldAlert size={24} className="text-primary" />
        </div>
        <div className="flex flex-col gap-2">
          <h1 className="text-xl font-headings font-bold text-foreground">{t('Admin access required')}</h1>
          <p className="text-sm text-muted-foreground leading-relaxed">
            {t('Signed in as')} <span className="text-foreground">{user?.email}</span>.{' '}
            {t('This account cannot access the admin panel.')}
          </p>
        </div>
        <div className="flex flex-col sm:flex-row gap-3 w-full">
          <button
            type="button"
            onClick={() => signOut()}
            className="flex-1 px-4 py-2.5 rounded-lg bg-primary text-primary-foreground text-sm font-medium"
          >
            {t('Sign out')}
          </button>
          <Link
            to="/"
            className="flex-1 px-4 py-2.5 rounded-lg border border-border text-sm text-muted-foreground hover:text-foreground text-center transition-colors"
          >
            {t('Back to website')}
          </Link>
        </div>
      </motion.div>
    </div>
  );
}
