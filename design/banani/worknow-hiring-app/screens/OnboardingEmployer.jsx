// Banani export: Employer Onboarding: Step 1
// screenId: UlzpRvXrPS_g/screens/OnboardingEmployer.jsx
// genType: components

import React from 'react';
import Icon from '@global/Icon';
import MobileLayout from '@components/MobileLayout';
import Button from '@components/Button';
import InputField from '@components/InputField';

export const displayName = 'Employer Onboarding: Step 1';
export const screenSize = 'mobile';

export default function OnboardingEmployerStep1() {
  return (
    <MobileLayout title="" showBackButton={true}>
      <div className="flex-1 flex flex-col justify-between py-2">
        {/* Tinder Segmented Progress Bar (Step 1 of 2) */}
        <div className="flex gap-1.5 mb-6">
          <div className="h-1.5 flex-1 bg-primary rounded-full animate-pulse" />
          <div className="h-1.5 flex-1 bg-muted rounded-full" />
        </div>

        {/* Hero Title */}
        <div>
          <span className="text-xs font-bold text-primary uppercase tracking-widest block mb-0.5">
            {t('Step 1 of 2')}
          </span>
          <h1 className="text-2xl font-black text-white tracking-tight leading-tight font-headings">
            {t('Company Profile')}
          </h1>
          <p className="text-xs text-muted-foreground mt-1.5">
            {t('Let candidates learn about your hospitality establishment.')}
          </p>
        </div>

        {/* Company Info Fields */}
        <div className="flex flex-col gap-4 my-auto">
          {/* Logo Upload Spot (Optional) */}
          <div className="flex flex-col gap-2">
            <span className="text-xs font-semibold text-muted-foreground uppercase tracking-wider">
              {t('Company Logo (Optional)')}
            </span>
            <div className="flex items-center gap-4">
              <div className="w-14 h-14 rounded-xl bg-input border border-border flex flex-col items-center justify-center text-center p-2">
                <Icon i="upload" className="text-muted-foreground" size={18} />
              </div>
              <p className="text-[11px] text-muted-foreground leading-normal max-w-[200px]">
                {t('Upload transparent PNG or JPG logo. Looks great on swipe cards.')}
              </p>
            </div>
          </div>

          <InputField 
            label={t('Company Name (Required)')} 
            value={t('Grand Ritz Luxury Hotel')} 
            icon="building" 
          />

          <InputField 
            label={t('Location / Address (Required)')} 
            value={t('Mayfair, London')} 
            icon="map-pin" 
          />

          <div className="flex flex-col gap-1.5">
            <span className="text-xs font-semibold text-muted-foreground uppercase tracking-wider">
              {t('Company Description (Required)')}
            </span>
            <div className="bg-input border border-border rounded-md px-3.5 py-3 text-sm text-foreground text-left min-h-[70px]">
              {t('High-end luxury resort and hospitality event coordinators based in London.')}
            </div>
          </div>
        </div>

        {/* Action Button */}
        <div>
          <Button variant="primary" iconRight="arrow-right">
            {t('Continue to Contacts')}
          </Button>
        </div>
      </div>
    </MobileLayout>
  );
}
