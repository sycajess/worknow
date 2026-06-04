import type { WorkerOnboardingDraft } from '../context/OnboardingDraftContext';
import type { WorkerProfile } from '../domain/types';

export function workerProfileFromOnboardingDraft(
  uid: string,
  draft: WorkerOnboardingDraft,
  existing?: WorkerProfile | null,
): WorkerProfile {
  const now = new Date();
  const roleList = draft.roleInterests
    .split(',')
    .map((s) => s.trim())
    .filter(Boolean);
  return {
    uid,
    firstName: draft.firstName.trim() || existing?.firstName || '',
    middleName: draft.middleName.trim() || existing?.middleName || '',
    lastName: draft.lastName.trim() || existing?.lastName || '',
    roleInterests: roleList.length ? roleList : (existing?.roleInterests ?? []),
    skills: draft.skills.length ? draft.skills : (existing?.skills ?? []),
    availability: draft.availability.trim() || existing?.availability || '',
    location: draft.location.trim() || existing?.location || '',
    photoUrl: existing?.photoUrl ?? null,
    videoUrl: existing?.videoUrl ?? null,
    showcasePhotoUrls: existing?.showcasePhotoUrls ?? [],
    showcaseVideoUrls: existing?.showcaseVideoUrls ?? [],
    documents: existing?.documents ?? [],
    isReadyNow: existing?.isReadyNow ?? false,
    activatedAt: existing?.activatedAt ?? null,
    expiresAt: existing?.expiresAt ?? null,
    createdAt: existing?.createdAt ?? now,
    updatedAt: now,
  };
}
