import Icon from '@global/Icon';
import t from '@global/t';

export const displayName = 'Worker Navigation Bar';
export const shortDescription = 'Premium dark-gradient dock bar with gold active tab & notch';

export default function WorkerNavBar({ activeTab = 'Discover' }) {
  const tabs = [
    { id: 'Likes', label: t('Likes'), icon: 'heart', activeIcon: 'heart' },
    { id: 'Work', label: t('Work'), icon: 'briefcase', activeIcon: 'briefcase' },
    { id: 'Discover', label: t('Discover'), icon: 'compass', activeIcon: 'compass' },
    { id: 'Chats', label: t('Chats'), icon: 'message-square', activeIcon: 'message-square' },
    { id: 'Profile', label: t('Profile'), icon: 'user', activeIcon: 'user' },
  ];

  return (
    <div className="relative mt-auto pt-6 pb-4 px-4 w-full bg-transparent z-40">
      {/* Curved notch backdrop effect with extremely deep shadows to look distinct from the background screen */}
      <div className="relative bg-gradient-to-r from-card to-[#0d1117] border border-border/85 rounded-full h-16 flex items-center justify-around px-2 shadow-[0_12px_32px_rgba(0,0,0,0.9)]">
        
        {tabs.map((tab) => {
          const isActive = tab.id === activeTab;
          return (
            <div key={tab.id} className="relative flex flex-col items-center justify-center flex-1 h-full">
              {isActive ? (
                /* Highly visible raised active button that pops prominently */
                <div className="absolute -top-8 flex flex-col items-center">
                  {/* Outer definition ring & background protector */}
                  <div className="relative w-14 h-14 bg-black rounded-full flex items-center justify-center shadow-[0_6px_20px_rgba(245,197,24,0.45)] border-2 border-gold">
                    {/* Inner Gold Button Circle */}
                    <div className="w-11 h-11 bg-gradient-to-b from-gold to-[#d4af37] rounded-full flex items-center justify-center border border-black">
                      <Icon i={tab.activeIcon} size={20} className="text-black" />
                    </div>
                  </div>
                  <span className="text-[10px] font-extrabold mt-1 text-gold uppercase tracking-wider">{tab.label}</span>
                </div>
              ) : (
                /* Inactive tab */
                <a className="flex flex-col items-center justify-center w-full h-full text-muted-foreground pt-1">
                  <Icon i={tab.icon} size={20} className="opacity-75" />
                  <span className="text-[10px] font-semibold mt-1 text-muted-foreground/80">{tab.label}</span>
                </a>
              )}
            </div>
          );
        })}
      </div>
    </div>
  );
}
