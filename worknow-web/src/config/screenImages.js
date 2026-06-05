import heroBack from '@/assets/screens/banani/heroimageback.jpg';
import heroFront from '@/assets/screens/banani/heroimagefront.jpg';
import appScreenshot1 from '@/assets/screens/banani/Appscreenshot1.jpg';
import appScreenshot2 from '@/assets/screens/banani/Appscreenshot2.jpg';
import appScreenshot3 from '@/assets/screens/banani/Appscreenshot3.jpg';
import appScreenshot4 from '@/assets/screens/banani/Appscreenshot4.jpg';

/** Banani-exported screenshots mapped by Image prompt (left → right for app row). */
export const PROMPT_IMAGES = {
  'mobile app swipe job card dark UI with pay and role info': {
    src: heroBack,
    objectPosition: 'center',
  },
  'mobile job matching app swipe interface dark pink UI showing worker profile card with name role and salary':
    { src: heroFront, objectPosition: 'center' },
  'dark mobile app screen showing job seeker profile with photo skills and availability toggle': {
    src: appScreenshot1,
    objectPosition: 'center top',
  },
  'dark pink mobile app swipe job card with match button showing employer and salary details': {
    src: appScreenshot2,
    objectPosition: 'center',
  },
  'dark mobile app chat screen with match celebration and scheduling messages pink UI': {
    src: appScreenshot3,
    objectPosition: 'center',
  },
  'dark mobile app employer dashboard showing candidate profiles with rating stars and filters': {
    src: appScreenshot4,
    objectPosition: 'center',
  },
};

export function resolvePromptImage(prompt) {
  if (!prompt) return null;
  const entry = PROMPT_IMAGES[prompt.trim()];
  if (!entry) return null;
  return typeof entry === 'string' ? { src: entry, objectPosition: 'center' } : entry;
}
