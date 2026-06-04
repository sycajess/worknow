// Banani export: WorkNow Splash Screen
// screenId: UlzpRvXrPS_g/screens/Splash.jsx
// genType: components

import React from 'react';
import Icon from '@global/Icon';
import MobileLayout from '@components/MobileLayout';
import Button from '@components/Button';

export const displayName = 'WorkNow Splash Screen';
export const screenSize = 'mobile';

export default function SplashScreen() {
  return (
    <MobileLayout title="" showBackButton={false}>
      <div className="flex-1 flex flex-col justify-between items-center py-12">
        <div />

        {/* Animated Brand Pulse Container */}
        <div className="flex flex-col items-center text-center">
          <div className="relative mb-6">
            {/* Pulsing Outer Glows */}
            <div className="absolute inset-0 bg-primary/30 rounded-3xl blur-xl animate-pulse scale-125" />
            <div className="absolute inset-0 bg-accent-teal/20 rounded-3xl blur-2xl animate-pulse delay-75" />
            
            <div className="relative w-20 h-20 rounded-3xl bg-gradient-to-tr from-primary to-accent-teal flex items-center justify-center shadow-2xl shadow-primary/40 border border-white/20">
              <Icon i="sparkles" className="text-white" size={40} />
            </div>
          </div>
          
          <h1 className="text-4xl font-black text-white tracking-tight leading-none font-headings">
            {t('WorkNow')}
          </h1>
          <p className="text-xs text-accent-teal font-extrabold uppercase tracking-widest mt-2">
            {t('Swipe • Match • Work')}
          </p>
        </div>

        {/* Loading Spinner / Pulse */}
        <div className="flex flex-col items-center gap-3">
          <div className="flex gap-1.5 items-center justify-center">
            <span className="w-2.5 h-2.5 rounded-full bg-primary animate-bounce [animation-delay:-0.3s]" />
            <span className="w-2.5 h-2.5 rounded-full bg-accent-teal animate-bounce [animation-delay:-0.15s]" />
            <span className="w-2.5 h-2.5 rounded-full bg-primary animate-bounce" />
          </div>
          <span className="text-xs text-muted-foreground font-semibold uppercase tracking-wider">
            {t('Initializing secure connection...')}
          </span>
        </div>
      </div>
    </MobileLayout>
  );
}
