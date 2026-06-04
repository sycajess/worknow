// Banani export: Employer Chat
// screenId: 7dvZDZq3yJ78/screens/EmployerChat.jsx
// genType: components

import Icon from '@global/Icon';
import t from '@global/t';
import EmployerNavBar from '@components/EmployerNavBar';
import UserAvatar from '@global/UserAvatar';

export const displayName = 'Employer Chat';
export const screenSize = 'mobile';

export default function EmployerChat() {
  return (
    <div className="mobile-screen bg-background text-foreground flex flex-col justify-between font-body relative min-h-[660px]">
      
      {/* Top Header */}
      <div className="px-5 py-4 border-b border-border/80">
        <h1 className="text-2xl font-extrabold text-foreground font-headings tracking-tight">
          {t('Hiring Chats')}
        </h1>
        <p className="text-xs text-muted-foreground mt-0.5">
          {t('Your matched worker conversations')}
        </p>
      </div>

      {/* Main Content Area */}
      <div className="flex-1 overflow-y-auto">
        
        {/* New Matches Row */}
        <div className="p-5 border-b border-border/40">
          <h2 className="text-xs font-bold text-green uppercase tracking-wider mb-3">
            {t('New Matched Candidates (2)')}
          </h2>
          <div className="flex gap-4">
            <div className="flex flex-col items-center shrink-0">
              <div className="w-14 h-14 rounded-full p-0.5 bg-gradient-to-tr from-green to-[#0d9488] shadow-md">
                <div className="w-full h-full rounded-full overflow-hidden border-2 border-background">
                  <UserAvatar gender="male" ageGroup="18-25" heritage="East Asian" index={2} className="w-full h-full object-cover" />
                </div>
              </div>
              <span className="text-[10px] text-foreground font-semibold mt-1.5">{t('Alex Chen')}</span>
            </div>

            <div className="flex flex-col items-center shrink-0">
              <div className="w-14 h-14 rounded-full p-0.5 bg-gradient-to-tr from-green to-[#0d9488] shadow-md">
                <div className="w-full h-full rounded-full overflow-hidden border-2 border-background">
                  <UserAvatar gender="female" ageGroup="25-35" heritage="South Asian" index={3} className="w-full h-full object-cover" />
                </div>
              </div>
              <span className="text-[10px] text-foreground font-semibold mt-1.5">{t('Preeti K.')}</span>
            </div>
          </div>
        </div>

        {/* Conversation List */}
        <div className="p-2">
          <h2 className="text-xs font-bold text-muted-foreground uppercase tracking-wider px-3 py-2">
            {t('Active Conversations')}
          </h2>

          <div className="space-y-1">
            {/* Conversation Item 1 */}
            <a className="flex gap-3 p-3 rounded-2xl bg-card border border-border/40 mx-1">
              <div className="w-12 h-12 rounded-full overflow-hidden shrink-0 bg-background relative">
                <UserAvatar gender="male" ageGroup="18-25" heritage="East Asian" index={2} className="w-full h-full object-cover" />
                <span className="absolute bottom-0 right-0 w-3 h-3 bg-green rounded-full border-2 border-card" />
              </div>
              <div className="flex-1 min-w-0">
                <div className="flex justify-between items-baseline">
                  <h3 className="text-sm font-bold text-foreground">{t('Alex Chen')}</h3>
                  <span className="text-[10px] text-muted-foreground">{t('2m ago')}</span>
                </div>
                <p className="text-xs text-green font-medium truncate mt-0.5">{t('Applied: Senior Barista')}</p>
                <p className="text-xs text-foreground/80 truncate mt-1 font-semibold">
                  {t('Hey Marcus, I can definitely make it for the Friday shift!')}
                </p>
              </div>
            </a>
          </div>
        </div>

        {/* Empty state placeholder section as requested in specification */}
        <div className="p-5 border-t border-border/30 mt-8 mx-5 bg-card/20 rounded-2xl text-center">
          <p className="text-[10px] font-bold text-muted-foreground uppercase tracking-widest mb-1.5">{t('Empty State Note')}</p>
          <p className="text-xs text-muted-foreground leading-relaxed">
            {t('When you and a worker both swipe right on each other in Talent, your conversation will show up here.')}
          </p>
        </div>

      </div>

      {/* Floating Dock style navigation bar */}
      <EmployerNavBar activeTab="Chat" />
    </div>
  );
}
