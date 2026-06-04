// Banani export: Worker Chats
// screenId: 7dvZDZq3yJ78/screens/WorkerChats.jsx
// genType: components

import Icon from '@global/Icon';
import t from '@global/t';
import WorkerNavBar from '@components/WorkerNavBar';
import Image from '@global/Image';

export const displayName = 'Worker Chats';
export const screenSize = 'mobile';

export default function WorkerChats() {
  const matches = [
    { name: 'Roasters & Co.', img: 'modern cafe bar branding design' },
    { name: 'Elite Bistro', img: 'gourmet restaurant brand badge' },
    { name: 'Daily Brew', img: 'cozy coffee house logo' },
  ];

  return (
    <div className="mobile-screen bg-background text-foreground flex flex-col justify-between font-body relative min-h-[660px]">
      
      {/* Top Header */}
      <div className="px-5 py-4 border-b border-border/80">
        <h1 className="text-2xl font-extrabold text-foreground font-headings tracking-tight">
          {t('Chats')}
        </h1>
        <p className="text-xs text-muted-foreground mt-0.5">
          {t('Matches and hiring conversations with employers')}
        </p>
      </div>

      {/* Main Content Area */}
      <div className="flex-1 overflow-y-auto">
        
        {/* New Matches Row */}
        <div className="p-5 border-b border-border/40">
          <h2 className="text-xs font-bold text-gold uppercase tracking-wider mb-3">
            {t('New Matches (3)')}
          </h2>
          <div className="flex gap-4 overflow-x-auto pb-1">
            {matches.map((m, i) => (
              <div key={i} className="flex flex-col items-center shrink-0">
                <div className="w-14 h-14 rounded-full p-0.5 bg-gradient-to-tr from-gold to-[#b89514] shadow-md">
                  <div className="w-full h-full rounded-full overflow-hidden border-2 border-background">
                    <Image ar="1:1" prompt={m.img} className="w-full h-full object-cover" />
                  </div>
                </div>
                <span className="text-[10px] text-foreground font-semibold mt-1.5 max-w-[65px] truncate text-center">
                  {m.name}
                </span>
              </div>
            ))}
          </div>
        </div>

        {/* Conversation List */}
        <div className="p-2">
          <h2 className="text-xs font-bold text-muted-foreground uppercase tracking-wider px-3 py-2">
            {t('Recent Messages')}
          </h2>

          <div className="space-y-1">
            {/* Conversation Item 1 */}
            <a className="flex gap-3 p-3 rounded-2xl bg-card border border-border/40 mx-1">
              <div className="w-12 h-12 rounded-full overflow-hidden shrink-0 bg-background relative">
                <Image ar="1:1" prompt="Owner of cafe speaking friendly look" className="w-full h-full object-cover" />
                <span className="absolute bottom-0 right-0 w-3 h-3 bg-green rounded-full border-2 border-card" />
              </div>
              <div className="flex-1 min-w-0">
                <div className="flex justify-between items-baseline">
                  <h3 className="text-sm font-bold text-foreground">{t('Marcus (Artisanal Coffee Lab)')}</h3>
                  <span className="text-[10px] text-muted-foreground">{t('2m ago')}</span>
                </div>
                <p className="text-xs text-gold font-medium truncate mt-0.5">{t('Senior Barista Match')}</p>
                <p className="text-xs text-foreground/80 truncate mt-1 font-semibold">
                  {t('Hey Alex, we loved your bio! Can you start this Friday?')}
                </p>
              </div>
            </a>

            {/* Conversation Item 2 */}
            <a className="flex gap-3 p-3 rounded-2xl hover:bg-card/50 mx-1">
              <div className="w-12 h-12 rounded-full overflow-hidden shrink-0 bg-background">
                <Image ar="1:1" prompt="Store manager professional avatar woman" className="w-full h-full object-cover" />
              </div>
              <div className="flex-1 min-w-0">
                <div className="flex justify-between items-baseline">
                  <h3 className="text-sm font-bold text-foreground">{t('Sophia (Sweet & Savory Bakery)')}</h3>
                  <span className="text-[10px] text-muted-foreground">{t('Yesterday')}</span>
                </div>
                <p className="text-xs text-muted-foreground truncate mt-0.5">{t('Pastry Prep Match')}</p>
                <p className="text-xs text-muted-foreground truncate mt-1">
                  {t('Thanks for working with us last week! Shift logged.')}
                </p>
              </div>
            </a>
          </div>
        </div>

        {/* Empty state disclaimer box (requested in specification) */}
        <div className="p-5 border-t border-border/30 mt-6 mx-5 bg-card/20 rounded-2xl text-center">
          <p className="text-[10px] font-bold text-muted-foreground uppercase tracking-widest mb-1.5">{t('Empty State Note')}</p>
          <p className="text-xs text-muted-foreground leading-relaxed">
            {t('When you and an employer both swipe right on each other in Discover, your match and messages will show up here.')}
          </p>
        </div>

      </div>

      {/* Bottom Floating Navigation Dock */}
      <WorkerNavBar activeTab="Chats" />
    </div>
  );
}
