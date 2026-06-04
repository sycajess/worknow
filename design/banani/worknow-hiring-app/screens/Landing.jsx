// Banani export: WorkNow Landing Page
// screenId: UlzpRvXrPS_g/screens/Landing.jsx
// genType: components

import React from 'react';
import Icon from '@global/Icon';
import Image from '@global/Image';
import Button from '@components/Button';
import SwipeCard from '@components/SwipeCard';

export const displayName = 'WorkNow Landing Page';
export const screenSize = 'desktop';

export default function LandingScreen() {
  return (
    <div className="bg-background text-foreground min-h-screen font-body selection:bg-primary selection:text-white overflow-hidden">
      {/* Header / Navbar */}
      <header className="border-b border-border bg-background/80 backdrop-blur-md sticky top-0 z-50">
        <div className="max-w-7xl mx-auto px-8 h-20 flex items-center justify-between">
          <div className="flex items-center gap-2.5">
            <div className="w-10 h-10 rounded-xl bg-gradient-to-tr from-primary to-accent-teal flex items-center justify-center shadow-lg shadow-primary/20">
              <Icon i="sparkles" className="text-white" size={20} />
            </div>
            <div>
              <span className="text-xl font-extrabold tracking-tight text-white block">WorkNow</span>
              <span className="text-[10px] text-accent-teal uppercase tracking-widest font-black block">Swipe. Match. Work.</span>
            </div>
          </div>

          <nav className="hidden md:flex items-center gap-8 text-sm font-semibold text-muted-foreground">
            <a className="text-white">{t('Home')}</a>
            <a>{t('For Workers')}</a>
            <a>{t('For Employers')}</a>
            <a>{t('Success Stories')}</a>
            <a>{t('Pricing')}</a>
          </nav>

          <div className="flex items-center gap-4">
            <a className="text-sm font-bold text-white px-4 py-2">{t('Log In')}</a>
            <Button variant="primary" className="!w-auto !py-2.5 !px-5 rounded-md text-xs uppercase tracking-wider">
              {t('Get Started')}
            </Button>
          </div>
        </div>
      </header>

      {/* Hero Section */}
      <section className="relative pt-16 pb-24 px-8 max-w-7xl mx-auto grid grid-cols-12 gap-12 items-center">
        {/* Glow Effects */}
        <div className="absolute top-20 left-1/4 -translate-x-1/2 w-96 h-96 bg-primary/10 rounded-full blur-3xl pointer-events-none" />
        <div className="absolute bottom-10 right-10 w-96 h-96 bg-accent-teal/10 rounded-full blur-3xl pointer-events-none" />

        <div className="col-span-7 flex flex-col gap-6 relative z-10">
          <div className="inline-flex items-center gap-2 bg-muted/60 border border-carbon-border px-3.5 py-1.5 rounded-full w-fit">
            <span className="w-2 h-2 rounded-full bg-primary animate-pulse" />
            <span className="text-xs font-semibold text-muted-foreground tracking-wide">
              {t('The Tinder for Recruitment is Here')}
            </span>
          </div>

          <h1 className="text-4xl lg:text-5xl font-black tracking-tight text-white leading-[1.1] font-headings">
            {t('Job Hunting & Hiring')} <br />
            <span className="text-transparent bg-clip-text bg-gradient-to-r from-primary to-accent-teal">
              {t('Made Instantly Simple')}
            </span>
          </h1>

          <p className="text-lg text-muted-foreground max-w-xl leading-relaxed">
            {t('Ditch the endless applications, cover letters, and silent rejection. WorkNow brings dating-app speed to careers. Workers swipe for jobs. Employers swipe for talent. Mutual Like? It’s a Match.')}
          </p>

          <div className="flex items-center gap-4 mt-2">
            <Button variant="primary" className="!w-fit !px-8 py-4 text-base" iconRight="arrow-right">
              {t('Start Swiping Now')}
            </Button>
            <Button variant="outline" className="!w-fit !px-6 py-4 text-base text-muted-foreground hover:text-white">
              {t('How It Works')}
            </Button>
          </div>

          {/* Quick Metrics */}
          <div className="grid grid-cols-3 gap-6 pt-8 mt-4 border-t border-carbon-border">
            <div>
              <span className="block text-2xl font-black text-white">{'< 5 mins'}</span>
              <span className="text-xs text-muted-foreground">{t('Profile setup time')}</span>
            </div>
            <div>
              <span className="block text-2xl font-black text-accent-teal">{'< 10 swipes'}</span>
              <span className="text-xs text-muted-foreground">{t('Average to first Match')}</span>
            </div>
            <div>
              <span className="block text-2xl font-black text-primary">{'< 10 mins'}</span>
              <span className="text-xs text-muted-foreground">{t('Shift or interview scheduled')}</span>
            </div>
          </div>
        </div>

        {/* Swipe Card Preview Mockup */}
        <div className="col-span-5 flex justify-center relative">
          <div className="relative w-full max-w-[340px]">
            {/* Background card stacks to give Tinder feeling */}
            <div className="absolute inset-0 bg-carbon-card border border-carbon-border rounded-xl translate-x-4 translate-y-4 rotate-3 opacity-40 scale-95" />
            <div className="absolute inset-0 bg-carbon-card border border-carbon-border rounded-xl -translate-x-2 translate-y-2 -rotate-2 opacity-60 scale-98" />
            
            <div className="relative z-10">
              <SwipeCard 
                type="worker"
                name="Sienna Davis"
                role="Premium Event Mixologist"
                pay="$32 / hr"
                distance="1.2 miles away"
                experience="4 years exp • 5.0 ★"
                imagePrompt="A high-end cocktail mixologist smiling proudly at a beautiful modern bar"
                tags={['Flair', 'VIP Banquets', 'Mixology']}
              />
            </div>

            {/* Simulated swipe overlay action buttons */}
            <div className="absolute -bottom-6 left-1/2 -translate-x-1/2 flex items-center gap-4 z-20">
              <button className="w-12 h-12 rounded-full bg-carbon-card border border-carbon-border flex items-center justify-center text-red-500 shadow-xl">
                <Icon i="x" size={20} />
              </button>
              <button className="w-14 h-14 rounded-full bg-gradient-to-tr from-primary to-[#ff6b8b] flex items-center justify-center text-white shadow-xl">
                <Icon i="heart" size={24} />
              </button>
              <button className="w-12 h-12 rounded-full bg-carbon-card border border-carbon-border flex items-center justify-center text-accent-teal shadow-xl">
                <Icon i="star" size={20} />
              </button>
            </div>
          </div>
        </div>
      </section>

      {/* Trust & Features Bento Grid */}
      <section className="bg-carbon-card/50 border-y border-carbon-border py-20 px-8">
        <div className="max-w-7xl mx-auto">
          <div className="text-center max-w-2xl mx-auto mb-16">
            <span className="text-xs font-bold text-primary uppercase tracking-widest block mb-2">{t('Core Principles')}</span>
            <h2 className="text-3xl font-extrabold tracking-tight text-white font-headings">
              {t('Eliminating Traditional Hiring Friction')}
            </h2>
            <p className="text-sm text-muted-foreground mt-3">
              {t('A faster, transparent, and direct recruitment ecosystem tailored for fast-paced hospitality, retail, and care roles.')}
            </p>
          </div>

          <div className="grid grid-cols-1 md:grid-cols-3 gap-8">
            <div className="bg-carbon-card border border-carbon-border p-8 rounded-xl flex flex-col gap-4">
              <div className="w-12 h-12 rounded-lg bg-primary/10 flex items-center justify-center text-primary">
                <Icon i="zap" size={24} />
              </div>
              <h3 className="text-lg font-bold text-white">{t('Speed Over Process')}</h3>
              <p className="text-sm text-muted-foreground leading-relaxed">
                {t('No cover letters, no application delays, no ghosting. Direct swipes lead to instant mutual decisions in minutes.')}
              </p>
            </div>

            <div className="bg-carbon-card border border-carbon-border p-8 rounded-xl flex flex-col gap-4">
              <div className="w-12 h-12 rounded-lg bg-accent-teal/10 flex items-center justify-center text-accent-teal">
                <Icon i="eye" size={24} />
              </div>
              <h3 className="text-lg font-bold text-white">{t('Radical Transparency')}</h3>
              <p className="text-sm text-muted-foreground leading-relaxed">
                {t('Pay rates, hours, expected tasks, and distances are mandatory on all job cards. Know exactly what you get up front.')}
              </p>
            </div>

            <div className="bg-carbon-card border border-carbon-border p-8 rounded-xl flex flex-col gap-4">
              <div className="w-12 h-12 rounded-lg bg-orange-500/10 flex items-center justify-center text-orange-500">
                <Icon i="message-square" size={24} />
              </div>
              <h3 className="text-lg font-bold text-white">{t('Direct Chat Post-Match')}</h3>
              <p className="text-sm text-muted-foreground leading-relaxed">
                {t('As soon as both swipe right, chat opens immediately to coordinate interviews, trial shifts, and onboarding.')}
              </p>
            </div>
          </div>
        </div>
      </section>

      {/* Dual Side Experience (Worker vs Employer) */}
      <section className="py-24 px-8 max-w-7xl mx-auto">
        <div className="grid grid-cols-1 lg:grid-cols-2 gap-16">
          {/* Worker Perspective */}
          <div className="bg-gradient-to-b from-background to-carbon-card p-10 rounded-2xl border border-carbon-border/60 flex flex-col gap-6">
            <div className="inline-flex bg-primary/10 text-primary text-xs font-bold px-3 py-1 rounded-full w-fit uppercase tracking-widest">
              {t('FOR THE WORKER')}
            </div>
            <h3 className="text-2xl font-extrabold text-white font-headings">{t('Find Shifts Near You, Instantly Paid')}</h3>
            <ul className="flex flex-col gap-4 text-sm text-muted-foreground">
              <li className="flex items-start gap-3">
                <Icon i="check-circle" className="text-accent-teal mt-0.5 flex-shrink-0" size={16} />
                <span>{t('Build a profile under 5 minutes with short video and photo intros.')}</span>
              </li>
              <li className="flex items-start gap-3">
                <Icon i="check-circle" className="text-accent-teal mt-0.5 flex-shrink-0" size={16} />
                <span>{t('Toggle "Ready to Work Now" for 48-hour priority visibility to matching local employers.')}</span>
              </li>
              <li className="flex items-start gap-3">
                <Icon i="check-circle" className="text-accent-teal mt-0.5 flex-shrink-0" size={16} />
                <span>{t('See guaranteed hourly pay, distances, and reviews before swiping.')}</span>
              </li>
            </ul>
            <div className="mt-4 pt-4 border-t border-carbon-border flex items-center justify-between">
              <span className="text-xs text-muted-foreground">{t('Ready to swipe?')}</span>
              <a className="text-sm font-bold text-primary flex items-center gap-1">
                {t('Register as Worker')} <Icon i="arrow-right" size={14} />
              </a>
            </div>
          </div>

          {/* Employer Perspective */}
          <div className="bg-gradient-to-b from-background to-carbon-card p-10 rounded-2xl border border-carbon-border/60 flex flex-col gap-6">
            <div className="inline-flex bg-accent-teal/10 text-accent-teal text-xs font-bold px-3 py-1 rounded-full w-fit uppercase tracking-widest">
              {t('FOR THE EMPLOYER')}
            </div>
            <h3 className="text-2xl font-extrabold text-white font-headings">{t('Staff Your Shift In Ten Minutes')}</h3>
            <ul className="flex flex-col gap-4 text-sm text-muted-foreground">
              <li className="flex items-start gap-3">
                <Icon i="check-circle" className="text-primary mt-0.5 flex-shrink-0" size={16} />
                <span>{t('Post shifts or permanent roles easily with transparent schedule definitions.')}</span>
              </li>
              <li className="flex items-start gap-3">
                <Icon i="check-circle" className="text-primary mt-0.5 flex-shrink-0" size={16} />
                <span>{t('Swipe through active candidates based on skills, verified rating reviews and real-time availability.')}</span>
              </li>
              <li className="flex items-start gap-3">
                <Icon i="check-circle" className="text-primary mt-0.5 flex-shrink-0" size={16} />
                <span>{t('Avoid application backlog. Directly talk to premium candidates immediately after the Match.')}</span>
              </li>
            </ul>
            <div className="mt-4 pt-4 border-t border-carbon-border flex items-center justify-between">
              <span className="text-xs text-muted-foreground">{t('Need staff immediately?')}</span>
              <a className="text-sm font-bold text-accent-teal flex items-center gap-1">
                {t('Post a Job Role')} <Icon i="arrow-right" size={14} />
              </a>
            </div>
          </div>
        </div>
      </section>

      {/* Footer */}
      <footer className="border-t border-carbon-border bg-black py-12 px-8">
        <div className="max-w-7xl mx-auto flex flex-col md:flex-row justify-between items-center gap-6">
          <div className="flex items-center gap-2.5">
            <div className="w-8 h-8 rounded-lg bg-primary flex items-center justify-center">
              <Icon i="sparkles" className="text-white" size={16} />
            </div>
            <span className="text-base font-extrabold text-white tracking-tight">{t('WorkNow')}</span>
          </div>
          <span className="text-xs text-muted-foreground">
            {t('© 2025 WorkNow Inc. Fast-track recruitment built for modern work forces.')}
          </span>
        </div>
      </footer>
    </div>
  );
}
