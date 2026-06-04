// Banani export: WorkNow Role Selection
// screenId: UlzpRvXrPS_g/screens/RoleSelection.jsx
// genType: components

import React from 'react';
import Icon from '@global/Icon';
import MobileLayout from '@components/MobileLayout';
import Button from '@components/Button';

export const displayName = 'WorkNow Role Selection';
export const screenSize = 'mobile';

export default function RoleSelectionScreen() {
  return (
    <MobileLayout title="" showBackButton={true}>
      <div className="flex-1 flex flex-col justify-between py-2">
        {/* Tinder-style Segmented Progress Bar at the top */}
        <div className="flex gap-1.5 mb-6">
          <div className="h-1.5 flex-1 bg-primary rounded-full" />
          <div className="h-1.5 flex-1 bg-muted rounded-full" />
          <div className="h-1.5 flex-1 bg-muted rounded-full" />
          <div className="h-1.5 flex-1 bg-muted rounded-full" />
        </div>

        {/* Text Header Details */}
        <div>
          <span className="text-xs font-bold text-primary uppercase tracking-widest block mb-0.5">
            {t("Let's get you set up")}
          </span>
          <h1 className="text-2xl font-black text-white tracking-tight leading-none font-headings">
            {t('What are you here for?')}
          </h1>
          <p className="text-xs text-muted-foreground mt-2 leading-relaxed">
            {t('Connecting hospitality talent with opportunity — select your path.')}
          </p>
        </div>

        {/* Employer vs Job Seeker Card Paths */}
        <div className="flex flex-col gap-4 my-6">
          
          {/* Job Seeker / Worker option card */}
          <div className="bg-gradient-to-br from-carbon-card to-primary/10 border-2 border-primary p-5 rounded-xl relative">
            <div className="absolute top-4 right-4 bg-primary text-white text-[9px] font-bold px-2 py-0.5 rounded-full uppercase">
              {t('Talent')}
            </div>
            
            <div className="flex gap-3">
              <div className="w-10 h-10 rounded-lg bg-primary/20 flex items-center justify-center text-primary flex-shrink-0">
                <Icon i="sparkles" size={20} />
              </div>
              <div className="flex-1">
                <h3 className="text-sm font-extrabold text-white">
                  {t('Job Seeker / Worker')}
                </h3>
                <p className="text-xs text-muted-foreground mt-1.5">
                  {t('Discover hospitality jobs that match your skills')}
                </p>
              </div>
            </div>
          </div>

          {/* Employer option card */}
          <div className="bg-gradient-to-br from-carbon-card to-background border border-border p-5 rounded-xl">
            <div className="flex gap-3">
              <div className="w-10 h-10 rounded-lg bg-muted flex items-center justify-center text-muted-foreground flex-shrink-0">
                <Icon i="building" size={20} />
              </div>
              <div className="flex-1">
                <h3 className="text-sm font-extrabold text-white">
                  {t('Employer')}
                </h3>
                <p className="text-xs text-muted-foreground mt-1.5">
                  {t('Find and hire trusted hospitality professionals')}
                </p>
              </div>
            </div>
          </div>

        </div>

        {/* Action button */}
        <div className="flex flex-col gap-2">
          <Button variant="primary" iconRight="arrow-right">
            {t('Next Step')}
          </Button>
          <p className="text-[10px] text-center text-muted-foreground">
            {t('You can change this profile mode at any time.')}
          </p>
        </div>
      </div>
    </MobileLayout>
  );
}
