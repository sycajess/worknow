export const displayName = 'Privacy Policy Section';
export const shortDescription = 'Full privacy policy content for WorkNow';

import { t } from '@/global/t';
import { fadeUp, staggerContainer, staggerItem, viewportOnce } from '@/lib/motion';
import { motion } from 'framer-motion';

export default function PrivacySection() {
  const sections = [
    { title: t('1. Introduction'), body: t('WorkNow ("we", "our", "us") is a job-matching platform that connects job seekers and employers. This Privacy Policy explains how we collect, use, store, and protect your personal information in accordance with the Australian Privacy Act 1988 (Cth) and the Australian Privacy Principles (APPs).') },
    { title: t('2. Information We Collect'), body: t('From job seekers: name, email, phone, profile info (CV, skills, availability), location (if enabled), and app activity. From employers: business name, contact details, job listings, hiring activity, and payment info (processed securely via third parties).') },
    { title: t('3. How We Collect Information'), body: t('We collect information when you register, create a profile, post or apply for jobs, communicate through the app, subscribe to paid plans, or contact support. We may also collect device type, IP address, and usage analytics.') },
    { title: t('4. How We Use Your Information'), body: t('We use your information to operate and improve WorkNow, match job seekers with employers, process applications, manage accounts, provide support, ensure security and fraud prevention, and comply with legal obligations.') },
    { title: t('5. Sharing of Information'), body: t('We do not sell your personal information. We may share it only with: employers (for applications you submit), job seekers (when employers contact them), payment providers like Stripe, service providers that help operate the app, and law enforcement if required by law.') },
    { title: t('6. Storage & Security'), body: t('We take reasonable steps to protect your personal information from misuse, loss, and unauthorised access. However, no system is 100% secure.') },
    { title: t('7. Data Retention'), body: t('We keep your information for as long as your account is active or as needed to provide services. You may request deletion of your account at any time.') },
    { title: t('8. Your Rights'), body: t('Under Australian Privacy Principles, you have the right to access your data, request correction, request deletion, and withdraw consent for certain uses. Contact: support@worknow.com') },
    { title: t('9. Cookies & Tracking'), body: t('We may use cookies or similar technologies to improve performance, analyse usage, and personalise your experience. You can disable tracking via device settings, though some features may not work properly.') },
    { title: t('10. Third-Party Services'), body: t('We may use payment processors (e.g. Stripe), analytics tools, and cloud hosting providers. These providers have their own privacy policies.') },
    { title: t('11. International Data Transfers'), body: t('Some data may be stored or processed outside Australia. We take reasonable steps to ensure it is protected in accordance with this Privacy Policy.') },
    { title: t("12. Children's Privacy"), body: t('WorkNow is not intended for users under 16 years old. We do not knowingly collect data from minors.') },
    { title: t('13. Changes to This Policy'), body: t('We may update this Privacy Policy from time to time. Continued use of the app means acceptance of the updated version.') },
    { title: t('14. Contact Us'), body: t('WorkNow Support — Email: support@worknow.com') },
  ];
  return (
    <section id="privacy" className="w-full bg-background py-24 font-body">
      <div className="max-w-screen-xl mx-auto px-16">
        <motion.div
          className="flex flex-col gap-3 mb-12"
          initial="hidden"
          whileInView="visible"
          viewport={viewportOnce}
          variants={staggerContainer}
        >
          <motion.span variants={fadeUp} className="text-xs text-accent font-body font-medium uppercase tracking-widest">
            {t('Legal')}
          </motion.span>
          <motion.h2 variants={fadeUp} className="text-4xl font-headings font-bold text-foreground">
            {t('Privacy Policy')}
          </motion.h2>
        </motion.div>
        <motion.div
          className="grid grid-cols-2 gap-6"
          initial="hidden"
          whileInView="visible"
          viewport={viewportOnce}
          variants={staggerContainer}
        >
          {sections.map((s, i) => (
            <motion.div
              key={i}
              variants={staggerItem}
              whileHover={{ y: -3 }}
              transition={{ type: 'spring', stiffness: 320, damping: 22 }}
              className="flex flex-col gap-2 p-5 rounded-lg bg-card border border-border"
            >
              <h4 className="text-sm font-headings font-bold text-foreground">{s.title}</h4>
              <p className="text-sm text-muted-foreground leading-relaxed">{s.body}</p>
            </motion.div>
          ))}
        </motion.div>
      </div>
    </section>
  );
}
