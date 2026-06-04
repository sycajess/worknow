import Image from '@global/Image';
import Icon from '@global/Icon';
import t from '@global/t';

export const displayName = 'Swipe Card';
export const shortDescription = 'Full-bleed visual swipe card for jobs or workers with Tinder overlay feel';

export default function SwipeCard({
  imagePrompt = 'A professional barista preparing coffee with modern equipment',
  title = 'Lead Barista',
  subtitle = 'Roasters & Co.',
  location = 'Downtown • 1.2 miles away',
  pay = '$24.50/hr',
  tags = ['Full-time', 'Immediate Start', 'Tips Included'],
  matchNote = 'Chat opens when you and the employer both like this same job.',
  isEmployerFlow = false
}) {
  return (
    <div className="relative flex-1 w-full bg-black rounded-3xl overflow-hidden border border-white/10 flex flex-col justify-end shadow-2xl h-[490px]">
      
      {/* Absolute Image Background */}
      <div className="absolute inset-0 z-0">
        <Image 
          ar="3:4" 
          prompt={imagePrompt} 
          className="w-full h-full object-cover opacity-80" 
        />
        {/* Much deeper dark overlay to guarantee readable text on any image */}
        <div className="absolute inset-0 bg-gradient-to-t from-black via-black/90 to-black/10 z-10" />
      </div>

      {/* Floating Action Buttons Overlay - Swipe Indicators */}
      <div className="absolute top-4 left-4 right-4 flex justify-between z-20">
        <div className="bg-red-500 text-white text-[11px] font-extrabold px-3.5 py-1.5 rounded-full uppercase tracking-wider shadow-xl flex items-center gap-1.5 border border-red-400/20">
          <Icon i="x" size={12} /> {t('Pass ❌')}
        </div>
        <div className={`text-black text-[11px] font-extrabold px-3.5 py-1.5 rounded-full uppercase tracking-wider shadow-xl flex items-center gap-1.5 border ${isEmployerFlow ? 'bg-green border-green-400/20 text-white' : 'bg-gold border-yellow-400/20 text-black'}`}>
          <Icon i="heart" size={12} className={isEmployerFlow ? 'fill-white' : 'fill-black'} /> {t('Like ❤️')}
        </div>
      </div>

      {/* Content Container with excellent contrast and layout separation */}
      <div className="relative z-20 p-5 flex flex-col gap-3.5">
        {/* Main Header Info */}
        <div className="space-y-1.5">
          <div className="flex items-center justify-between">
            <span className={`text-xs font-black uppercase tracking-wider px-3 py-1 rounded-full ${isEmployerFlow ? 'bg-green text-white shadow-md' : 'bg-gold text-black shadow-md'}`}>
              {pay}
            </span>
            <span className="text-xs text-white font-semibold flex items-center gap-1 bg-black/65 px-2.5 py-1 rounded-full border border-white/10 backdrop-blur-md">
              <Icon i="map-pin" size={12} className={isEmployerFlow ? 'text-green' : 'text-gold'} /> {location}
            </span>
          </div>
          
          <h2 className="text-xl font-black text-white font-headings tracking-tight leading-tight pt-1">
            {title}
          </h2>
          <p className="text-xs text-gray-300 font-bold flex items-center gap-1.5">
            <Icon i="briefcase" size={13} className={isEmployerFlow ? 'text-green' : 'text-gold'} />
            {subtitle}
          </p>
        </div>

        {/* Tags arranged with high contrast background badges */}
        <div className="flex flex-wrap gap-1">
          {tags.map((tag, i) => (
            <span key={i} className="text-[11px] font-bold px-2.5 py-0.5 bg-white/10 text-white rounded-full border border-white/15 backdrop-blur-sm shadow-sm">
              {tag}
            </span>
          ))}
        </div>

        {/* Match Note */}
        {matchNote && (
          <div className="p-2.5 bg-black/85 rounded-xl border border-white/10 text-[10px] text-gray-200 flex items-start gap-2 shadow-inner">
            <Icon i="info" size={12} className={`shrink-0 mt-0.5 ${isEmployerFlow ? 'text-green' : 'text-gold'}`} />
            <span className="leading-tight font-medium">{matchNote}</span>
          </div>
        )}

        {/* Swipe Action Controls Bottom Bar - 5 Iconic Tinder Buttons */}
        <div className="flex items-center justify-center gap-3.5 pt-1">
          
          {/* 1. Undo ↩️ (Smaller yellow-orange circular button) */}
          <button className="w-10 h-10 rounded-full bg-black/90 border border-amber-500/50 flex items-center justify-center text-amber-500 shadow-xl active:scale-95">
            <Icon i="rotate-ccw" size={18} />
          </button>

          {/* 2. Skip ❌ (Larger red circular button) */}
          <button className="w-13 h-13 rounded-full bg-black/90 border border-red-500 flex items-center justify-center text-red-500 shadow-xl active:scale-95">
            <Icon i="x" size={24} />
          </button>

          {/* 3. Boost ⚡ (Smaller purple circular button) */}
          <button className="w-10 h-10 rounded-full bg-black/90 border border-purple-500/50 flex items-center justify-center text-purple-500 shadow-xl active:scale-95">
            <Icon i="zap" size={18} />
          </button>

          {/* 4. Interested ❤️ (Larger active green/gold circular button) */}
          <button className={`w-13 h-13 rounded-full bg-black/90 border flex items-center justify-center shadow-xl active:scale-95 ${isEmployerFlow ? 'border-green text-green' : 'border-gold text-gold'}`}>
            <Icon i="heart" size={24} className={isEmployerFlow ? 'fill-green' : 'fill-gold'} />
          </button>

          {/* 5. Priority Match ⭐ (Smaller blue circular button) */}
          <button className="w-10 h-10 rounded-full bg-black/90 border border-blue-400/50 flex items-center justify-center text-blue-400 shadow-xl active:scale-95">
            <Icon i="star" size={18} />
          </button>

        </div>
      </div>
    </div>
  );
}
