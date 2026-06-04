// Banani export: Worker Profile
// screenId: 7dvZDZq3yJ78/screens/WorkerProfile.jsx
// genType: components

import Icon from '@global/Icon';
import t from '@global/t';
import WorkerNavBar from '@components/WorkerNavBar';
import Image from '@global/Image';

export const displayName = 'Worker Profile';
export const screenSize = 'mobile';

export default function WorkerProfile() {
  const showcasePhotos = [
    { prompt: 'A gorgeous microfoam latte art leaf design on espresso coffee', desc: '☕ Latte Art' },
    { prompt: 'A clean shiny modern espresso coffee machine with vapor steam', desc: '⚙️ Station Setup' },
    { prompt: 'Warm delicious chocolate croissants and pastries on a rustic tray', desc: '🥐 Pastry Prep' },
    { prompt: 'A friendly barista handing a coffee cup to a smiling customer', desc: '👋 Hospitality' },
    { prompt: 'A professional clean restaurant commercial kitchen prep table', desc: '🔪 Clean Station' },
    { prompt: 'A point of sale digital register screen in a modern busy cafe', desc: '💻 POS Systems' },
  ];

  const showcaseVideos = [
    { prompt: 'A close up of a barista pouring milk to create beautiful heart latte art', duration: '0:15' },
    { prompt: 'A busy morning coffee shop fast-paced barista workflow time lapse', duration: '1:00' },
    { prompt: 'A barista calibration dial-in process measuring ground beans weight', duration: '0:45' },
  ];

  return (
    <div className="mobile-screen bg-background text-foreground flex flex-col justify-between font-body relative min-h-[660px]">
      
      {/* Top Header */}
      <div className="px-5 py-4 border-b border-border/80 flex justify-between items-center bg-card-dark">
        <h1 className="text-xl font-extrabold text-foreground font-headings tracking-tight flex items-center gap-1.5">
          <span>My Profile 👤</span>
        </h1>
        <button className="text-xs font-bold bg-gold/10 text-gold border border-gold/30 px-3 py-1.5 rounded-full flex items-center gap-1">
          <Icon i="edit" size={12} />
          {t('Edit Profile')}
        </button>
      </div>

      {/* Main Profile Info Section */}
      <div className="flex-1 overflow-y-auto pb-6">
        
        {/* At the top, display a large square profile image with rounded corners as the main visual focus */}
        <div className="p-5 flex flex-col items-center">
          <div className="relative w-full aspect-square max-w-[280px] rounded-3xl overflow-hidden border-2 border-gold shadow-2xl bg-card">
            <Image ar="1:1" prompt="A professional friendly young Asian barista male with high quality lighting, warm look" className="w-full h-full object-cover" />
            
            {/* Live Indicator Overlay */}
            <div className="absolute top-4 right-4 bg-gold text-dark-bg text-xs font-extrabold px-2.5 py-1 rounded-full shadow flex items-center gap-1">
              <span className="w-2 h-2 rounded-full bg-emerald-500 animate-pulse" />
              {t('LIVE NOW 🚀')}
            </div>
          </div>

          {/* Directly underneath the image, show the user’s full name prominently */}
          <div className="text-center mt-4">
            <h2 className="text-2xl font-black text-white font-headings tracking-tight flex items-center justify-center gap-1.5">
              {t('Alex Chen ☕')}
            </h2>
            <p className="text-sm text-gold font-bold uppercase tracking-wider mt-0.5">{t('Experienced Specialty Barista')}</p>
            <p className="text-xs text-muted-foreground mt-1 flex items-center justify-center gap-1">
              <Icon i="map-pin" size={12} /> {t('SOMA, San Francisco • Within 8 miles 📍')}
            </p>
          </div>
        </div>

        {/* Media Gallery Section to showcase hospitality experience */}
        <div className="px-5 py-4 bg-card-dark/60 border-y border-border/50 space-y-4">
          <div>
            <h3 className="text-sm font-black text-white flex items-center gap-1.5">
              <span>My Hospitality Showcase 📸✨</span>
            </h3>
            <p className="text-xs text-muted-foreground mt-0.5">
              {t('Visual evidence of my high-quality barista & cashier experience.')}
            </p>
          </div>

          {/* Up to 6 Photos Grid */}
          <div className="space-y-2">
            <div className="flex justify-between items-center">
              <span className="text-[10px] font-bold text-muted-foreground uppercase tracking-wider">{t('Photos (6/6)')}</span>
              <span className="text-[10px] text-gold font-bold">{t('+ Upload Photo 📤')}</span>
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
              <span className="text-[10px] font-bold text-muted-foreground uppercase tracking-wider">{t('Videos & Shorts (3/3)')}</span>
              <span className="text-[10px] text-gold font-bold">{t('+ Upload Video 🎥')}</span>
            </div>
            <div className="grid grid-cols-3 gap-2">
              {showcaseVideos.map((video, i) => (
                <div key={i} className="relative aspect-video rounded-xl overflow-hidden bg-card border border-border/40 flex items-center justify-center">
                  <Image ar="16:9" prompt={video.prompt} className="absolute inset-0 w-full h-full object-cover opacity-60" />
                  <div className="absolute inset-0 bg-black/30" />
                  <div className="relative w-7 h-7 rounded-full bg-white/90 text-black flex items-center justify-center shadow-lg">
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
          
          {/* Ready to Work Toggle */}
          <div className="bg-gold/10 border border-gold/30 rounded-2xl p-4">
            <div className="flex justify-between items-start gap-3">
              <div className="space-y-1">
                <div className="flex items-center gap-1.5">
                  <span className="text-xs font-extrabold uppercase text-gold tracking-wider">{t('Ready to Work Now ⚡')}</span>
                  <span className="text-[10px] bg-gold text-dark-bg px-1.5 py-0.5 rounded font-extrabold">{t('LIVE')}</span>
                </div>
                <p className="text-xs text-foreground/90 leading-relaxed">
                  {t('Boost your profile for 48 hours — employers see you as available now.')}
                </p>
              </div>
              <div className="w-12 h-6 bg-gold/30 rounded-full p-0.5 flex items-center justify-end shrink-0 border border-gold/50">
                <div className="bg-gold w-5 h-5 rounded-full shadow-md" />
              </div>
            </div>
          </div>

          {/* Section: Skills */}
          <div className="bg-card border border-border/60 rounded-2xl p-4 space-y-3">
            <div className="flex justify-between items-center">
              <div className="flex items-center gap-2">
                <Icon i="sparkles" className="text-gold" size={16} />
                <h3 className="text-xs font-bold uppercase text-muted-foreground tracking-wider">{t('Skills & Certs')}</h3>
              </div>
              <a className="text-[11px] text-gold font-bold">{t('Manage')}</a>
            </div>
            <div className="flex flex-wrap gap-1.5">
              {['Latte Art ☕', 'Espresso calibration ⚙️', 'POS Cashier 💻', 'ServSafe Certified 🛡️', 'Customer Care 👋'].map((skill, index) => (
                <span key={index} className="text-xs bg-background border border-border/40 text-foreground/90 px-2.5 py-1 rounded-full font-medium">
                  {skill}
                </span>
              ))}
            </div>
          </div>

          {/* Section: Availability */}
          <div className="bg-card border border-border/60 rounded-2xl p-4 space-y-2">
            <div className="flex justify-between items-center">
              <div className="flex items-center gap-2">
                <Icon i="calendar" className="text-gold" size={16} />
                <h3 className="text-xs font-bold uppercase text-muted-foreground tracking-wider">{t('Availability')}</h3>
              </div>
              <a className="text-[11px] text-gold font-bold">{t('Set')}</a>
            </div>
            <div className="text-xs text-foreground/90 bg-background/50 p-3 rounded-xl border border-border/30 flex justify-between">
              <span>{t('🗓️ Mon - Fri • ⏰ 07:00 AM - 05:00 PM')}</span>
              <span className="text-gold font-semibold">{t('Active')}</span>
            </div>
          </div>

          {/* Section: Resume / CV */}
          <div className="bg-card border border-border/60 rounded-2xl p-4 space-y-2">
            <div className="flex justify-between items-center">
              <div className="flex items-center gap-2">
                <Icon i="file-text" className="text-gold" size={16} />
                <h3 className="text-xs font-bold uppercase text-muted-foreground tracking-wider">{t('Resume / CV')}</h3>
              </div>
              <a className="text-[11px] text-gold font-bold">{t('Update')}</a>
            </div>
            <div className="bg-background/50 p-3 rounded-xl border border-border/30 flex items-center justify-between text-xs text-foreground/90">
              <span className="flex items-center gap-2 font-semibold">
                <Icon i="check-circle" size={14} className="text-emerald-500" />
                {t('Alex_Chen_Barista_CV.pdf 📄')}
              </span>
            </div>
          </div>

          {/* Ratings & Reviews */}
          <div className="bg-card border border-border/60 rounded-2xl p-4 flex justify-between items-center">
            <div className="flex items-center gap-2">
              <Icon i="star" className="text-gold" size={16} />
              <div>
                <h3 className="text-xs font-bold uppercase text-muted-foreground tracking-wider">{t('Ratings & Reviews')}</h3>
                <p className="text-xs text-foreground/90 mt-0.5">{t('5.0 ★ (4 hospitality reviews) ⭐⭐⭐⭐⭐')}</p>
              </div>
            </div>
            <Icon i="chevron-right" size={16} className="text-muted-foreground" />
          </div>

          {/* Settings */}
          <div className="bg-card border border-border/60 rounded-2xl p-4 flex justify-between items-center">
            <div className="flex items-center gap-2">
              <Icon i="settings" className="text-muted-foreground" size={16} />
              <h3 className="text-xs font-bold uppercase text-foreground tracking-wider">{t('Settings & Preferences ⚙️')}</h3>
            </div>
            <Icon i="chevron-right" size={16} className="text-muted-foreground" />
          </div>

        </div>
      </div>

      {/* Bottom Floating Navigation Dock */}
      <WorkerNavBar activeTab="Profile" />
    </div>
  );
}
