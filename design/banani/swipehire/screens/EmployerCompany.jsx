// Banani export: Employer Company Profile
// screenId: 7dvZDZq3yJ78/screens/EmployerCompany.jsx
// genType: components

import Icon from '@global/Icon';
import t from '@global/t';
import EmployerNavBar from '@components/EmployerNavBar';
import Image from '@global/Image';

export const displayName = 'Employer Company Profile';
export const screenSize = 'mobile';

export default function EmployerCompany() {
  const showcasePhotos = [
    { prompt: 'A highly elegant busy third wave espresso bar counter interior design', desc: '☕ Main Bar' },
    { prompt: 'A premium coffee roaster machine roasting fresh coffee beans', desc: '🔥 Roastery' },
    { prompt: 'A cozy outdoor dining patio area with tables and plants', desc: '🪴 Patio Dining' },
    { prompt: 'A clean shiny stainless steel commercial kitchen prep area', desc: '🔪 Clean Kitchen' },
    { prompt: 'A group of friendly smiling cafe staff workers team photo', desc: '👥 Awesome Team' },
    { prompt: 'Delicious chocolate pastries cupcakes croissants in glass display', desc: '🥐 Food Display' },
  ];

  const showcaseVideos = [
    { prompt: 'A short tour showing the busy morning vibe at the cafe', duration: '0:30' },
    { prompt: 'Our master roaster explaining the specialty bean roasting process', duration: '1:15' },
    { prompt: 'An action shot of the fast paced kitchen serving weekend brunch', duration: '0:45' },
  ];

  return (
    <div className="mobile-screen bg-background text-foreground flex flex-col justify-between font-body relative min-h-[660px]">
      
      {/* Top Header */}
      <div className="px-5 py-4 border-b border-border/80 flex justify-between items-center bg-card-dark">
        <h1 className="text-xl font-extrabold text-foreground font-headings tracking-tight flex items-center gap-1.5">
          <span>Company Profile 🏢</span>
        </h1>
        <button className="text-xs font-bold bg-green/10 text-green border border-green/30 px-3 py-1.5 rounded-full flex items-center gap-1">
          <Icon i="edit" size={12} />
          {t('Edit Profile')}
        </button>
      </div>

      {/* Main Company Profile Section */}
      <div className="flex-1 overflow-y-auto pb-6">
        
        {/* At the top, display a large square profile image with rounded corners as the main visual focus */}
        <div className="p-5 flex flex-col items-center">
          <div className="relative w-full aspect-square max-w-[280px] rounded-3xl overflow-hidden border-2 border-green shadow-2xl bg-card">
            <Image ar="1:1" prompt="A professional premium espresso cafe brand logo design with wood texture" className="w-full h-full object-cover" />
            
            {/* Pro Indicator Overlay */}
            <div className="absolute top-4 right-4 bg-green text-dark-bg text-xs font-extrabold px-2.5 py-1 rounded-full shadow flex items-center gap-1">
              <span className="w-2 h-2 rounded-full bg-white animate-pulse" />
              {t('PRO MEMBER 🌟')}
            </div>
          </div>

          {/* Directly underneath the image, show the user’s full name prominently */}
          <div className="text-center mt-4">
            <h2 className="text-2xl font-black text-white font-headings tracking-tight flex items-center justify-center gap-1.5">
              {t('Artisanal Coffee Lab ☕')}
            </h2>
            <p className="text-sm text-green font-bold uppercase tracking-wider mt-0.5">{t('Specialty Coffee & Pastries')}</p>
            <p className="text-xs text-muted-foreground mt-1 flex items-center justify-center gap-1">
              <Icon i="map-pin" size={12} /> {t('SOMA, San Francisco • 3 Posted Jobs 📍')}
            </p>
          </div>
        </div>

        {/* Media Gallery Section to showcase hospitality experience / workspace venue */}
        <div className="px-5 py-4 bg-card-dark/60 border-y border-border/50 space-y-4">
          <div>
            <h3 className="text-sm font-black text-white flex items-center gap-1.5">
              <span>Our Workspace Gallery 📸✨</span>
            </h3>
            <p className="text-xs text-muted-foreground mt-0.5">
              {t('Take a virtual tour of our venue, kitchen, and premium work environment.')}
            </p>
          </div>

          {/* Up to 6 Photos Grid */}
          <div className="space-y-2">
            <div className="flex justify-between items-center">
              <span className="text-[10px] font-bold text-muted-foreground uppercase tracking-wider">{t('Photos (6/6)')}</span>
              <span className="text-[10px] text-green font-bold">{t('+ Add Venue Photo 📤')}</span>
            </div>
            <div className="grid grid-cols-3 gap-2">
              {showcasePhotos.map((photo, i) => (
                <div key={i} className="relative aspect-square rounded-xl overflow-hidden bg-card border border-border/40 group">
                  <Image ar="1:1" prompt={photo.prompt} className="w-full h-full object-cover" />
                  <div className="absolute bottom-0 inset-x-0 bg-black/75 py-1 px-1.5 text-[9px] text-white truncate text-center font-bold">
                    {photo.desc}
                  </div>
                </div>
              ))}
            </div>
          </div>

          {/* Up to 3 Videos Row */}
          <div className="space-y-2 pt-2">
            <div className="flex justify-between items-center">
              <span className="text-[10px] font-bold text-muted-foreground uppercase tracking-wider">{t('Video Tours (3/3)')}</span>
              <span className="text-[10px] text-green font-bold">{t('+ Add Video Tour 🎥')}</span>
            </div>
            <div className="grid grid-cols-3 gap-2">
              {showcaseVideos.map((video, i) => (
                <div key={i} className="relative aspect-video rounded-xl overflow-hidden bg-card border border-border/40 flex items-center justify-center">
                  <Image ar="16:9" prompt={video.prompt} className="absolute inset-0 w-full h-full object-cover opacity-60" />
                  <div className="absolute inset-0 bg-black/30" />
                  <div className="relative w-7 h-7 rounded-full bg-white text-black flex items-center justify-center shadow-lg">
                    <Icon i="play" size={12} className="fill-black translate-x-0.5 text-black" />
                  </div>
                  <span className="absolute bottom-1 right-1.5 bg-black/75 text-[8px] text-white font-mono px-1 rounded">
                    {video.duration}
                  </span>
                </div>
              ))}
            </div>
          </div>
        </div>

        {/* Rest of the details follow */}
        <div className="px-5 py-5 space-y-4">
          
          {/* Section: Company Info & Contact */}
          <div className="bg-card border border-border/60 rounded-2xl p-4 space-y-3">
            <div className="flex justify-between items-center">
              <div className="flex items-center gap-2">
                <Icon i="info" className="text-green" size={16} />
                <h3 className="text-xs font-bold uppercase text-muted-foreground tracking-wider">{t('Company Info 📝')}</h3>
              </div>
              <span className="text-[10px] text-muted-foreground">{t('Contact')}</span>
            </div>
            <p className="text-xs text-foreground/90 leading-relaxed bg-background/50 p-2.5 rounded-xl border border-border/30">
              {t('A premium third-wave coffee roaster located in SOMA. We focus on single-origin beans, precise extraction, and friendly guest experiences.')}
            </p>
            <div className="text-[11px] text-muted-foreground flex flex-col gap-1.5 pt-1">
              <div className="flex items-center gap-1.5">
                <Icon i="mail" size={12} className="text-green" />
                <span>hello@artisanalcoffeelab.com</span>
              </div>
              <div className="flex items-center gap-1.5">
                <Icon i="phone" size={12} className="text-green" />
                <span>(415) 555-0192</span>
              </div>
            </div>
          </div>

          {/* Section: Business Location */}
          <div className="bg-card border border-border/60 rounded-2xl p-4 space-y-2.5">
            <div className="flex items-center gap-2">
              <Icon i="map-pin" className="text-green" size={16} />
              <h3 className="text-xs font-bold uppercase text-muted-foreground tracking-wider">{t('Business Location 📍')}</h3>
            </div>
            <p className="text-xs text-foreground/95 bg-background/50 p-2.5 rounded-xl border border-border/30">
              {t('1240 Folsom St, San Francisco, CA 94103')}
            </p>
          </div>

          {/* Section: Active Jobs & Posted list fallback */}
          <div className="bg-card border border-border/60 rounded-2xl p-4 space-y-3">
            <div className="flex justify-between items-center">
              <div className="flex items-center gap-2">
                <Icon i="briefcase" className="text-green" size={16} />
                <h3 className="text-xs font-bold uppercase text-muted-foreground tracking-wider">{t('Active Jobs 💼')}</h3>
              </div>
              <a className="text-[11px] text-green font-bold">{t('View All')}</a>
            </div>
            
            <div className="p-3 bg-background/40 border border-dashed border-border rounded-xl text-center">
              <p className="text-xs text-muted-foreground font-medium mb-1">{t('No jobs posted yet')}</p>
              <p className="text-[11px] text-muted-foreground/80">{t('Tap Jobs tab to manage all postings 🎯')}</p>
            </div>
          </div>

          {/* Ratings & Reviews */}
          <div className="bg-card border border-border/60 rounded-2xl p-4 space-y-2">
            <div className="flex items-center gap-2">
              <Icon i="star" className="text-green" size={16} />
              <h3 className="text-xs font-bold uppercase text-muted-foreground tracking-wider">{t('Ratings & Reviews ⭐')}</h3>
            </div>
            <div className="p-3 bg-background/40 border border-dashed border-border rounded-xl text-center">
              <p className="text-xs text-muted-foreground font-medium mb-1">{t('No reviews yet')}</p>
              <p className="text-[11px] text-muted-foreground/80">{t('Reviews from workers appear here after completed shifts 💬')}</p>
            </div>
          </div>

          {/* Company Documents */}
          <div className="bg-card border border-border/60 rounded-2xl p-4 space-y-2">
            <div className="flex items-center gap-2">
              <Icon i="file-text" className="text-green" size={16} />
              <h3 className="text-xs font-bold uppercase text-muted-foreground tracking-wider">{t('Company Documents 📄')}</h3>
            </div>
            <div className="p-3 bg-background/40 border border-dashed border-border rounded-xl text-center">
              <p className="text-xs text-muted-foreground font-medium mb-1">{t('No documents yet')}</p>
              <p className="text-[11px] text-muted-foreground/80">{t('Use Edit at the top or Settings to add files.')}</p>
            </div>
          </div>

          {/* Settings */}
          <div className="bg-card border border-border/60 rounded-2xl p-4 space-y-2">
            <div className="flex items-center gap-2">
              <Icon i="settings" className="text-muted-foreground" size={16} />
              <h3 className="text-xs font-bold uppercase text-foreground tracking-wider">{t('Settings & Preferences ⚙️')}</h3>
            </div>
            <div className="flex flex-col gap-2 text-xs text-foreground/90 pt-1">
              <div className="flex justify-between items-center p-2.5 bg-background/40 rounded-xl border border-border/20">
                <span>{t('Account & Preferences')}</span>
                <Icon i="chevron-right" size={12} className="text-muted-foreground" />
              </div>
              <div className="flex justify-between items-center p-2.5 bg-background/40 rounded-xl border border-border/20 text-red-400">
                <span>{t('Sign Out 👋')}</span>
                <Icon i="log-out" size={12} className="text-red-400" />
              </div>
            </div>
          </div>

        </div>
      </div>

      {/* Floating Dock style navigation bar */}
      <EmployerNavBar activeTab="Company" />
    </div>
  );
}
