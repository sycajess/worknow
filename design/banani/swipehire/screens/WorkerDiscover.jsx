// Banani export: Worker Discover
// screenId: 7dvZDZq3yJ78/screens/WorkerDiscover.jsx
// genType: components

import Icon from '@global/Icon';
import t from '@global/t';
import SwipeCard from '@components/SwipeCard';
import WorkerNavBar from '@components/WorkerNavBar';

export const displayName = 'Worker Discover';
export const screenSize = 'mobile';

export default function WorkerDiscover() {
  return (
    <div className="mobile-screen bg-background text-foreground flex flex-col justify-between font-body relative min-h-[660px]">
      
      {/* Top Header */}
      <div className="px-5 py-4 flex items-center justify-between border-b border-border/80">
        <div className="flex flex-col">
          <span className="text-[10px] uppercase font-bold text-gold tracking-widest">{t('Discover')}</span>
          <h1 className="text-xl font-extrabold text-foreground font-headings tracking-tight">
            {t('Find your next job')}
          </h1>
        </div>
        
        {/* Bell notification button with badge */}
        <button className="relative w-10 h-10 rounded-full bg-card border border-border/80 flex items-center justify-center text-foreground">
          <Icon i="bell" size={18} />
          <span className="absolute top-2.5 right-2.5 w-2 h-2 bg-red-500 rounded-full" />
        </button>
      </div>

      {/* Swipe Deck Container */}
      <div className="flex-1 px-4 py-4 flex flex-col justify-center">
        <SwipeCard 
          imagePrompt="A stylish premium cafe interior with wood accents, espresso machine espresso extraction"
          title={t('Senior Barista')}
          subtitle={t('Artisanal Coffee Lab • 4.2★')}
          location={t('SOMA, San Francisco • 1.5 mi')}
          pay={t('$25.00/hr')}
          tags={[t('Immediate Shift'), t('Free Meals'), t('Tips Shared')]}
          matchNote={t('Chat opens when you and the employer both like this same job.')}
          isEmployerFlow={false}
        />
      </div>

      {/* Bottom Floating Navigation Dock */}
      <WorkerNavBar activeTab="Discover" />
    </div>
  );
}
