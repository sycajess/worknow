export const displayName = 'FAQ Section';
export const shortDescription = 'Frequently asked questions for WorkNow';

import { SectionHeader } from '@/components/Reveal';
import { t } from '@/global/t';
import { staggerContainer, staggerItem, viewportOnce } from '@/lib/motion';
import { motion } from 'framer-motion';

export default function FAQSection() {
  const faqs = [
    {
      q: t('Is WorkNow free to use?'),
      a: t('WorkNow is free for job seekers to create profiles and swipe for jobs. Employers can subscribe in the app for enhanced hiring features.'),
    },
    {
      q: t('What industries does WorkNow cover?'),
      a: t('WorkNow is built for hospitality — bars, cafes, restaurants, hotels, and venues. Filters help you find the right role or candidate quickly.'),
    },
    {
      q: t('How does matching work?'),
      a: t('It\'s mutual — just like a dating app. A Match is only created when both a worker and an employer swipe right on each other. No one-sided applications.'),
    },
    {
      q: t('Is my data safe?'),
      a: t('Yes. WorkNow is built in compliance with Australian Privacy Act 1988 (Cth) and the Australian Privacy Principles. We never sell your personal data.'),
    },
    {
      q: t('What is "Ready to Work Now"?'),
      a: t('A toggle for workers that signals to employers they\'re immediately available. It gives you 48-hour priority visibility in employer searches.'),
    },
  ];
  return (
    <section id="faq" className="w-full bg-muted py-24 font-body">
      <div className="max-w-screen-xl mx-auto px-16">
        <SectionHeader
          eyebrow={t('FAQ')}
          title={t('Common Questions.')}
        />
        <motion.div
          className="grid grid-cols-2 gap-6 max-w-4xl mx-auto"
          initial="hidden"
          whileInView="visible"
          viewport={viewportOnce}
          variants={staggerContainer}
        >
          {faqs.map((faq, i) => (
            <motion.div
              key={i}
              variants={staggerItem}
              whileHover={{ y: -4, scale: 1.01 }}
              transition={{ type: 'spring', stiffness: 320, damping: 22 }}
              className="flex flex-col gap-2 p-6 rounded-lg bg-card border border-border"
            >
              <h4 className="text-base font-headings font-bold text-foreground">{faq.q}</h4>
              <p className="text-sm text-muted-foreground leading-relaxed">{faq.a}</p>
            </motion.div>
          ))}
        </motion.div>
      </div>
    </section>
  );
}
