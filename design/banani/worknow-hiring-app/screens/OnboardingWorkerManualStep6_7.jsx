// Banani export: Worker Onboarding: Manual Steps 6-7
// screenId: UlzpRvXrPS_g/screens/OnboardingWorkerManualStep6_7.jsx
// genType: components

import React from 'react';
import Icon from '@global/Icon';
import MobileLayout from '@components/MobileLayout';
import Button from '@components/Button';
import InputField from '@components/InputField';

export const displayName = 'Worker Onboarding: Manual Steps 6-7';
export const screenSize = 'mobile';

export default function OnboardingWorkerManualStep6_7() {
  return (
    <MobileLayout title="" showBackButton={true}>
      <div className="flex-1 flex flex-col justify-between py-2">
        {/* Tinder Segmented Progress Bar (Steps 6-7 of 7) */}
        <div className="flex gap-1.5 mb-6">
          <div className="h-1.5 flex-1 bg-primary rounded-full" />
          <div className="h-1.5 flex-1 bg-primary rounded-full" />
          <div className="h-1.5 flex-1 bg-primary rounded-full animate-pulse" />
        </div>

        {/* Title */}
        <div>
          <span className="text-xs font-bold text-primary uppercase tracking-widest block mb-0.5">
            {t('Step 3 of 3 (Skills & Preferences)')}
          </span>
          <h1 className="text-2xl font-black text-white tracking-tight leading-none font-headings">
            {t('Hospitality Skills')}
          </h1>
          <p className="text-xs text-muted-foreground mt-2">
            {t('Choose matching roles. Add your own custom skills below if not listed.')}
          </p>
        </div>

        {/* Skills & Preference options */}
        <div className="flex flex-col gap-5 my-auto">
          {/* Skills Checklist Selection */}
          <div className="flex flex-col gap-2">
            <span className="text-xs font-semibold text-muted-foreground uppercase tracking-wider">
              {t('Select Hospitality Specialties')}
            </span>
            <div className="flex flex-wrap gap-2">
              <span className="bg-primary text-white text-xs px-3 py-1.5 rounded-full font-bold flex items-center gap-1.5">
                {t('Mixology')} <Icon i="check" size={12} />
              </span>
              <span className="bg-primary text-white text-xs px-3 py-1.5 rounded-full font-bold flex items-center gap-1.5">
                {t('Barista')} <Icon i="check" size={12} />
              </span>
              <span className="bg-input border border-border text-white text-xs px-3 py-1.5 rounded-full flex items-center gap-1.5">
                {t('Event Hostess')}
              </span>
              <span className="bg-input border border-border text-white text-xs px-3 py-1.5 rounded-full flex items-center gap-1.5">
                {t('Fine Dining Waiter')}
              </span>
              <span className="bg-input border border-border text-white text-xs px-3 py-1.5 rounded-full flex items-center gap-1.5">
                {t('Kitchen Prep')}
              </span>
            </div>
          </div>

          {/* Add your own Custom input */}
          <InputField 
            label={t('Add Your Own Custom Skill')} 
            placeholder={t('e.g. Sommelier Certificate')} 
            icon="plus" 
          />

          {/* Screen 7: Matching Preferences */}
          <div className="flex flex-col gap-2">
            <span className="text-xs font-semibold text-muted-foreground uppercase tracking-wider">
              {t('Matching Preferences (Max Distance & Rates)')}
            </span>
            <div className="bg-input/60 border border-border p-4 rounded-xl flex flex-col gap-3">
              <div className="flex justify-between items-center">
                <span className="text-xs font-medium text-white">{t('Minimum Hourly Pay')}</span>
                <span className="text-xs font-bold text-accent-teal">{t('$25/hr')}</span>
              </div>
              <div className="h-1 bg-border rounded-full relative">
                <div className="absolute left-0 right-1/4 h-full bg-primary rounded-full" />
                <div className="absolute right-1/4 -top-1.5 w-4 h-4 rounded-full bg-white shadow" />
              </div>

              <div className="flex justify-between items-center mt-2">
                <span className="text-xs font-medium text-white">{t('Maximum Distance')}</span>
                <span className="text-xs font-bold text-accent-teal">{t('5 miles')}</span>
              </div>
              <div className="h-1 bg-border rounded-full relative">
                <div className="absolute left-0 right-1/2 h-full bg-primary rounded-full" />
                <div className="absolute right-1/2 -top-1.5 w-4 h-4 rounded-full bg-white shadow" />
              </div>
            </div>
          </div>
        </div>

        {/* Action Button */}
        <div>
          <Button variant="primary" iconRight="sparkles">
            {t('Finish & Start Swiping')}
          </Button>
        </div>
      </div>
    </MobileLayout>
  );
}
