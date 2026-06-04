// Banani export: WorkNow Sign In
// screenId: UlzpRvXrPS_g/screens/Login.jsx
// genType: components

import React from 'react';
import Icon from '@global/Icon';
import MobileLayout from '@components/MobileLayout';
import InputField from '@components/InputField';
import Button from '@components/Button';

export const displayName = 'WorkNow Sign In';
export const screenSize = 'mobile';

export default function LoginScreen() {
  return (
    <MobileLayout title="" showBackButton={true}>
      <div className="flex-1 flex flex-col justify-between py-2">
        {/* Top Header */}
        <div className="mt-4">
          <h1 className="text-3xl font-black text-white tracking-tight font-headings">
            {t('Welcome Back')}
          </h1>
          <p className="text-xs text-muted-foreground mt-1.5">
            {t('Sign in to resume swiping for hospitality roles or matching candidates.')}
          </p>
        </div>

        {/* Credentials Form */}
        <div className="flex flex-col gap-4 my-6">
          <InputField 
            label={t('Email Address')} 
            placeholder={t('yourname@hospitality.com')} 
            icon="mail" 
          />
          <InputField 
            label={t('Password')} 
            placeholder={t('••••••••••••')} 
            icon="lock" 
            rightIcon="eye"
          />
          
          {/* Remember Me Checkbox & Forgot Password */}
          <div className="flex justify-between items-center px-0.5">
            <div className="flex items-center gap-2">
              <div className="w-4 h-4 rounded border border-primary flex items-center justify-center bg-primary/10">
                <Icon i="check" size={10} className="text-primary" />
              </div>
              <span className="text-xs text-muted-foreground font-semibold">
                {t('Remember me')}
              </span>
            </div>
            
            <a className="text-xs font-semibold text-muted-foreground hover:text-white">
              {t('Forgot password?')}
            </a>
          </div>
        </div>

        {/* Action Buttons */}
        <div className="flex flex-col gap-3">
          <Button variant="primary">
            {t('Sign In')}
          </Button>

          <div className="flex items-center gap-3 my-1">
            <div className="h-[1px] bg-border flex-1" />
            <span className="text-[10px] text-muted-foreground uppercase font-bold tracking-wider">{t('or sign in with')}</span>
            <div className="h-[1px] bg-border flex-1" />
          </div>

          {/* Google Sign In option */}
          <button className="flex items-center justify-center gap-2.5 bg-input border border-border rounded-lg py-3 text-xs text-white font-bold w-full">
            <Icon i="chrome" size={16} className="text-red-400" />
            <span>{t('Continue with Google')}</span>
          </button>

          {/* Redirect to sign up */}
          <div className="text-center mt-3">
            <span className="text-xs text-muted-foreground">
              {t("Don't have an account?")}{' '}
            </span>
            <a className="text-xs font-bold text-primary underline">
              {t('Create Account')}
            </a>
          </div>
        </div>
      </div>
    </MobileLayout>
  );
}
