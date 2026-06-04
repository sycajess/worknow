// Banani export: Mobile Landing (Swipe Initial)
// screenId: UlzpRvXrPS_g/screens/MobileLandingSwipe.jsx
// genType: components

import React from 'react';
import Icon from '@global/Icon';
import MobileLayout from '@components/MobileLayout';

export const displayName = 'Mobile Landing (Swipe Initial)';
export const screenSize = 'mobile';

export default function MobileLandingSwipe() {
  return (
    <MobileLayout title="" showBackButton={false}>
      <div className="flex-1 flex flex-col justify-between items-center py-6">
        {/* Top spacer */}
        <div />

        {/* Centered Logo Area */}
        <div className="flex flex-col items-center text-center my-auto">
          <div className="w-16 h-16 rounded-2xl bg-gradient-to-tr from-primary to-accent-teal flex items-center justify-center shadow-lg shadow-primary/30 mb-4 border border-white/10">
            <Icon i="sparkles" className="text-white" size={32} />
          </div>
          <h1 className="text-4xl font-black text-white tracking-tight font-headings">
            {t('WorkNow')}
          </h1>
          <p className="text-xs text-primary font-bold uppercase tracking-wider mt-1">
            {t('Swipe. Match. Work.')}
          </p>
        </div>

        {/* Swipe to Start Track Control (~72px tall pill, frosted white border) */}
        <div className="w-full max-w-[320px] bg-white/5 backdrop-blur-md border border-white/20 rounded-full h-[72px] p-1.5 flex items-center justify-between relative overflow-hidden">
          {/* Animated Chevrons track background */}
          <div className="absolute inset-0 flex items-center justify-center pointer-events-none select-none">
            <span className="text-xs font-extrabold uppercase tracking-widest text-white/40 pl-12">
              {t('Swipe to Get Started')}
            </span>
          </div>

          {/* Swipe Handle: Blue gradient thumb with animated chevrons + arrow */}
          <div className="w-[60px] h-[60px] rounded-full bg-gradient-to-r from-blue-600 to-accent-teal flex items-center justify-center text-white shadow-lg relative z-10">
            <Icon i="chevrons-right" size={24} className="animate-pulse" />
          </div>

          {/* Sparkle guide at the right end */}
          <div className="w-[60px] h-[60px] rounded-full flex items-center justify-center text-accent-teal/40 mr-1">
            <Icon i="arrow-right" size={20} />
          </div>
        </div>
      </div>
    </MobileLayout>
  );
}
