// Banani export: Profile Review
// screenId: 7dvZDZq3yJ78/screens/ProfileReview.jsx
// genType: components

import Icon from '@global/Icon';
import t from '@global/t';
import UserAvatar from '@global/UserAvatar';

export const displayName = 'Profile Review';
export const screenSize = 'mobile';

export default function ProfileReview() {
  return (
    <div className="mobile-screen bg-background text-foreground flex flex-col justify-between font-body relative">
      
      {/* Top Header */}
      <div className="p-5 flex items-center justify-between border-b border-border/80">
        <div className="flex items-center gap-2">
          <div className="w-2.5 h-2.5 rounded-full bg-gold animate-pulse" />
          <span className="text-xs font-semibold text-muted-foreground uppercase tracking-widest">{t('Step 1 of 2')}</span>
        </div>
        <a className="text-sm font-semibold text-muted-foreground">{t('Skip')}</a>
      </div>

      {/* Main Review Content */}
      <div className="flex-1 overflow-y-auto px-5 py-6">
        <div className="text-center mb-6">
          <h1 className="text-2xl font-bold font-headings text-foreground tracking-tight">{t('Review your Profile')}</h1>
          <p className="text-sm text-muted-foreground mt-1">{t('This is what employers will see when you swipe.')}</p>
        </div>

        {/* Profile Mock Card */}
        <div className="bg-card border border-border/80 rounded-2xl p-5 shadow-xl relative overflow-hidden">
          <div className="flex justify-center mb-4">
            <div className="relative">
              <UserAvatar gender="male" ageGroup="18-25" heritage="East Asian" index={2} className="w-24 h-24 rounded-full border-4 border-gold shadow-lg" />
              <span className="absolute bottom-1 right-1 bg-gold text-dark-bg text-[10px] font-extrabold px-1.5 py-0.5 rounded uppercase">{t('Live')}</span>
            </div>
          </div>

          <div className="text-center">
            <h2 className="text-xl font-bold text-foreground">Alex Chen</h2>
            <p className="text-xs text-gold font-semibold uppercase tracking-wider mt-0.5">{t('Experienced Barista & Cashier')}</p>
            <p className="text-xs text-muted-foreground mt-1 flex items-center justify-center gap-1">
              <Icon i="map-pin" size={12} /> {t('San Francisco, CA • within 5 miles')}
            </p>
          </div>

          {/* Quick Info Grid */}
          <div className="grid grid-cols-2 gap-3 my-4 pt-4 border-t border-border/40">
            <div className="bg-background/60 p-3 rounded-xl border border-border/40">
              <span className="text-[10px] text-muted-foreground block uppercase">{t('Expected Pay')}</span>
              <span className="text-sm font-bold text-foreground">{t('$24 - $30/hr')}</span>
            </div>
            <div className="bg-background/60 p-3 rounded-xl border border-border/40">
              <span className="text-[10px] text-muted-foreground block uppercase">{t('Availability')}</span>
              <span className="text-sm font-bold text-foreground">{t('Immediate • Mon-Fri')}</span>
            </div>
          </div>

          {/* About section */}
          <div className="space-y-1 mb-4">
            <h3 className="text-xs font-semibold text-muted-foreground uppercase tracking-wider">{t('About Me')}</h3>
            <p className="text-sm text-foreground/90 leading-relaxed bg-background/40 p-3 rounded-xl border border-border/30">
              {t('Friendly, detail-oriented barista with 3+ years of experience in fast-paced specialty coffee shops. Certified in food safety and latte art. Always punctual!')}
            </p>
          </div>

          {/* Skills */}
          <div>
            <h3 className="text-xs font-semibold text-muted-foreground uppercase tracking-wider mb-2">{t('Skills')}</h3>
            <div className="flex flex-wrap gap-1.5">
              {['Latte Art', 'Espresso Calibration', 'POS Systems', 'Customer Service', 'Food Safety'].map((skill, index) => (
                <span key={index} className="text-xs bg-background border border-border/60 text-foreground/85 px-2.5 py-1 rounded-full font-medium">
                  {skill}
                </span>
              ))}
            </div>
          </div>
        </div>

        {/* Tip Box */}
        <div className="mt-4 p-3.5 bg-gold/10 border border-gold/30 rounded-xl flex gap-2.5 items-start">
          <Icon i="sparkles" className="text-gold shrink-0 mt-0.5" size={16} />
          <p className="text-xs text-gold/90 leading-relaxed">
            {t('Profiles with high quality bios and complete skills lists receive 4x more employer likes within the first 48 hours.')}
          </p>
        </div>
      </div>

      {/* Persistent Bottom Action Bar */}
      <div className="p-4 bg-background/95 border-t border-border flex flex-col gap-2.5 backdrop-blur-md">
        <a className="w-full bg-gold text-dark-bg py-3.5 rounded-xl font-bold text-sm text-center shadow-lg transition-transform block">
          {t('Looks Good, Continue')}
        </a>
        <a className="w-full py-3 rounded-xl text-center text-sm font-semibold text-muted-foreground">
          {t('Edit Profile Details')}
        </a>
      </div>
    </div>
  );
}
