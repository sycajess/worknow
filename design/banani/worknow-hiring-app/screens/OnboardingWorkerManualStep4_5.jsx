// Banani export: Worker Onboarding: Manual Steps 4-5
// screenId: UlzpRvXrPS_g/screens/OnboardingWorkerManualStep4_5.jsx
// genType: components

import React from 'react';
import Icon from '@global/Icon';
import MobileLayout from '@components/MobileLayout';
import Button from '@components/Button';
import InputField from '@components/InputField';

export const displayName = 'Worker Onboarding: Manual Steps 4-5';
export const screenSize = 'mobile';

export default function OnboardingWorkerManualStep4_5() {
  return (
    <MobileLayout title="" showBackButton={true}>
      <div className="flex-1 flex flex-col justify-between py-2">
        {/* Tinder Segmented Progress Bar (Steps 4-5 of 7) */}
        <div className="flex gap-1.5 mb-6">
          <div className="h-1.5 flex-1 bg-primary rounded-full" />
          <div className="h-1.5 flex-1 bg-primary rounded-full animate-pulse" />
          <div className="h-1.5 flex-1 bg-muted rounded-full" />
        </div>

        {/* Title */}
        <div>
          <span className="text-xs font-bold text-primary uppercase tracking-widest block mb-0.5">
            {t('Step 2 of 3 (Location & Shifts)')}
          </span>
          <h1 className="text-2xl font-black text-white tracking-tight leading-none font-headings">
            {t('Location & Availability')}
          </h1>
          <p className="text-xs text-muted-foreground mt-2">
            {t('We use this to surface nearby opportunities instantly.')}
          </p>
        </div>

        {/* Location & Availability Fields */}
        <div className="flex flex-col gap-6 my-auto">
          {/* Location field with quick location detection button */}
          <div className="flex flex-col gap-2">
            <InputField 
              label={t('Your Location')} 
              placeholder={t('Enter address, city or postcode')} 
              value={t('Soho, London')} 
              icon="map-pin" 
            />
            <button className="flex items-center justify-center gap-2 bg-input border border-border rounded-lg py-2.5 text-xs text-accent-teal font-bold w-full">
              <Icon i="navigation" size={14} className="text-accent-teal" />
              <span>{t('Detect My Current Location')}</span>
            </button>
          </div>

          {/* Availability Block */}
          <div className="flex flex-col gap-2">
            <span className="text-xs font-semibold text-muted-foreground uppercase tracking-wider">
              {t('Available Contract Types (Select multiple)')}
            </span>
            <div className="grid grid-cols-1 gap-2.5">
              {/* Option 1: Full Time */}
              <div className="flex items-center justify-between bg-input border border-border px-4 py-3 rounded-lg">
                <span className="text-sm font-bold text-white">{t('Full Time')}</span>
                <div className="w-5 h-5 rounded border border-muted-foreground flex items-center justify-center bg-transparent" />
              </div>

              {/* Option 2: Part Time (Selected) */}
              <div className="flex items-center justify-between bg-primary/10 border-2 border-primary px-4 py-3 rounded-lg">
                <span className="text-sm font-bold text-primary">{t('Part Time')}</span>
                <div className="w-5 h-5 rounded bg-primary flex items-center justify-center">
                  <Icon i="check" size={12} className="text-white" />
                </div>
              </div>

              {/* Option 3: Casual (Selected) */}
              <div className="flex items-center justify-between bg-primary/10 border-2 border-primary px-4 py-3 rounded-lg">
                <span className="text-sm font-bold text-primary">{t('Casual / Shift')}</span>
                <div className="w-5 h-5 rounded bg-primary flex items-center justify-center">
                  <Icon i="check" size={12} className="text-white" />
                </div>
              </div>
            </div>
          </div>
        </div>

        {/* Action Button */}
        <div>
          <Button variant="primary" iconRight="arrow-right">
            {t('Continue to Skills')}
          </Button>
        </div>
      </div>
    </MobileLayout>
  );
}
