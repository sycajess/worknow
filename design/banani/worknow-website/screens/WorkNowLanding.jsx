// WorkNow Landing Page
export const displayName = 'WorkNow Landing Page';
export const screenSize = 'desktop';

import NavBar from '@components/NavBar';
import HeroSection from '@components/HeroSection';
import StatsBar from '@components/StatsBar';
import FeaturesSection from '@components/FeaturesSection';
import HowItWorksSection from '@components/HowItWorksSection';
import AppScreenshotsSection from '@components/AppScreenshotsSection';
import FAQSection from '@components/FAQSection';
import DownloadCTASection from '@components/DownloadCTASection';
import TermsSection from '@components/TermsSection';
import PrivacySection from '@components/PrivacySection';
import Footer from '@components/Footer';

export default function WorkNowLanding() {
  return (
    <div className="bg-background font-body">
      <NavBar />
      <HeroSection />
      <StatsBar />
      <FeaturesSection />
      <HowItWorksSection />
      <AppScreenshotsSection />
      <FAQSection />
      <DownloadCTASection />
      <TermsSection />
      <PrivacySection />
      <Footer />
    </div>
  );
}
