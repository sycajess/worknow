// Banani export: Worker Likes
// screenId: 7dvZDZq3yJ78/screens/WorkerLikes.jsx
// genType: components

import Icon from '@global/Icon';
import t from '@global/t';
import WorkerNavBar from '@components/WorkerNavBar';
import Image from '@global/Image';

export const displayName = 'Worker Likes';
export const screenSize = 'mobile';

export default function WorkerLikes() {
  return (
    <div className="mobile-screen bg-background text-foreground flex flex-col justify-between font-body relative min-h-[660px]">
      
      {/* Top Header */}
      <div className="px-5 py-4 border-b border-border/80">
        <h1 className="text-2xl font-extrabold text-foreground font-headings tracking-tight">
          {t('Likes')}
        </h1>
        
        {/* Custom Segment Picker */}
        <div className="bg-card border border-border/50 p-1 rounded-xl flex items-center mt-3">
          <button className="flex-1 text-xs font-bold py-2 px-3 rounded-lg text-dark-bg bg-gold text-center">
            {t('Liked You')}
          </button>
          <button className="flex-1 text-xs font-semibold py-2 px-3 rounded-lg text-muted-foreground text-center">
            {t('You Liked')}
          </button>
        </div>
      </div>

      {/* Main Content Area */}
      <div className="flex-1 overflow-y-auto p-5 space-y-5">
        
        {/* Active Matches / Employers who Liked You */}
        <div className="space-y-3">
          <div className="flex justify-between items-center">
            <span className="text-xs font-bold text-muted-foreground uppercase tracking-wider">
              {t('Pending Job Offers (2)')}
            </span>
            <span className="text-[10px] bg-gold/10 text-gold px-2 py-0.5 rounded-full font-bold">
              {t('Urgent')}
            </span>
          </div>

          {/* Cards for those who liked you */}
          <div className="space-y-3">
            {/* Card 1 */}
            <div className="bg-card border border-border/60 rounded-2xl p-4 flex gap-4 items-center shadow-lg relative overflow-hidden">
              <div className="w-14 h-14 rounded-xl overflow-hidden shrink-0 bg-background">
                <Image ar="1:1" prompt="A trendy high-end bakery logo icon modern style" className="w-full h-full object-cover" />
              </div>
              <div className="flex-1 min-w-0">
                <h3 className="font-bold text-sm text-foreground truncate">{t('Sweet & Savory Bakery')}</h3>
                <p className="text-xs text-gold font-bold mt-0.5">{t('Pastry Prep Helper')}</p>
                <div className="flex items-center gap-2 mt-1 text-[11px] text-muted-foreground">
                  <span className="flex items-center gap-0.5">
                    <Icon i="map-pin" size={10} /> {t('2.4 mi')}
                  </span>
                  <span>•</span>
                  <span className="text-foreground/90 font-medium">{t('$22.00/hr')}</span>
                </div>
              </div>
              <button className="w-9 h-9 rounded-full bg-gold text-dark-bg flex items-center justify-center shadow-md shrink-0">
                <Icon i="heart" size={16} className="fill-dark-bg" />
              </button>
            </div>

            {/* Card 2 */}
            <div className="bg-card border border-border/60 rounded-2xl p-4 flex gap-4 items-center shadow-lg relative overflow-hidden">
              <div className="w-14 h-14 rounded-xl overflow-hidden shrink-0 bg-background">
                <Image ar="1:1" prompt="A gourmet cocktail lounge logo elegant gold look" className="w-full h-full object-cover" />
              </div>
              <div className="flex-1 min-w-0">
                <h3 className="font-bold text-sm text-foreground truncate">{t('The Brass Taproom')}</h3>
                <p className="text-xs text-gold font-bold mt-0.5">{t('Barback / Server Assistant')}</p>
                <div className="flex items-center gap-2 mt-1 text-[11px] text-muted-foreground">
                  <span className="flex items-center gap-0.5">
                    <Icon i="map-pin" size={10} /> {t('3.1 mi')}
                  </span>
                  <span>•</span>
                  <span className="text-foreground/90 font-medium">{t('$26.50/hr')}</span>
                </div>
              </div>
              <button className="w-9 h-9 rounded-full bg-gold text-dark-bg flex items-center justify-center shadow-md shrink-0">
                <Icon i="heart" size={16} className="fill-dark-bg" />
              </button>
            </div>
          </div>
        </div>

        {/* Informational Empty state visual at bottom so user can also see the exact empty copy requested in the spec */}
        <div className="border-t border-border/40 pt-5 mt-4 text-center">
          <p className="text-[11px] text-muted-foreground uppercase tracking-widest font-bold mb-3">{t('When Empty: You Liked Tab')}</p>
          <div className="p-5 bg-card/40 border border-border/40 rounded-2xl flex flex-col items-center">
            <div className="w-10 h-10 rounded-full bg-muted/60 flex items-center justify-center text-muted-foreground mb-2">
              <Icon i="heart-off" size={18} />
            </div>
            <h4 className="text-xs font-bold text-foreground">{t('No likes yet')}</h4>
            <p className="text-[11px] text-muted-foreground mt-1 max-w-[240px] leading-relaxed mx-auto">
              {t('Jobs you swipe right on in Discover will show up here.')}
            </p>
          </div>
        </div>

      </div>

      {/* Bottom Floating Navigation Dock */}
      <WorkerNavBar activeTab="Likes" />
    </div>
  );
}
