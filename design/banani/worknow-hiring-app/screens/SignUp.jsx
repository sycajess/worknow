// Banani export: WorkNow Sign Up
// screenId: UlzpRvXrPS_g/screens/SignUp.jsx
// genType: components

import React from 'react';
import Icon from '@global/Icon';
import MobileLayout from '@components/MobileLayout';
import InputField from '@components/InputField';
import Button from '@components/Button';

export const displayName = 'WorkNow Sign Up';
export const screenSize = 'mobile';

export default function SignUpScreen() {
  return (
    <MobileLayout title="" showBackButton={true}>
      <div className="flex-1 flex flex-col justify-between py-2">
        {/* Header Title */}
        <div className="mt-4">
          <span className="text-xs font-bold text-accent-teal uppercase tracking-widest block mb-0.5">
            {t('Get Started')}
          </span>
          <h1 className="text-2xl font-black text-white tracking-tight leading-none font-headings">
            {t('Create Your Profile')}
          </h1>
          <p className="text-xs text-muted-foreground mt-1">
            {t('Join the fastest matching hospitality platform today.')}
          </p>
        </div>

        {/* Form Fields container */}
        <div className="flex flex-col gap-3.5 my-5">
          <div className="grid grid-cols-2 gap-3">
            <InputField 
              label={t('First Name')} 
              placeholder={t('Alex')} 
              icon="user" 
            />
            <InputField 
              label={t('Middle Name (Optional)')} 
              placeholder={t('Lee')} 
              icon="user" 
            />
          </div>

          <InputField 
            label={t('Last Name')} 
            placeholder={t('Johnson')} 
            icon="user" 
          />

          <InputField 
            label={t('Email address')} 
            placeholder={t('alex@example.com')} 
            icon="mail" 
          />

          <InputField 
            label={t('Password')} 
            placeholder={t('Min 8 characters')} 
            icon="lock" 
            rightIcon="eye"
          />

          {/* Terms checkbox */}
          <div className="flex items-start gap-2.5 mt-1 bg-input/30 p-2.5 rounded-lg border border-border/40">
            <div className="w-4 h-4 rounded border border-primary flex items-center justify-center bg-primary/10 mt-0.5 flex-shrink-0">
              <Icon i="check" size={10} className="text-primary" />
            </div>
            <p className="text-[10px] text-muted-foreground leading-normal">
              {t('I agree to the WorkNow terms of service, cookies policies, and mandatory pay transparent disclosures.')}
            </p>
          </div>
        </div>

        {/* Action button */}
        <div className="flex flex-col gap-3">
          <Button variant="primary" iconRight="arrow-right">
            {t('Create Account')}
          </Button>

          <div className="flex items-center gap-3 my-0.5">
            <div className="h-[1px] bg-border flex-1" />
            <span className="text-[10px] text-muted-foreground uppercase font-bold tracking-wider">{t('or register with')}</span>
            <div className="h-[1px] bg-border flex-1" />
          </div>

          {/* Google signup option */}
          <button className="flex items-center justify-center gap-2 bg-input border border-border rounded-lg py-2.5 text-xs text-white font-semibold w-full">
            <Icon i="chrome" size={14} className="text-red-400" />
            <span>{t('Sign Up with Google')}</span>
          </button>

          {/* Already have an account */}
          <div className="text-center mt-2">
            <span className="text-xs text-muted-foreground">
              {t('Already registered?')}{' '}
            </span>
            <a className="text-xs font-bold text-primary underline">
              {t('Log In')}
            </a>
          </div>
        </div>
      </div>
    </MobileLayout>
  );
}
