import type { WorkerProfile } from '../domain/types';
import { PLACEHOLDER_IMAGES } from './placeholders';

export const MAX_SHOWCASE_PHOTOS = 6;

export type ShowcasePhotoCell = {
  uri: string | null;
  label: string;
  isPlaceholder: boolean;
};

const PLACEHOLDER_LABELS = [
  '☕ Latte Art',
  '⚙️ Station',
  '🥐 Pastry',
  '👋 Hospitality',
  '🔪 Clean',
  '💻 POS',
];

/** Gallery grid: saved Storage URLs first, then placeholders for empty slots. */
export function buildShowcasePhotoCells(profile: WorkerProfile | null): ShowcasePhotoCell[] {
  const saved = profile?.showcasePhotoUrls ?? [];
  const hero = profile?.photoUrl?.trim();
  const urls: string[] = [];
  if (hero) urls.push(hero);
  for (const u of saved) {
    const t = u.trim();
    if (t && !urls.includes(t)) urls.push(t);
  }

  return Array.from({ length: MAX_SHOWCASE_PHOTOS }, (_, i) => {
    const uri = urls[i] ?? null;
    return {
      uri,
      label: PLACEHOLDER_LABELS[i] ?? `Photo ${i + 1}`,
      isPlaceholder: uri == null,
    };
  });
}

export function placeholderUriForCell(index: number): string {
  const keys = [
    PLACEHOLDER_IMAGES.photoLatte,
    PLACEHOLDER_IMAGES.photoStation,
    PLACEHOLDER_IMAGES.photoPastry,
    PLACEHOLDER_IMAGES.photoHospitality,
    PLACEHOLDER_IMAGES.photoKitchen,
    PLACEHOLDER_IMAGES.photoPos,
  ];
  return keys[index] ?? PLACEHOLDER_IMAGES.photoLatte;
}
