export const displayName = 'FAQ Section';
export const shortDescription = 'Frequently asked questions for WorkNow';

import { t } from '@/global/t';
export default function FAQSection() {
  const faqs = [
    {
      q: t('Is WorkNow free to use?'),
      a: t('WorkNow is free for job seekers to create profiles and swipe for jobs. Employers may have subscription options for enhanced features. Details will be available on launch.'),
    },
    {
      q: t('What industries does WorkNow cover?'),
      a: t('WorkNow supports a wide range of sectors including Hospitality, Retail, Care, and more â with sector-specific filters to find exactly the right match.'),
    },
    {
      q: t('How does matching work?'),
      a: t('It\'s mutual â just like a dating app. A Match is only created when both a worker and an employer swipe right on each other. No one-sided applications.'),
    },
    {
      q: t('Is my data safe?'),
      a: t('Yes. WorkNow is built in compliance with Australian Privacy Act 1988 (Cth) and the Australian Privacy Principles. We never sell your personal data.'),
    },
    {
      q: t('What is "Ready to Work Now"?'),
      a: t('A toggle for workers that signals to employers they\'re immediately available. It gives you 48-hour priority visibility in employer searches.'),
    },
    {
      q: t('When will the app be available?'),
      a: t('WorkNow is currently in final development. Download links for the App Store and Google Play will be activated as soon as the app is live.'),
    },
  ];
  return (
    <section className="w-full bg-muted py-24 font-body">
      <div className="max-w-screen-xl mx-auto px-16">
        <div className="flex flex-col items-center gap-3 mb-16 text-center">
          <span className="text-xs text-accent font-body font-medium uppercase tracking-widest">{t('FAQ')}</span>
          <h2 className="text-5xl font-headings font-bold text-foreground">{t('Common Questions.')}</h2>
        </div>
        <div className="grid grid-cols-2 gap-6 max-w-4xl mx-auto">
          {faqs.map((faq, i) => (
            <div key={i} className="flex flex-col gap-2 p-6 rounded-lg bg-card border border-border">
              <h4 className="text-base font-headings font-bold text-foreground">{faq.q}</h4>
              <p className="text-sm text-muted-foreground leading-relaxed">{faq.a}</p>
            </div>
          ))}
        </div>
      </div>
    </section>
  );
}
