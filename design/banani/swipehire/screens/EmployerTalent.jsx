// Banani export: Employer Talent
// screenId: 7dvZDZq3yJ78/screens/EmployerTalent.jsx
// genType: components

import Icon from '@global/Icon';
import t from '@global/t';
import SwipeCard from '@components/SwipeCard';
import EmployerNavBar from '@components/EmployerNavBar';

export const displayName = 'Employer Talent';
export const screenSize = 'mobile';

export default function EmployerTalent() {
  return (
    <div className="mobile-screen bg-background text-foreground flex flex-col justify-between font-body relative min-h-[660px]">
      
      {/* Top Header */}
      <div className="px-5 py-4 border-b border-border/80 space-y-3 bg-card-dark">
        <div className="flex items-center justify-between">
          <div>
            <span className="text-[10px] uppercase font-bold text-green tracking-widest">{t('Employer Portal')}</span>
            <h1 className="text-xl font-extrabold text-foreground font-headings tracking-tight">
              {t('Discover Talent')}
            </h1>
          </div>
          
          <span className="text-xs bg-green/10 text-green px-2.5 py-1 rounded-full font-bold">
            {t('Hiring Live')}
          </span>
        </div>

        {/* Job Picker Label & Dropdown Mock */}
        <div className="bg-background border border-border/80 px-3 py-2.5 rounded-xl flex items-center justify-between">
          <div className="flex items-center gap-1.5">
            <span className="text-xs text-muted-foreground font-medium">{t('Likes for')}</span>
            <span className="text-xs font-bold text-foreground bg-[#1d2430] px-2 py-0.5 rounded border border-border/60">
              {t('Senior Barista (Urgent)')}
            </span>
          </div>
          <Icon i="chevron-down" size={14} className="text-muted-foreground" />
        </div>
      </div>

      {/* Swipe Deck Container - Shows potential candidates */}
      <div className="flex-1 px-4 py-4 flex flex-col justify-center">
        <SwipeCard 
          imagePrompt="A handsome young male barista smiling proudly standing behind counter"
          title={t('Alex Chen')}
          subtitle={t('Specialty Barista • 3.5 years experience')}
          location={t('San Francisco • 2.1 mi')}
          pay={t('$24.00/hr')}
          tags={[t('Immediate Start'), t('Latte Art Certified'), t('ServSafe Manager')]}
          matchNote={t('Chat opens when you and the worker both like this worker for the same job.')}
          isEmployerFlow={true}
        />
      </div>

      {/* Floating Dock style navigation bar */}
      <EmployerNavBar activeTab="Talent" />
    </div>
  );
}
