import type { WorkerOnboardingDraft } from '../context/OnboardingDraftContext';
import { WORKER_AVAILABILITY_TYPES } from './onboardingAvailability';
import type { CvResumeAutofillResult } from './cvResumeAutofillParser';

function syncAvailabilityFromString(raw: string | undefined): string[] {
  if (!raw?.trim()) return [];
  const lower = raw.toLowerCase();
  const out: string[] = [];
  for (const type of WORKER_AVAILABILITY_TYPES) {
    if (lower.includes(type.toLowerCase())) out.push(type);
  }
  if (out.length > 0) return out;

  if (lower.includes('full-time') || lower.includes('full time')) {
    out.push('Full Time');
  }
  if (lower.includes('part-time') || lower.includes('part time')) {
    out.push('Part Time');
  }
  if (
    lower.includes('casual') ||
    lower.includes('shift') ||
    lower.includes('flexible')
  ) {
    out.push('Casual / Shift');
  }
  return out;
}

export function applyCvAutofillToWorkerDraft(
  draft: WorkerOnboardingDraft,
  parsed: CvResumeAutofillResult,
): Partial<WorkerOnboardingDraft> {
  const skills = new Set(draft.skills);
  for (const s of parsed.matchedSuggestedSkills) skills.add(s);
  for (const s of parsed.extraSkillPhrases) skills.add(s);

  const availabilityTypes = syncAvailabilityFromString(parsed.availability);

  return {
    ...(parsed.firstName ? { firstName: parsed.firstName } : {}),
    ...(parsed.middleName ? { middleName: parsed.middleName } : {}),
    ...(parsed.lastName ? { lastName: parsed.lastName } : {}),
    ...(parsed.location ? { location: parsed.location } : {}),
    ...(parsed.availability ? { availability: parsed.availability } : {}),
    ...(availabilityTypes.length > 0 ? { availabilityTypes } : {}),
    skills: [...skills],
  };
}

export function countParsedCvFields(parsed: CvResumeAutofillResult): number {
  let count = 0;
  if (parsed.firstName?.trim()) count++;
  if (parsed.middleName?.trim()) count++;
  if (parsed.lastName?.trim()) count++;
  if (parsed.location?.trim()) count++;
  if (parsed.availability?.trim()) count++;
  count += parsed.matchedSuggestedSkills.length;
  count += parsed.extraSkillPhrases.length;
  return count;
}
