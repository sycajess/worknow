// Banani export: Employer Onboarding: Step 2
// screenId: UlzpRvXrPS_g/screens/OnboardingEmployerStep2.jsx
// genType: components

import React from 'react';
import Icon from '@global/Icon';
import MobileLayout from '@components/MobileLayout';
import Button from '@components/Button';
import InputField from '@components/InputField';

export const displayName = 'Employer Onboarding: Step 2';
export const screenSize = 'mobile';

export default function OnboardingEmployerStep2() {
  return (
    <MobileLayout title="" showBackButton={true}>
      <div className="flex-1 flex flex-col justify-between py-2">
        {/* Tinder Segmented Progress Bar (Step 2 of 2) */}
        <div className="flex gap-1.5 mb-6">
          <div className="h-1.5 flex-1 bg-primary rounded-full" />
          <div className="h-1.5 flex-1 bg-primary rounded-full animate-pulse" />
        </div>

        {/* Hero Title */}
        <div>
          <span className="text-xs font-bold text-primary uppercase tracking-widest block mb-0.5">
            {t('Step 2 of 2')}
          </span>
          <h1 className="text-2xl font-black text-white tracking-tight leading-tight font-headings">
            {t('Contact & Verification')}
          </h1>
          <p className="text-xs text-muted-foreground mt-1.5">
            {t('Provide hiring details for scheduling matches and verifying accounts.')}
          </p>
        </div>

        {/* Form Fields */}
        <div className="flex flex-col gap-4.5 my-auto">
          
          <InputField 
            label={t('Contact Person Name (Prefilled)')} 
            value={t('Alex Johnson')} 
            icon="user" 
          />

          <InputField 
            label={t('Contact Email (Prefilled)')} 
            value={t('alex.johnson@grandritz.com')} 
            icon="mail" 
          />

          <InputField 
            label={t('Contact Phone Number (Required)')} 
            placeholder={t('+44 7123 456789')} 
            icon="phone" 
          />

          {/* Verification documents */}
          <div className="flex flex-col gap-2 mt-2">
            <span className="text-xs font-semibold text-muted-foreground uppercase tracking-wider">
              {t('Company Documents (Optional)')}
            </span>
            <div className="bg-input/50 border border-border p-3.5 rounded-lg flex items-center justify-between">
              <div className="flex items-center gap-2.5">
                <Icon i="shield" className="text-muted-foreground" size={20} />
                <div>
                  <p className="text-xs font-bold text-white">{t('Account Verification')}</p>
                  <p className="text-[10px] text-muted-foreground">{t('Business License or Liability Insurance')}</p>
                </div>
              </div>
              <button className="text-xs font-bold text-primary bg-primary/10 border border-primary/20 px-3 py-1.5 rounded-md">
                {t('Upload')}
              </button>
            </div>
          </div>

        </div>

        {/* Submit Action Button */}
        <div>
          <Button variant="primary" iconRight="sparkles">
            {t('Finish Setup & Start Hiring')}
          </Button>
        </div>
      </div>
    </MobileLayout>
  );
}
