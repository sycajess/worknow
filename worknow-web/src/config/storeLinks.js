export const APP_STORE_URL = '';
export const GOOGLE_PLAY_URL = '';

export function openStore(platform) {
  const url = platform === 'ios' ? APP_STORE_URL : GOOGLE_PLAY_URL;
  if (url) {
    window.open(url, '_blank', 'noopener,noreferrer');
  }
}

export function detectPlatform() {
  const ua = navigator.userAgent || '';
  if (/iPad|iPhone|iPod/.test(ua)) return 'ios';
  if (/Android/i.test(ua)) return 'android';
  return 'other';
}
