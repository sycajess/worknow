import AsyncStorage from '@react-native-async-storage/async-storage';
import {
  BUNDLED_HOSPITALITY_SKILLS,
  type HospitalitySkill,
  mergeSkillLists,
  parseSkillEntry,
} from '../domain/hospitalitySkill';

const STORAGE_KEY = 'hospitality_skills_catalog_v1';

let memoryCatalog: HospitalitySkill[] = [...BUNDLED_HOSPITALITY_SKILLS];
let warmPromise: Promise<void> | null = null;

export function getHospitalitySkillsCatalog(): HospitalitySkill[] {
  return memoryCatalog;
}

export async function warmHospitalitySkillsCatalog(): Promise<void> {
  if (warmPromise) return warmPromise;
  warmPromise = (async () => {
    try {
      const raw = await AsyncStorage.getItem(STORAGE_KEY);
      if (raw) {
        const parsed = JSON.parse(raw) as unknown[];
        if (Array.isArray(parsed) && parsed.length > 0) {
          const cached = parsed.map(parseSkillEntry).filter((s): s is HospitalitySkill => s != null);
          if (cached.length > 0) {
            memoryCatalog = mergeSkillLists(cached);
          }
        }
      }
    } catch {
      /* keep bundled */
    }

    const apiBase = (process.env.EXPO_PUBLIC_API_BASE_URL ?? '').trim();
    if (apiBase && !apiBase.includes('.local')) {
      try {
        const uri = new URL('/v1/taxonomy/hospitality-skills', apiBase);
        const res = await fetch(uri.toString(), {
          headers: { Accept: 'application/json' },
        });
        if (res.ok) {
          const body = (await res.json()) as { skills?: unknown[] };
          const fromApi = (body.skills ?? [])
            .map(parseSkillEntry)
            .filter((s): s is HospitalitySkill => s != null);
          if (fromApi.length > 0) {
            memoryCatalog = mergeSkillLists(fromApi);
          }
        }
      } catch {
        /* offline */
      }
    }

    await AsyncStorage.setItem(STORAGE_KEY, JSON.stringify(memoryCatalog));
  })();
  return warmPromise;
}
