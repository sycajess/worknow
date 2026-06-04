import React from 'react';
import Icon from '@global/Icon';

export const displayName = 'Tinder Swipe Card';
export const shortDescription = 'Premium card designed exactly like the reference UI with real image integration';

export default function SwipeCard({
  type = 'worker',
  name = 'Sienna Davis',
  role = 'Premium Event Mixologist',
  pay = '$32 / hr',
  distanceValue = '1.2 miles',
  distanceSub = 'away',
  matchScore = '98%',
  experience = '4 years exp • 5.0 ★',
  readyNow = true,
  videoBadge = true,
  tags = ['Flair', 'VIP Banquets', 'Mixology'],
  className = '',
}) {
  const imageUrl = "https://firebasestorage.googleapis.com/v0/b/banani-prod.appspot.com/o/reference-images%2F9b50e78a-72fc-455a-bd18-ad83fc1435d6?alt=media&token=5d13b83b-5d87-4104-b0be-78c6a26f058b";

  return (
    <div className={`relative w-full aspect-[3/4] rounded-3xl overflow-hidden bg-black border border-white/10 shadow-2xl flex flex-col justify-end select-none ${className}`}>
      {/* Background Image exactly from firebase storage reference */}
      <img 
        src={imageUrl} 
        alt={name} 
        className="absolute inset-0 w-full h-full object-cover z-0" 
      />

      {/* Dark vignette overlay to make the overlay items look identical to reference */}
      <div className="absolute inset-0 bg-gradient-to-t from-black via-transparent to-black/40 z-10" />

      {/* Header Badges Overlay */}
      <div className="absolute top-4 left-4 right-4 flex justify-between items-center z-20">
        {readyNow && (
          <div className="flex items-center gap-1.5 text-[10px] font-black text-white tracking-widest uppercase bg-black/30 backdrop-blur-md px-2.5 py-1 rounded-full border border-white/5">
            <span className="w-2 h-2 rounded-full bg-accent-teal shadow-lg shadow-accent-teal/50" />
            <span>{t('READY TO WORK NOW')}</span>
          </div>
        )}
        {videoBadge && (
          <div className="bg-black/60 backdrop-blur-md text-white font-bold text-[10px] px-2.5 py-1 rounded-full flex items-center gap-1.5 border border-white/10">
            <Icon i="video" size={10} className="text-primary" />
            <span>{t('0:15 Intro')}</span>
          </div>
        )}
      </div>

      {/* Card Information & Stats Overlay */}
      <div className="p-4 z-20 flex flex-col gap-3.5">
        
        {/* Name & Title */}
        <div>
          <div className="flex items-center gap-1.5">
            <h3 className="text-2xl font-black text-white tracking-tight leading-none font-headings">
              {name}
            </h3>
            <span className="w-4 h-4 bg-accent-teal text-black rounded-full flex items-center justify-center p-0.5">
              <Icon i="check" size={10} className="font-bold text-black" />
            </span>
          </div>
          <p className="text-xs font-semibold text-muted-foreground/90 mt-1">
            {role}
          </p>
        </div>

        {/* Core Stats Bar exactly like reference image */}
        <div className="grid grid-cols-3 gap-2 py-3 px-3.5 bg-black/50 backdrop-blur-lg rounded-2xl border border-white/10 text-center">
          <div>
            <span className="block text-[9px] text-muted-foreground uppercase font-extrabold tracking-wider">{t('PAY')}</span>
            <span className="text-sm font-black text-accent-teal mt-0.5 block">{pay}</span>
          </div>
          <div className="border-x border-white/10">
            <span className="block text-[9px] text-muted-foreground uppercase font-extrabold tracking-wider">{t('DISTANCE')}</span>
            <span className="text-xs font-black text-white mt-0.5 block leading-tight">{distanceValue} <span className="block text-[9px] text-muted-foreground/80 font-semibold">{distanceSub}</span></span>
          </div>
          <div>
            <span className="block text-[9px] text-muted-foreground uppercase font-extrabold tracking-wider">{t('MATCH SCORE')}</span>
            <span className="text-sm font-black text-primary mt-0.5 block">{matchScore}</span>
          </div>
        </div>

        {/* Skill Tags pill badges */}
        <div className="flex flex-wrap gap-2">
          {tags.map((tag, idx) => (
            <span key={idx} className="bg-black/40 text-white/90 text-[10px] px-3 py-1 rounded-full font-bold border border-white/10">
              {tag}
            </span>
          ))}
        </div>

        {/* Footer Details */}
        <div className="flex items-center justify-between text-xs text-muted-foreground pt-2.5 border-t border-white/5">
          <span className="flex items-center gap-1.5">
            <Icon i="star" size={12} className="text-yellow-400 fill-yellow-400" />
            <span className="font-bold text-white text-[11px]">{experience}</span>
          </span>
          <span className="text-[10px] text-primary font-black uppercase tracking-wider">
            {type === 'worker' ? t('CANDIDATE') : t('JOB')}
          </span>
        </div>

      </div>
    </div>
  );
}
