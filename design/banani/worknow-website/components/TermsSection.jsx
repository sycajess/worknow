export const displayName = 'Terms & Conditions Section';
export const shortDescription = 'Full terms and conditions content for WorkNow';

import { t } from '@/global/t';
export default function TermsSection() {
  const sections = [
    { title: t('1. Acceptance of Terms'), body: t('By accessing or using the WorkNow app ("Platform"), you agree to be bound by these Terms & Conditions. If you do not agree, you must not use the Platform.') },
    { title: t('2. About the Platform'), body: t('WorkNow is a digital platform that connects job seekers with employers. WorkNow is not an employer, recruitment agency, or party to any employment relationship.') },
    { title: t('3. Eligibility'), body: t('Users must be at least 16 years old to use the Platform. By using WorkNow, you confirm that all information provided is accurate and truthful.') },
    { title: t('4. Accounts'), body: t('Users are responsible for maintaining the confidentiality of their account and all activity under it. Users must notify us immediately of any unauthorised use.') },
    { title: t('5. Job Seekers'), body: t('Job seekers may create profiles, apply for jobs, and communicate with employers. WorkNow does not guarantee employment, interviews, or responses from employers.') },
    { title: t('6. Employers'), body: t('Employers are solely responsible for job listings, hiring decisions, and compliance with Australian employment laws. WorkNow does not verify or guarantee job postings or candidates.') },
    { title: t('7. Acceptable Use'), body: t('Users must not: provide false or misleading information, post discriminatory or illegal job listings, harass, abuse, or harm other users, use the Platform for fraud or unlawful activity, or attempt to copy, scrape, or reverse-engineer the Platform.') },
    { title: t('8. Content'), body: t('Users retain ownership of content they upload but grant WorkNow a licence to use it for operating and improving the Platform.') },
    { title: t('9. No Employment Guarantee'), body: t('WorkNow does not guarantee job placement, hiring outcomes, or candidate suitability.') },
    { title: t('10. Limitation of Liability'), body: t('To the maximum extent permitted by law, WorkNow is not liable for any loss, damage, or disputes arising from use of the Platform or employment relationships.') },
    { title: t('11. Suspension & Termination'), body: t('We may suspend or terminate accounts that violate these Terms or harm the Platform or other users.') },
    { title: t('12. Privacy'), body: t('Use of the Platform is also governed by our Privacy Policy, which explains how personal data is handled in accordance with Australian law.') },
    { title: t('13. Changes to Terms'), body: t('We may update these Terms from time to time. Continued use of the Platform means acceptance of the updated Terms.') },
    { title: t('14. Governing Law'), body: t('These Terms are governed by the laws of New South Wales, Australia.') },
  ];
  return (
    <section className="w-full bg-muted py-24 font-body">
      <div className="max-w-screen-xl mx-auto px-16">
        <div className="flex flex-col gap-3 mb-12">
          <span className="text-xs text-accent font-body font-medium uppercase tracking-widest">{t('Legal')}</span>
          <h2 className="text-4xl font-headings font-bold text-foreground">{t('Terms & Conditions')}</h2>
          <p className="text-sm text-muted-foreground">{t('Effective date: [Insert date] â WorkNow (Australia)')}</p>
        </div>
        <div className="grid grid-cols-2 gap-6">
          {sections.map((s, i) => (
            <div key={i} className="flex flex-col gap-2 p-5 rounded-lg bg-card border border-border">
              <h4 className="text-sm font-headings font-bold text-foreground">{s.title}</h4>
              <p className="text-sm text-muted-foreground leading-relaxed">{s.body}</p>
            </div>
          ))}
        </div>
      </div>
    </section>
  );
}
