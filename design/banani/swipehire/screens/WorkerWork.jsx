// Banani export: Worker Work
// screenId: 7dvZDZq3yJ78/screens/WorkerWork.jsx
// genType: components

import Icon from '@global/Icon';
import t from '@global/t';
import WorkerNavBar from '@components/WorkerNavBar';

export const displayName = 'Worker Work';
export const screenSize = 'mobile';

export default function WorkerWork() {
  return (
    <div className="mobile-screen bg-background text-foreground flex flex-col justify-between font-body relative min-h-[660px]">
      
      {/* Top Header */}
      <div className="px-5 py-4 border-b border-border/80">
        <h1 className="text-2xl font-extrabold text-foreground font-headings tracking-tight">
          {t('Work')}
        </h1>
      </div>

      {/* Main content body */}
      <div className="flex-1 overflow-y-auto p-5 space-y-6">
        
        {/* Section 1: Upcoming shifts */}
        <div className="space-y-3">
          <div className="flex justify-between items-center">
            <h2 className="text-xs font-bold text-muted-foreground uppercase tracking-wider">
              {t('Upcoming shifts & jobs')}
            </h2>
            <span className="w-2 h-2 rounded-full bg-emerald-500" />
          </div>

          {/* Shift Card */}
          <div className="bg-card border border-border/60 rounded-2xl p-4 shadow-lg space-y-3">
            <div className="flex justify-between items-start">
              <div>
                <span className="text-[10px] bg-gold/20 text-gold font-extrabold px-2 py-0.5 rounded uppercase tracking-wider">
                  {t('Upcoming')}
                </span>
                <h3 className="text-base font-bold text-foreground mt-1.5">{t('Lead Specialty Barista')}</h3>
                <p className="text-xs text-muted-foreground">{t('Artisanal Coffee Lab • SOMA')}</p>
              </div>
              <div className="text-right">
                <span className="text-xs font-extrabold text-gold block">{t('$200.00')}</span>
                <span className="text-[10px] text-muted-foreground">{t('Estimated Pay')}</span>
              </div>
            </div>

            <div className="pt-3 border-t border-border/40 flex justify-between items-center text-xs text-muted-foreground">
              <span className="flex items-center gap-1.5">
                <Icon i="calendar" size={12} className="text-gold" /> {t('Friday, Oct 27')}
              </span>
              <span className="flex items-center gap-1.5">
                <Icon i="clock" size={12} className="text-gold" /> {t('08:00 AM - 04:00 PM (8 hrs)')}
              </span>
            </div>
          </div>
        </div>

        {/* Section 2: Completed History */}
        <div className="space-y-3">
          <h2 className="text-xs font-bold text-muted-foreground uppercase tracking-wider">
            {t('Completed history')}
          </h2>

          {/* Completed Card */}
          <div className="bg-[#12161f] border border-border/40 rounded-2xl p-4 shadow-sm opacity-85">
            <div className="flex justify-between items-start">
              <div>
                <span className="text-[10px] bg-muted text-muted-foreground font-bold px-2 py-0.5 rounded uppercase tracking-wider">
                  {t('Completed')}
                </span>
                <h3 className="text-sm font-bold text-foreground mt-1.5">{t('Guest Barista (Urgent Shift)')}</h3>
                <p className="text-xs text-muted-foreground">{t('Sweet & Savory Bakery')}</p>
              </div>
              <div className="text-right">
                <span className="text-xs font-bold text-foreground block">{t('$132.00')}</span>
                <span className="text-[10px] text-muted-foreground">{t('Paid')}</span>
              </div>
            </div>

            <div className="pt-2 border-t border-border/20 flex justify-between items-center text-xs text-muted-foreground/80">
              <span>{t('Oct 21, 2023')}</span>
              <span className="flex items-center gap-1 text-emerald-500 font-semibold">
                <Icon i="check-circle" size={12} /> {t('Funds Released')}
              </span>
            </div>
          </div>
        </div>

        {/* Empty States Visual Checklist (Requested in spec) */}
        <div className="border-t border-border/40 pt-5 space-y-3">
          <p className="text-[10px] font-bold text-muted-foreground uppercase tracking-widest text-center">{t('If there is no active jobs:')}</p>
          
          <div className="bg-card/40 border border-dashed border-border p-4 rounded-xl text-center">
            <p className="text-xs font-medium text-foreground">{t('No upcoming shifts or jobs. Active work appears here.')}</p>
          </div>
          
          <div className="bg-card/40 border border-dashed border-border p-4 rounded-xl text-center">
            <p className="text-xs font-medium text-muted-foreground">{t('No completed jobs yet.')}</p>
          </div>
        </div>

      </div>

      {/* Bottom Floating Navigation Dock */}
      <WorkerNavBar activeTab="Work" />
    </div>
  );
}
