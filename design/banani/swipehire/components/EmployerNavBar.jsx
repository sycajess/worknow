import Icon from '@global/Icon';
import t from '@global/t';

export const displayName = 'Employer Navigation Bar';
export const shortDescription = 'Premium white/light-gray dock bar with green active tab & notch';

export default function EmployerNavBar({ activeTab = 'Talent' }) {
  const tabs = [
    { id: 'Talent', label: t('Talent'), icon: 'sparkles', activeIcon: 'sparkles' },
    { id: 'Chat', label: t('Chat'), icon: 'message-square', activeIcon: 'message-square' },
    { id: 'Jobs', label: t('Jobs'), icon: 'briefcase', activeIcon: 'briefcase' },
    { id: 'Payroll', label: t('Payroll'), icon: 'credit-card', activeIcon: 'credit-card' },
    { id: 'Company', label: t('Company'), icon: 'building', activeIcon: 'building' },
  ];

  return (
    <div className="relative mt-auto pt-6 pb-4 px-4 w-full bg-transparent z-40">
      {/* High-contrast shadow white bar */}
      <div className="relative bg-white border border-gray-150 rounded-full h-16 flex items-center justify-around px-2 shadow-[0_12px_32px_rgba(0,0,0,0.7)]">
        
        {tabs.map((tab) => {
          const isActive = tab.id === activeTab;
          return (
            <div key={tab.id} className="relative flex flex-col items-center justify-center flex-1 h-full">
              {isActive ? (
                /* Highly visible raised active button that pops prominently */
                <div className="absolute -top-8 flex flex-col items-center">
                  {/* Outer definition ring with deep drop shadow */}
                  <div className="relative w-14 h-14 bg-black rounded-full flex items-center justify-center shadow-[0_6px_20px_rgba(16,185,129,0.45)] border-2 border-green">
                    {/* Inner Green Button Circle */}
                    <div className="w-11 h-11 bg-gradient-to-b from-green to-[#0d9488] rounded-full flex items-center justify-center border border-black">
                      <Icon i={tab.activeIcon} size={20} className="text-white" />
                    </div>
                  </div>
                  <span className="text-[10px] font-extrabold mt-1 text-[#0d9488] uppercase tracking-wider">{tab.label}</span>
                </div>
              ) : (
                /* Inactive tab */
                <a className="flex flex-col items-center justify-center w-full h-full text-gray-500 pt-1">
                  <Icon i={tab.icon} size={20} className="opacity-75" />
                  <span className="text-[10px] font-semibold mt-1 text-gray-500">{tab.label}</span>
                </a>
              )}
            </div>
          );
        })}
      </div>
    </div>
  );
}
