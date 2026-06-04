// Banani export: Employer Payroll
// screenId: 7dvZDZq3yJ78/screens/EmployerPayroll.jsx
// genType: components

import Icon from '@global/Icon';
import t from '@global/t';
import EmployerNavBar from '@components/EmployerNavBar';

export const displayName = 'Employer Payroll';
export const screenSize = 'mobile';

export default function EmployerPayroll() {
  return (
    <div className="mobile-screen bg-background text-foreground flex flex-col justify-between font-body relative min-h-[660px]">
      
      {/* Top Header */}
      <div className="px-5 py-4 border-b border-border/80 bg-card-dark">
        <h1 className="text-2xl font-extrabold text-foreground font-headings tracking-tight font-headings">
          {t('Payroll')}
        </h1>
        <p className="text-xs text-muted-foreground mt-0.5">
          {t('Contracts, shifts & payments')}
        </p>

        {/* Stats row */}
        <div className="grid grid-cols-2 gap-3 mt-4">
          <div className="bg-background/60 border border-border p-3 rounded-xl flex items-center justify-between">
            <span className="text-xs text-muted-foreground font-semibold">{t('Contracts')}</span>
            <span className="text-sm font-extrabold text-foreground">{t('4 Active')}</span>
          </div>
          <div className="bg-background/60 border border-border p-3 rounded-xl flex items-center justify-between">
            <span className="text-xs text-muted-foreground font-semibold">{t('Shifts')}</span>
            <span className="text-sm font-extrabold text-green">{t('12 Logged')}</span>
          </div>
        </div>
      </div>

      {/* Main Payroll Content */}
      <div className="flex-1 overflow-y-auto p-5 space-y-5">
        
        {/* Actions panel */}
        <div className="bg-gradient-to-r from-green/10 to-green/5 border border-green/30 p-4 rounded-2xl space-y-2">
          <div className="flex justify-between items-center">
            <h3 className="text-xs font-extrabold text-green uppercase tracking-wider">{t('New contract')}</h3>
            <span className="text-[10px] bg-green text-dark-bg px-1.5 py-0.5 rounded font-extrabold">{t('Fast-Track')}</span>
          </div>
          <p className="text-xs text-muted-foreground">
            {t('Send terms to a matched worker from an active hire')}
          </p>
          <button className="w-full bg-green text-dark-bg text-xs font-bold py-2.5 rounded-xl flex items-center justify-center gap-1.5 shadow-md">
            <Icon i="plus" size={14} />
            {t('Create contract')}
          </button>
        </div>

        {/* Contract Status section */}
        <div className="space-y-3">
          <div className="flex justify-between items-center">
            <h2 className="text-xs font-bold text-muted-foreground uppercase tracking-wider">
              {t('Contract Status')}
            </h2>
            <span className="text-[10px] text-muted-foreground font-medium">{t('Track sent offers & worker responses')}</span>
          </div>

          <div className="space-y-2">
            {/* Active pending response item */}
            <div className="bg-card border border-border/60 rounded-xl p-3 flex justify-between items-center">
              <div>
                <h4 className="text-xs font-bold text-foreground">{t('Alex Chen (Senior Barista)')}</h4>
                <p className="text-[10px] text-muted-foreground mt-0.5">{t('Sent: Oct 25 • Pending worker response')}</p>
              </div>
              <span className="text-[10px] bg-gold/10 text-gold border border-gold/30 px-2 py-0.5 rounded font-bold uppercase">
                {t('Pending')}
              </span>
            </div>

            {/* Accepted ready to start */}
            <div className="bg-card border border-border/60 rounded-xl p-3 space-y-3">
              <div className="flex justify-between items-start">
                <div>
                  <h4 className="text-xs font-bold text-foreground">{t('Preeti K. (Cashier Helper)')}</h4>
                  <p className="text-[10px] text-muted-foreground mt-0.5">{t('Accepted • Term starts today')}</p>
                </div>
                <span className="text-[10px] bg-green/10 text-green border border-green/30 px-2 py-0.5 rounded font-bold uppercase">
                  {t('Accepted')}
                </span>
              </div>
              <button className="w-full bg-background border border-border text-xs font-semibold py-1.5 rounded-lg text-foreground flex items-center justify-center gap-1">
                <Icon i="play" size={12} className="text-green" />
                {t('Mark shift started')}
              </button>
            </div>
          </div>
        </div>

        {/* Shift & Payroll section */}
        <div className="space-y-3">
          <div className="flex justify-between items-center">
            <h2 className="text-xs font-bold text-muted-foreground uppercase tracking-wider">
              {t('Shift & Payroll')}
            </h2>
            <span className="text-[10px] text-muted-foreground font-medium">{t('Log hours & update status')}</span>
          </div>

          <div className="bg-card border border-border/60 rounded-xl p-3 space-y-3">
            <div className="flex justify-between items-start">
              <div>
                <h4 className="text-xs font-bold text-foreground">{t('Marcus Vance (Shift Supervisor)')}</h4>
                <p className="text-[10px] text-muted-foreground mt-0.5">{t('Logged: 8.5 hrs on Oct 24 • $212.50')}</p>
              </div>
              <span className="text-[10px] bg-blue-500/10 text-blue-400 border border-blue-500/30 px-2 py-0.5 rounded font-bold uppercase">
                {t('Processing')}
              </span>
            </div>
            
            {/* Shift actions */}
            <div className="grid grid-cols-2 gap-2 text-xs">
              <button className="py-1.5 bg-background border border-border rounded-lg text-muted-foreground flex items-center justify-center gap-1">
                <Icon i="check" size={12} />
                {t('Mark completed')}
              </button>
              <button className="py-1.5 bg-green/20 border border-green/40 rounded-lg text-green font-bold flex items-center justify-center gap-1">
                <Icon i="dollar-sign" size={12} />
                {t('Set paid')}
              </button>
            </div>
          </div>
        </div>

        {/* Informational display for Empty states */}
        <div className="border-t border-border/40 pt-4 space-y-2">
          <p className="text-[10px] font-bold text-muted-foreground uppercase tracking-widest text-center">{t('Default / Empty States Check')}</p>
          <div className="bg-card/40 border border-dashed border-border p-3 rounded-xl text-[11px] text-muted-foreground text-center">
            {t('No contracts yet. Tap Create contract above to send one.')}
          </div>
          <div className="bg-card/40 border border-dashed border-border p-3 rounded-xl text-[11px] text-muted-foreground text-center">
            {t('No shift logs yet. Start a shift from an accepted contract.')}
          </div>
        </div>

      </div>

      {/* Floating Dock style navigation bar */}
      <EmployerNavBar activeTab="Payroll" />
    </div>
  );
}
