// Banani export: Employer Jobs
// screenId: 7dvZDZq3yJ78/screens/EmployerJobs.jsx
// genType: components

import Icon from '@global/Icon';
import t from '@global/t';
import EmployerNavBar from '@components/EmployerNavBar';

export const displayName = 'Employer Jobs';
export const screenSize = 'mobile';

export default function EmployerJobs() {
  return (
    <div className="mobile-screen bg-background text-foreground flex flex-col justify-between font-body relative min-h-[660px]">
      
      {/* Top Header */}
      <div className="px-5 py-4 border-b border-border/80 bg-card-dark">
        <div className="flex justify-between items-start">
          <div>
            <h1 className="text-2xl font-extrabold text-foreground font-headings tracking-tight">
              {t('My Jobs')}
            </h1>
            <p className="text-xs text-muted-foreground mt-0.5">
              {t('Create, manage & track postings')}
            </p>
          </div>
          
          <button className="bg-green text-dark-bg text-xs font-bold px-3.5 py-2 rounded-xl shadow-md flex items-center gap-1">
            <Icon i="plus" size={14} />
            {t('Post a Job')}
          </button>
        </div>

        {/* Stats Grid */}
        <div className="grid grid-cols-3 gap-3 mt-4 pt-1">
          <div className="bg-background/60 border border-border p-2.5 rounded-xl text-center">
            <span className="text-[10px] text-muted-foreground uppercase block">{t('Total')}</span>
            <span className="text-base font-extrabold text-foreground">{t('3')}</span>
          </div>
          <div className="bg-background/60 border border-border p-2.5 rounded-xl text-center">
            <span className="text-[10px] text-muted-foreground uppercase block">{t('Active')}</span>
            <span className="text-base font-extrabold text-green">{t('2')}</span>
          </div>
          <div className="bg-background/60 border border-border p-2.5 rounded-xl text-center">
            <span className="text-[10px] text-muted-foreground uppercase block">{t('Closed')}</span>
            <span className="text-base font-extrabold text-muted-foreground">{t('1')}</span>
          </div>
        </div>
      </div>

      {/* Main Jobs List */}
      <div className="flex-1 overflow-y-auto p-5 space-y-4">
        
        {/* Active Job 1 */}
        <div className="bg-card border border-border/60 rounded-2xl p-4 shadow-lg space-y-3">
          <div className="flex justify-between items-start">
            <div>
              <span className="text-[9px] bg-green/10 text-green border border-green/35 font-extrabold px-2 py-0.5 rounded uppercase tracking-wider">
                {t('Active')}
              </span>
              <h3 className="text-base font-bold text-foreground mt-1.5">{t('Senior Barista')}</h3>
              <p className="text-xs text-muted-foreground">{t('Mon - Fri • 08:00 AM - 04:00 PM')}</p>
            </div>
            <span className="text-sm font-extrabold text-green">{t('$25.00/hr')}</span>
          </div>

          <div className="flex justify-between items-center pt-3 border-t border-border/40 text-xs text-muted-foreground">
            <span>{t('SOMA, San Francisco')}</span>
            <div className="flex gap-2.5">
              <button className="text-green font-bold flex items-center gap-1">
                <Icon i="edit" size={12} /> {t('Edit')}
              </button>
              <button className="text-red-400 font-bold flex items-center gap-1">
                <Icon i="trash-2" size={12} /> {t('Delete')}
              </button>
            </div>
          </div>
        </div>

        {/* Closed Job */}
        <div className="bg-[#12161f] border border-border/40 rounded-2xl p-4 shadow-sm opacity-75 space-y-3">
          <div className="flex justify-between items-start">
            <div>
              <span className="text-[9px] bg-muted text-muted-foreground font-extrabold px-2 py-0.5 rounded uppercase tracking-wider">
                {t('Closed')}
              </span>
              <h3 className="text-sm font-bold text-foreground mt-1.5">{t('Weekend Cashier')}</h3>
              <p className="text-xs text-muted-foreground">{t('Sat - Sun • 10:00 AM - 06:00 PM')}</p>
            </div>
            <span className="text-xs font-bold text-muted-foreground">{t('$19.00/hr')}</span>
          </div>

          <div className="flex justify-between items-center pt-2.5 border-t border-border/20 text-xs text-muted-foreground/80">
            <span>{t('SOMA, San Francisco')}</span>
            <button className="text-green/80 font-bold flex items-center gap-1">
              <Icon i="rotate-ccw" size={12} /> {t('Reactivate')}
            </button>
          </div>
        </div>

        {/* Delete Dialog Preview Section at the bottom */}
        <div className="border-t border-border/40 pt-4 mt-4">
          <p className="text-[10px] font-bold text-muted-foreground uppercase tracking-widest text-center mb-3">
            {t('Delete Job Dialog Preview')}
          </p>
          <div className="bg-card border-2 border-red-500/20 rounded-2xl p-4 shadow-xl">
            <div className="flex items-center gap-2 text-red-500 mb-2">
              <Icon i="alert-triangle" size={18} />
              <h4 className="font-bold text-sm text-foreground">{t('Delete Job?')}</h4>
            </div>
            <p className="text-xs text-muted-foreground mb-4">
              {t('Are you sure you want to delete "Weekend Cashier"? This cannot be undone.')}
            </p>
            <div className="flex gap-2 justify-end text-xs">
              <button className="px-3.5 py-1.5 bg-muted rounded-lg font-bold text-foreground">
                {t('Cancel')}
              </button>
              <button className="px-3.5 py-1.5 bg-red-500 text-white rounded-lg font-bold">
                {t('Delete')}
              </button>
            </div>
          </div>
        </div>

      </div>

      {/* Floating Dock style navigation bar */}
      <EmployerNavBar activeTab="Jobs" />
    </div>
  );
}
