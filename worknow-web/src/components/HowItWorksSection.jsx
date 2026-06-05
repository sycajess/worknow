export const displayName = 'How It Works Section';
export const shortDescription = 'Step-by-step how the app works for workers and employers';

import Image from '@/global/Image';
import { SectionHeader } from '@/components/Reveal';
import { t } from '@/global/t';
import { staggerContainer, staggerItem, viewportOnce } from '@/lib/motion';
import { motion } from 'framer-motion';

function StepList({ title, titleClass, steps, numClass }) {
  return (
    <div>
      <div className="flex items-center gap-3 mb-8">
        <span className={titleClass}>{title}</span>
        <div className="h-px flex-1 bg-border" />
      </div>
      <motion.div
        className="flex flex-col gap-6"
        initial="hidden"
        whileInView="visible"
        viewport={viewportOnce}
        variants={staggerContainer}
      >
        {steps.map((s) => (
          <motion.div key={s.num} variants={staggerItem} className="flex items-start gap-5">
            <motion.span
              className={`text-4xl font-headings font-bold opacity-30 w-12 flex-shrink-0 ${numClass}`}
              whileInView={{ opacity: 0.3, scale: [0.85, 1] }}
              viewport={viewportOnce}
              transition={{ duration: 0.5, type: 'spring', stiffness: 200 }}
            >
              {s.num}
            </motion.span>
            <div>
              <h4 className="text-base font-headings font-bold text-foreground mb-1">{s.title}</h4>
              <p className="text-sm text-muted-foreground leading-relaxed">{s.desc}</p>
            </div>
          </motion.div>
        ))}
      </motion.div>
    </div>
  );
}

export default function HowItWorksSection() {
  const workerSteps = [
    { num: '01', title: t('Create Your Profile'), desc: t('Set up your profile in under 5 minutes — add photos, a video intro, skills, and availability.') },
    { num: '02', title: t('Swipe Through Jobs'), desc: t('Browse job cards filtered by role, pay, and distance. Swipe right on roles that interest you.') },
    { num: '03', title: t('Match & Chat'), desc: t("When an employer also swipes right, it's a Match — and your chat is instantly unlocked.") },
    { num: '04', title: t('Get to Work'), desc: t('Coordinate your interview or trial shift directly in the chat. Done in under 10 minutes.') },
  ];
  const employerSteps = [
    { num: '01', title: t('Post a Vacancy'), desc: t('Create a job listing with mandatory pay transparency and full schedule details.') },
    { num: '02', title: t('Swipe Candidates'), desc: t('Browse worker profiles filtered by skills, availability, and visa status.') },
    { num: '03', title: t('Match & Connect'), desc: t('Mutual matches unlock direct chat — review ratings and chat instantly.') },
    { num: '04', title: t('Hire Fast'), desc: t('Schedule interviews or trial shifts in-app. The fastest route from vacancy to hire.') },
  ];
  return (
    <section id="how-it-works" className="w-full bg-muted py-24 font-body">
      <div className="max-w-screen-xl mx-auto px-16">
        <SectionHeader
          className="mb-20"
          eyebrow={t('How It Works')}
          title={t('From Zero to Hired.')}
          subtitle={t('A simple four-step process for both workers and employers.')}
        />
        <div className="grid grid-cols-2 gap-16">
          <StepList
            title={t('For Workers')}
            titleClass="text-primary text-2xl font-headings font-bold"
            steps={workerSteps}
            numClass="text-primary"
          />
          <StepList
            title={t('For Employers')}
            titleClass="text-accent text-2xl font-headings font-bold"
            steps={employerSteps}
            numClass="text-accent"
          />
        </div>
      </div>
    </section>
  );
}
