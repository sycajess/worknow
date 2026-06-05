export const displayName = 'How It Works Section';
export const shortDescription = 'Step-by-step how the app works for workers and employers';

import Image from '@/global/Image';

import { t } from '@/global/t';
export default function HowItWorksSection() {
  const workerSteps = [
    { num: '01', title: t('Create Your Profile'), desc: t('Set up your profile in under 5 minutes â add photos, a video intro, skills, and availability.') },
    { num: '02', title: t('Swipe Through Jobs'), desc: t('Browse job cards filtered by role, pay, and distance. Swipe right on roles that interest you.') },
    { num: '03', title: t('Match & Chat'), desc: t("When an employer also swipes right, it's a Match â and your chat is instantly unlocked.") },
    { num: '04', title: t('Get to Work'), desc: t('Coordinate your interview or trial shift directly in the chat. Done in under 10 minutes.') },
  ];
  const employerSteps = [
    { num: '01', title: t('Post a Vacancy'), desc: t('Create a job listing with mandatory pay transparency and full schedule details.') },
    { num: '02', title: t('Swipe Candidates'), desc: t('Browse worker profiles filtered by skills, availability, and visa status.') },
    { num: '03', title: t('Match & Connect'), desc: t('Mutual matches unlock direct chat â review ratings and chat instantly.') },
    { num: '04', title: t('Hire Fast'), desc: t('Schedule interviews or trial shifts in-app. The fastest route from vacancy to hire.') },
  ];
  return (
    <section className="w-full bg-muted py-24 font-body">
      <div className="max-w-screen-xl mx-auto px-16">
        <div className="flex flex-col items-center gap-3 mb-20 text-center">
          <span className="text-xs text-accent font-body font-medium uppercase tracking-widest">{t('How It Works')}</span>
          <h2 className="text-5xl font-headings font-bold text-foreground">{t('From Zero to Hired.')}</h2>
          <p className="text-lg text-muted-foreground max-w-lg">{t('A simple four-step process for both workers and employers.')}</p>
        </div>
        <div className="grid grid-cols-2 gap-16">
          {/* Workers */}
          <div>
            <div className="flex items-center gap-3 mb-8">
              <span className="text-primary text-2xl font-headings font-bold">{t('For Workers')}</span>
              <div className="h-px flex-1 bg-border" />
            </div>
            <div className="flex flex-col gap-6">
              {workerSteps.map((s) => (
                <div key={s.num} className="flex items-start gap-5">
                  <span className="text-4xl font-headings font-bold text-primary opacity-30 w-12 flex-shrink-0">{s.num}</span>
                  <div>
                    <h4 className="text-base font-headings font-bold text-foreground mb-1">{s.title}</h4>
                    <p className="text-sm text-muted-foreground leading-relaxed">{s.desc}</p>
                  </div>
                </div>
              ))}
            </div>
          </div>
          {/* Employers */}
          <div>
            <div className="flex items-center gap-3 mb-8">
              <span className="text-accent text-2xl font-headings font-bold">{t('For Employers')}</span>
              <div className="h-px flex-1 bg-border" />
            </div>
            <div className="flex flex-col gap-6">
              {employerSteps.map((s) => (
                <div key={s.num} className="flex items-start gap-5">
                  <span className="text-4xl font-headings font-bold text-accent opacity-30 w-12 flex-shrink-0">{s.num}</span>
                  <div>
                    <h4 className="text-base font-headings font-bold text-foreground mb-1">{s.title}</h4>
                    <p className="text-sm text-muted-foreground leading-relaxed">{s.desc}</p>
                  </div>
                </div>
              ))}
            </div>
          </div>
        </div>
      </div>
    </section>
  );
}
