// Banani export: Mobile Landing (Unfolded)
// screenId: UlzpRvXrPS_g/screens/MobileLandingUnfold.jsx
// genType: components

import React from 'react';
import Icon from '@global/Icon';
import MobileLayout from '@components/MobileLayout';
import SwipeCard from '@components/SwipeCard';

export const displayName = 'Mobile Landing (Unfolded)';
export const screenSize = 'mobile';

export default function MobileLandingUnfold() {
  return (
    <MobileLayout title="" showBackButton={false}>
      {/* Absolute wave background for the top visual portion */}
      <div className="absolute top-0 left-0 right-0 h-[58%] bg-gradient-to-b from-primary/15 to-accent-teal/10 z-0 overflow-hidden">
        {/* Organic wave divider SVG at the bottom of this background */}
        <div className="absolute bottom-0 left-0 right-0 w-full leading-[0]">
          <svg viewBox="0 0 500 150" preserveAspectRatio="none" className="w-full h-[50px] fill-background">
            <path d="M0,80 C150,140 350,20 500,100 L500,150 L0,150 Z"></path>
          </svg>
        </div>
      </div>

      <div className="flex-1 flex flex-col justify-between py-2 relative z-10">
        {/* Top Header */}
        <div className="flex flex-col items-center text-center mt-2">
          <div className="w-9 h-9 rounded-xl bg-gradient-to-tr from-primary to-accent-teal flex items-center justify-center shadow-md shadow-primary/20 mb-1 border border-white/10">
            <Icon i="sparkles" className="text-white" size={18} />
          </div>
          <h1 className="text-lg font-black text-white tracking-tight font-headings">
            {t('WorkNow')}
          </h1>
          <p className="text-[10px] text-accent-teal font-extrabold uppercase tracking-widest mt-0.5">
            {t('Swipe • Match • Work')}
          </p>
        </div>

        {/* Visual SwipeCard Card - Scaled down and beautifully arranged */}
        <div className="my-auto flex flex-col items-center justify-center py-2 relative">
          <div className="w-[275px] transform scale-[0.88] origin-center relative">
            {/* Soft backdrop glow to separate card */}
            <div className="absolute -inset-2 bg-gradient-to-r from-primary/20 to-accent-teal/20 rounded-[32px] blur-xl opacity-80" />
            
            <div className="relative z-10">
              <SwipeCard 
                type="worker"
                name="Sienna Davis"
                role="Premium Event Mixologist"
                pay="$32 / hr"
                distanceValue="1.2 miles"
                distanceSub="away"
                matchScore="98%"
                tags={['Flair', 'VIP Banquets', 'Mixology']}
              />
            </div>

            {/* Action Buttons exactly matching the image's action points */}
            <div className="absolute -bottom-5 left-1/2 -translate-x-1/2 flex items-center gap-3.5 z-20">
              <button className="w-9 h-9 rounded-full bg-black/90 border border-white/10 flex items-center justify-center text-red-500 shadow-xl">
                <Icon i="x" size={14} />
              </button>
              <button className="w-11 h-11 rounded-full bg-gradient-to-tr from-primary to-[#ff6b8b] flex items-center justify-center text-white shadow-xl border border-white/10">
                <Icon i="heart" size={18} />
              </button>
              <button className="w-9 h-9 rounded-full bg-black/90 border border-white/10 flex items-center justify-center text-accent-teal shadow-xl">
                <Icon i="star" size={14} />
              </button>
            </div>
          </div>
        </div>

        {/* Bottom Options / Pill Buttons inspired exactly by Image 2 */}
        <div className="flex flex-col gap-3 px-2 pt-4">
          <div className="text-center mb-1">
            <h2 className="text-sm font-extrabold text-white">
              {t('Welcome!')}
            </h2>
            <p className="text-[10px] text-muted-foreground mt-0.5">
              {t('Connecting hospitality talent with opportunity.')}
            </p>
          </div>

          {/* Full rounded gradient "Create Account" pill */}
          <button className="w-full py-3.5 rounded-full bg-gradient-to-r from-primary to-[#ff6b8b] text-white font-extrabold text-xs tracking-wider uppercase shadow-md shadow-primary/25">
            {t('Create Account')}
          </button>
          
          {/* Full rounded transparent "Login" pill with thin gradient border */}
          <button className="w-full py-3 rounded-full bg-transparent border-2 border-primary text-primary font-extrabold text-xs tracking-wider uppercase">
            {t('Login')}
          </button>

          <p className="text-[9px] text-center text-muted-foreground">
            {t('By signing in you agree with our Terms of Service')}
          </p>
        </div>
      </div>
    </MobileLayout>
  );
}
