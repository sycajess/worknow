// Banani export: Worker Onboarding: Manual Steps 1-3
// screenId: UlzpRvXrPS_g/screens/OnboardingWorkerManualStep1_3.jsx
// genType: components

import React from 'react';
import Icon from '@global/Icon';
import MobileLayout from '@components/MobileLayout';
import Button from '@components/Button';
import InputField from '@components/InputField';

export const displayName = 'Worker Onboarding: Manual Steps 1-3';
export const screenSize = 'mobile';

export default function OnboardingWorkerManualStep1_3() {
  return (
    <MobileLayout title="" showBackButton={true}>
      <div className="flex-1 flex flex-col justify-between py-2">
        {/* Tinder Segmented Progress Bar (Steps 1-3 of 7) */}
        <div className="flex gap-1.5 mb-6">
          <div className="h-1.5 flex-1 bg-primary rounded-full animate-pulse" />
          <div className="h-1.5 flex-1 bg-muted rounded-full" />
          <div className="h-1.5 flex-1 bg-muted rounded-full" />
        </div>

        {/* Title */}
        <div>
          <span className="text-xs font-bold text-primary uppercase tracking-widest block mb-0.5">
            {t('Step 1 of 3 (Details Setup)')}
          </span>
          <h1 className="text-2xl font-black text-white tracking-tight leading-none font-headings">
            {t("What's your legal name?")}
          </h1>
          <p className="text-xs text-muted-foreground mt-2">
            {t('Pre-filled from your signup information. Feel free to edit.')}
          </p>
        </div>

        {/* Name Fields */}
        <div className="flex flex-col gap-4 my-auto">
          <InputField 
            label={t('First Name')} 
            value={t('Alex')} 
            icon="user" 
          />

          <InputField 
            label={t('Middle Name (Optional)')} 
            placeholder={t('Enter middle name')} 
            icon="user" 
          />

          <InputField 
            label={t('Last Name')} 
            value={t('Johnson')} 
            icon="user" 
          />
        </div>

        {/* Action Button */}
        <div>
          <Button variant="primary" iconRight="arrow-right">
            {t('Continue to Location')}
          </Button>
        </div>
      </div>
    </MobileLayout>
  );
}
