// Banani export: Worker Onboarding: Welcome Choice
// screenId: UlzpRvXrPS_g/screens/Onboarding.jsx
// genType: components

import React from 'react';
import Icon from '@global/Icon';
import MobileLayout from '@components/MobileLayout';
import Button from '@components/Button';

export const displayName = 'Worker Onboarding: Welcome Choice';
export const screenSize = 'mobile';

export default function OnboardingWorkerStart() {
  return (
    <MobileLayout title="" showBackButton={true}>
      <div className="flex-1 flex flex-col justify-between py-2">
        {/* Progress Bar (Starting point: 10%) */}
        <div className="flex gap-1.5 mb-6">
          <div className="h-1.5 w-[15%] bg-primary rounded-full" />
          <div className="h-1.5 flex-1 bg-muted rounded-full" />
        </div>

        {/* Header Question */}
        <div>
          <span className="text-xs font-bold text-primary uppercase tracking-widest block mb-0.5">
            {t('Step 3 of 3')}
          </span>
          <h1 className="text-2xl font-black text-white tracking-tight leading-none font-headings">
            {t('How would you like to set up?')}
          </h1>
          <p className="text-xs text-muted-foreground mt-2">
            {t('Choose a path to configure your swipe-ready hospitality card.')}
          </p>
        </div>

        {/* The Two Choice Cards */}
        <div className="flex flex-col gap-4 my-auto">
          
          {/* Choice A: Upload CV */}
          <div className="bg-gradient-to-br from-carbon-card to-primary/10 border-2 border-primary p-6 rounded-xl relative text-left">
            <div className="absolute top-4 right-4 bg-primary text-white text-[9px] font-bold px-2 py-0.5 rounded-full uppercase tracking-wider">
              {t('Recommended')}
            </div>

            <div className="flex gap-4">
              <div className="w-12 h-12 rounded-xl bg-primary/20 flex items-center justify-center text-primary flex-shrink-0">
                <Icon i="file-text" size={24} />
              </div>
              <div className="flex-1">
                <h3 className="text-base font-extrabold text-white">
                  {t('Upload CV / Resume')}
                </h3>
                <p className="text-xs text-muted-foreground mt-1.5 leading-relaxed">
                  {t('Upload your PDF, DOCX, or TXT file. We will automatically extract and pre-fill your location, availability, and skills instantly.')}
                </p>
              </div>
            </div>
          </div>

          {/* Choice B: Manual Fill */}
          <div className="bg-gradient-to-br from-carbon-card to-background border border-border p-6 rounded-xl text-left">
            <div className="flex gap-4">
              <div className="w-12 h-12 rounded-xl bg-muted flex items-center justify-center text-muted-foreground flex-shrink-0">
                <Icon i="edit" size={24} />
              </div>
              <div className="flex-1">
                <h3 className="text-base font-extrabold text-white">
                  {t('Fill Details Manually')}
                </h3>
                <p className="text-xs text-muted-foreground mt-1.5 leading-relaxed">
                  {t('Enter your details step-by-step through our modern guides. It takes less than 3 minutes to start.')}
                </p>
              </div>
            </div>
          </div>

        </div>

        {/* Action button */}
        <div className="flex flex-col gap-2">
          <Button variant="primary" iconRight="arrow-right">
            {t('Continue')}
          </Button>
          <p className="text-[10px] text-center text-muted-foreground">
            {t('All information can be edited before your card goes live.')}
          </p>
        </div>
      </div>
    </MobileLayout>
  );
}
