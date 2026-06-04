import { PLACEHOLDER_IMAGES } from './placeholders';

type PlaceholderKey = keyof typeof PLACEHOLDER_IMAGES;

/** Prefer a saved URL; otherwise use a Banani-style Unsplash fallback. */
export function resolveMediaUri(
  saved: string | null | undefined,
  fallback: PlaceholderKey,
): string {
  const trimmed = saved?.trim();
  return trimmed ? trimmed : PLACEHOLDER_IMAGES[fallback];
}

/** Up to `count` gallery cells: real URLs first, then distinct placeholders. */
export function buildGalleryUris(
  saved: (string | null | undefined)[],
  fallback: PlaceholderKey,
  count = 4,
): string[] {
  const uniq: string[] = [];
  for (const raw of saved) {
    const u = raw?.trim();
    if (u && !uniq.includes(u)) uniq.push(u);
  }
  const fallbacks = [
    PLACEHOLDER_IMAGES[fallback],
    PLACEHOLDER_IMAGES.photoLatte,
    PLACEHOLDER_IMAGES.photoStation,
    PLACEHOLDER_IMAGES.photoPastry,
  ];
  while (uniq.length < count) {
    const next = fallbacks[uniq.length % fallbacks.length];
    if (!uniq.includes(next)) uniq.push(next);
    else break;
  }
  return uniq.slice(0, count);
}
