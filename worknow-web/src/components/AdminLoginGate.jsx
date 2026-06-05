import { useState } from 'react';
import { Link } from 'react-router-dom';
import { motion } from 'framer-motion';
import { Eye, EyeOff, LayoutDashboard, Lock, Mail, ShieldCheck } from 'lucide-react';
import { t } from '@/global/t';
import { useAdminAuth } from '@/admin/AdminAuthContext';
import { EASE, fadeUp, staggerContainer } from '@/lib/motion';

function Field({ label, icon: Icon, type = 'text', value, onChange, autoComplete }) {
  return (
    <label className="flex flex-col gap-2 text-sm">
      <span className="text-muted-foreground font-medium">{label}</span>
      <div className="relative">
        <Icon size={16} className="absolute left-3.5 top-1/2 -translate-y-1/2 text-muted-foreground pointer-events-none" />
        <input
          type={type}
          value={value}
          onChange={onChange}
          autoComplete={autoComplete}
          className="w-full pl-10 pr-4 py-3 rounded-lg bg-input border border-border text-foreground placeholder:text-muted-foreground/60 focus:outline-none focus:ring-2 focus:ring-primary/40 focus:border-primary/50 transition-shadow"
          required
        />
      </div>
    </label>
  );
}

export default function AdminLoginGate() {
  const { signIn, error } = useAdminAuth();
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [showPassword, setShowPassword] = useState(false);
  const [busy, setBusy] = useState(false);
  const [localError, setLocalError] = useState('');

  const displayError = localError || error;

  async function handleSubmit(e) {
    e.preventDefault();
    setBusy(true);
    setLocalError('');
    try {
      await signIn(email.trim(), password);
    } catch (err) {
      setLocalError(err.message);
    } finally {
      setBusy(false);
    }
  }

  return (
    <div className="relative min-h-screen bg-background overflow-hidden font-body">
      <motion.div
        className="absolute top-0 left-1/4 w-[28rem] h-[28rem] rounded-full bg-pink-glow blur-3xl pointer-events-none"
        animate={{ scale: [1, 1.1, 1], opacity: [0.45, 0.7, 0.45] }}
        transition={{ duration: 6, repeat: Infinity, ease: 'easeInOut' }}
      />
      <motion.div
        className="absolute bottom-0 right-1/4 w-80 h-80 rounded-full bg-cyan-glow blur-3xl pointer-events-none"
        animate={{ scale: [1, 1.08, 1], opacity: [0.35, 0.6, 0.35] }}
        transition={{ duration: 7, repeat: Infinity, ease: 'easeInOut', delay: 0.5 }}
      />

      <div className="relative min-h-screen grid lg:grid-cols-2">
        {/* Brand panel */}
        <motion.div
          initial={{ opacity: 0, x: -24 }}
          animate={{ opacity: 1, x: 0 }}
          transition={{ duration: 0.7, ease: EASE }}
          className="hidden lg:flex flex-col justify-between p-12 border-r border-border bg-card/40"
        >
          <div className="flex items-center gap-3">
            <div className="w-10 h-10 rounded-lg bg-primary flex items-center justify-center shadow-[0_0_32px_var(--color-pink-glow)]">
              <span className="text-primary-foreground font-headings font-bold text-lg">W</span>
            </div>
            <div>
              <p className="text-foreground font-headings font-bold text-xl leading-tight">WorkNow</p>
              <p className="text-xs text-muted-foreground">{t('Admin Control Center')}</p>
            </div>
          </div>

          <div className="flex flex-col gap-6 max-w-md">
            <h1 className="text-4xl font-headings font-bold text-foreground leading-tight">
              {t('Manage users, jobs & safety — in real time.')}
            </h1>
            <div className="flex flex-col gap-3">
              {[
                { icon: LayoutDashboard, text: t('Live dashboard & reports') },
                { icon: ShieldCheck, text: t('Moderation & user management') },
                { icon: Lock, text: t('Secure admin sign-in') },
              ].map(({ icon: Icon, text }) => (
                <div key={text} className="flex items-center gap-3 text-sm text-muted-foreground">
                  <div className="w-8 h-8 rounded-md bg-muted border border-border flex items-center justify-center shrink-0">
                    <Icon size={15} className="text-accent" />
                  </div>
                  {text}
                </div>
              ))}
            </div>
          </div>

          <Link to="/" className="text-sm text-muted-foreground hover:text-foreground transition-colors w-fit">
            ← {t('Back to website')}
          </Link>
        </motion.div>

        {/* Form panel */}
        <div className="flex items-center justify-center px-6 py-12">
          <motion.form
            onSubmit={handleSubmit}
            initial="hidden"
            animate="visible"
            variants={staggerContainer}
            className="w-full max-w-md flex flex-col gap-6 p-8 md:p-10 rounded-2xl bg-card border border-border shadow-[0_0_60px_rgba(0,0,0,0.25)]"
          >
            <motion.div variants={fadeUp} className="lg:hidden flex items-center gap-3 mb-1">
              <div className="w-9 h-9 rounded-lg bg-primary flex items-center justify-center">
                <span className="text-primary-foreground font-headings font-bold">W</span>
              </div>
              <span className="font-headings font-bold text-lg text-foreground">WorkNow Admin</span>
            </motion.div>

            <motion.div variants={fadeUp} className="flex flex-col gap-2">
              <h2 className="text-2xl font-headings font-bold text-foreground">{t('Welcome back')}</h2>
              <p className="text-sm text-muted-foreground">
                {t('Enter your admin credentials to continue.')}
              </p>
            </motion.div>

            <motion.div variants={fadeUp} className="flex flex-col gap-4">
              <Field
                label={t('Email')}
                icon={Mail}
                type="email"
                value={email}
                onChange={(e) => setEmail(e.target.value)}
                autoComplete="email"
              />
              <label className="flex flex-col gap-2 text-sm">
                <span className="text-muted-foreground font-medium">{t('Password')}</span>
                <div className="relative">
                  <Lock size={16} className="absolute left-3.5 top-1/2 -translate-y-1/2 text-muted-foreground pointer-events-none" />
                  <input
                    type={showPassword ? 'text' : 'password'}
                    value={password}
                    onChange={(e) => setPassword(e.target.value)}
                    autoComplete="current-password"
                    className="w-full pl-10 pr-11 py-3 rounded-lg bg-input border border-border text-foreground focus:outline-none focus:ring-2 focus:ring-primary/40 focus:border-primary/50 transition-shadow"
                    required
                  />
                  <button
                    type="button"
                    onClick={() => setShowPassword((v) => !v)}
                    className="absolute right-3 top-1/2 -translate-y-1/2 text-muted-foreground hover:text-foreground transition-colors"
                    aria-label={showPassword ? t('Hide password') : t('Show password')}
                  >
                    {showPassword ? <EyeOff size={16} /> : <Eye size={16} />}
                  </button>
                </div>
              </label>
            </motion.div>

            {displayError ? (
              <motion.div
                variants={fadeUp}
                className="px-4 py-3 rounded-lg bg-muted border border-primary/30 text-sm text-primary"
              >
                {displayError}
              </motion.div>
            ) : null}

            <motion.button
              variants={fadeUp}
              type="submit"
              disabled={busy}
              whileHover={{ scale: busy ? 1 : 1.01 }}
              whileTap={{ scale: busy ? 1 : 0.99 }}
              className="w-full px-4 py-3 rounded-lg bg-primary text-primary-foreground font-headings font-bold text-sm disabled:opacity-60 transition-opacity"
            >
              {busy ? t('Signing in…') : t('Sign in to Admin')}
            </motion.button>

            <Link
              to="/"
              className="lg:hidden text-center text-sm text-muted-foreground hover:text-foreground transition-colors"
            >
              ← {t('Back to website')}
            </Link>
          </motion.form>
        </div>
      </div>
    </div>
  );
}
