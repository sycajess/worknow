// Banani export: Worker Onboarding: CV Extracted
// screenId: UlzpRvXrPS_g/screens/OnboardingWorkerCVFlow.jsx
// genType: components

import React from 'react';
import Icon from '@global/Icon';
import MobileLayout from '@components/MobileLayout';
import Button from '@components/Button';
import InputField from '@components/InputField';

export const displayName = 'Worker Onboarding: CV Extracted';
export const screenSize = 'mobile';

export default function OnboardingWorkerCVFlow() {
  return (
    <MobileLayout title="" showBackButton={true}>
      <div className="flex-1 flex flex-col justify-between py-2">
        {/* Progress Bar (90% complete because CV extracted most data) */}
        <div className="flex gap-1.5 mb-4">
          <div className="h-1.5 w-[90%] bg-primary rounded-full" />
          <div className="h-1.5 flex-1 bg-muted rounded-full" />
        </div>

        {/* Compact Uploaded Document Card (Positioned upward) */}
        <div className="bg-gradient-to-r from-primary/10 to-accent-teal/10 border border-primary/20 p-3 rounded-lg flex items-center justify-between mb-4">
          <div className="flex items-center gap-2.5 min-w-0">
            <div className="w-8 h-8 rounded bg-primary/20 flex items-center justify-center text-primary flex-shrink-0">
              <Icon i="file-text" size={16} />
            </div>
            <div className="min-w-0">
              <span className="block text-xs font-bold text-white truncate">{t('Alex_Johnson_Resume.pdf')}</span>
              <span className="block text-[10px] text-accent-teal font-medium">{t('Auto-parsed 6 fields successfully')}</span>
            </div>
          </div>
          <button className="text-xs font-bold text-primary px-2.5 py-1.5 rounded bg-white/5 border border-white/5 flex items-center gap-1">
            <Icon i="refresh-cw" size={10} />
            <span>{t('Change')}</span>
          </button>
        </div>

        {/* Title */}
        <div className="mb-4">
          <h1 className="text-lg font-black text-white leading-tight font-headings">
            {t('Review Extracted Details')}
          </h1>
          <p className="text-[11px] text-muted-foreground">
            {t('Verify or edit the extracted details from your resume below.')}
          </p>
        </div>

        {/* Extracted Editable Fields */}
        <div className="flex flex-col gap-3.5 flex-1 overflow-y-visible mb-4">
          <div className="grid grid-cols-2 gap-3">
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
          </div>

          <InputField 
            label={t('Last Name')} 
            value={t('Johnson')} 
            icon="user" 
          />

          <InputField 
            label={t('Location')} 
            value={t('Soho, London')} 
            icon="map-pin" 
          />

          {/* Availability extracted (Part-time, casual checked) */}
          <div className="flex flex-col gap-1">
            <span className="text-xs font-semibold text-muted-foreground uppercase tracking-wider">
              {t('Availability')}
            </span>
            <div className="grid grid-cols-3 gap-2">
              <button className="bg-input border border-border text-muted-foreground text-xs py-2 rounded-lg font-bold">
                {t('Full Time')}
              </button>
              <button className="bg-primary/20 border border-primary text-primary text-xs py-2 rounded-lg font-bold">
                {t('Part Time')}
              </button>
              <button className="bg-primary/20 border border-primary text-primary text-xs py-2 rounded-lg font-bold">
                {t('Casual')}
              </button>
            </div>
          </div>

          {/* Extracted Hospitality Skills */}
          <div className="flex flex-col gap-1.5">
            <span className="text-xs font-semibold text-muted-foreground uppercase tracking-wider">
              {t('Hospitality Skills')}
            </span>
            <div className="flex flex-wrap gap-1.5">
              <span className="bg-primary text-white text-xs px-2.5 py-1 rounded-md font-bold flex items-center gap-1">
                {t('Barista')} <Icon i="x" size={10} />
              </span>
              <span className="bg-primary text-white text-xs px-2.5 py-1 rounded-md font-bold flex items-center gap-1">
                {t('Mixology')} <Icon i="x" size={10} />
              </span>
              <span className="bg-primary text-white text-xs px-2.5 py-1 rounded-md font-bold flex items-center gap-1">
                {t('Event Host')} <Icon i="x" size={10} />
              </span>
            </div>
          </div>

          {/* Matching Preferences */}
          <InputField 
            label={t('Matching Preferences')} 
            value={t('Cocktail Bars & Boutique Hotels')} 
            icon="sliders" 
            rightIcon="chevron-right"
          />
        </div>

        {/* Action Button */}
        <div>
          <Button variant="primary" iconRight="sparkles">
            {t('Confirm Profile & Start Swiping')}
          </Button>
        </div>
      </div>
    </MobileLayout>
  );
}
