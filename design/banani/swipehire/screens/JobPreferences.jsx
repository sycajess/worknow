// Banani export: Job Preferences
// screenId: 7dvZDZq3yJ78/screens/JobPreferences.jsx
// genType: components

import Icon from '@global/Icon';
import t from '@global/t';

export const displayName = 'Job Preferences';
export const screenSize = 'mobile';

export default function JobPreferences() {
  const categories = [
    { name: t('Barista & Coffee'), selected: true },
    { name: t('Restaurant & Service'), selected: true },
    { name: t('Retail & Cashier'), selected: false },
    { name: t('Event Staff'), selected: false },
    { name: t('Delivery & Driver'), selected: false },
  ];

  const days = [
    { label: t('M'), selected: true },
    { label: t('T'), selected: true },
    { label: t('W'), selected: true },
    { label: t('T'), selected: true },
    { label: t('F'), selected: true },
    { label: t('S'), selected: false },
    { label: t('S'), selected: false },
  ];

  return (
    <div className="mobile-screen bg-background text-foreground flex flex-col justify-between font-body relative">
      
      {/* Top Header */}
      <div className="p-5 flex items-center justify-between border-b border-border/80">
        <div className="flex items-center gap-2">
          <div className="w-2.5 h-2.5 rounded-full bg-gold" />
          <span className="text-xs font-semibold text-muted-foreground uppercase tracking-widest">{t('Step 2 of 2')}</span>
        </div>
        <a className="text-sm font-semibold text-muted-foreground">{t('Skip')}</a>
      </div>

      {/* Main Form Content */}
      <div className="flex-1 overflow-y-auto px-5 py-6 space-y-6">
        <div>
          <h1 className="text-2xl font-bold font-headings text-foreground tracking-tight">{t('Job Preferences')}</h1>
          <p className="text-sm text-muted-foreground mt-1">
            {t('Customize your matching criteria to find the perfect shift.')}
          </p>
        </div>

        {/* Categories Selection */}
        <div className="space-y-3">
          <label className="text-xs font-bold uppercase text-muted-foreground tracking-wider block">{t('Interested Roles')}</label>
          <div className="flex flex-wrap gap-2">
            {categories.map((cat, i) => (
              <button
                key={i}
                className={`px-3.5 py-2 rounded-full text-xs font-semibold flex items-center gap-1.5 border transition-all ${
                  cat.selected
                    ? 'bg-gold/20 text-gold border-gold'
                    : 'bg-card border-border/60 text-muted-foreground'
                }`}
              >
                {cat.name}
                {cat.selected && <Icon i="check" size={12} />}
              </button>
            ))}
          </div>
        </div>

        {/* Desired Hourly Rate Slider Mock */}
        <div className="space-y-3">
          <div className="flex justify-between items-center">
            <label className="text-xs font-bold uppercase text-muted-foreground tracking-wider">{t('Minimum Hourly Pay')}</label>
            <span className="text-sm font-extrabold text-gold">{t('$22 / hour')}</span>
          </div>
          <div className="relative pt-1">
            {/* Mock slider */}
            <div className="h-2 bg-card rounded-full overflow-hidden border border-border/60">
              <div className="h-full bg-gold w-3/5 rounded-full" />
            </div>
            {/* Thumb */}
            <div className="absolute top-[3px] left-[60%] -translate-x-1/2 w-4 h-4 bg-gold rounded-full shadow-lg border-2 border-background" />
            <div className="flex justify-between text-[10px] text-muted-foreground mt-2">
              <span>$15/hr</span>
              <span>$25/hr</span>
              <span>$40+/hr</span>
            </div>
          </div>
        </div>

        {/* Radius Matching Distance */}
        <div className="space-y-3">
          <div className="flex justify-between items-center">
            <label className="text-xs font-bold uppercase text-muted-foreground tracking-wider">{t('Maximum Distance')}</label>
            <span className="text-sm font-extrabold text-foreground">{t('8 miles')}</span>
          </div>
          <div className="relative pt-1">
            {/* Mock slider */}
            <div className="h-2 bg-card rounded-full overflow-hidden border border-border/60">
              <div className="h-full bg-gold w-2/5 rounded-full" />
            </div>
            {/* Thumb */}
            <div className="absolute top-[3px] left-[40%] -translate-x-1/2 w-4 h-4 bg-gold rounded-full shadow-lg border-2 border-background" />
            <div className="flex justify-between text-[10px] text-muted-foreground mt-2">
              <span>2 miles</span>
              <span>10 miles</span>
              <span>25+ miles</span>
            </div>
          </div>
        </div>

        {/* Days of Availability */}
        <div className="space-y-3">
          <label className="text-xs font-bold uppercase text-muted-foreground tracking-wider block">{t('Weekly Availability')}</label>
          <div className="flex justify-between gap-1.5">
            {days.map((day, i) => (
              <button
                key={i}
                className={`w-10 h-10 rounded-xl flex items-center justify-center font-bold text-xs border ${
                  day.selected
                    ? 'bg-gold text-dark-bg border-gold shadow-md'
                    : 'bg-card border-border/60 text-muted-foreground'
                }`}
              >
                {day.label}
              </button>
            ))}
          </div>
        </div>

        {/* Job Type Toggle */}
        <div className="bg-card border border-border/60 rounded-2xl p-4 flex justify-between items-center">
          <div>
            <span className="text-xs font-bold uppercase text-muted-foreground tracking-wider block">{t('Shift Type Preferred')}</span>
            <span className="text-sm font-medium text-foreground">{t('On-demand / Urgent shifts')}</span>
          </div>
          <div className="w-12 h-6 bg-gold rounded-full p-0.5 flex items-center justify-end">
            <div className="bg-dark-bg w-5 h-5 rounded-full shadow-md" />
          </div>
        </div>
      </div>

      {/* Persistent Bottom Action Bar */}
      <div className="p-4 bg-background/95 border-t border-border flex flex-col gap-2.5 backdrop-blur-md">
        <a className="w-full bg-gold text-dark-bg py-3.5 rounded-xl font-bold text-sm text-center shadow-lg transition-transform block">
          {t('Find Matches Now')}
        </a>
      </div>
    </div>
  );
}
