import {
  collection,
  doc,
  getDoc,
  serverTimestamp,
  setDoc,
} from 'firebase/firestore';
import { isMockDataMode } from '../config/dataMode';
import type { JobPosting, JobPostingStatus } from '../domain/types';
import { db } from '../firebase/config';
import { mapJobPosting } from './firestoreUtils';
import { mockJobs } from './mock/fixtures';

let mockJobsLocal = [...mockJobs];

export function getMockJobsMutable(): JobPosting[] {
  return mockJobsLocal;
}

export async function fetchJobPostingById(jobId: string): Promise<JobPosting | null> {
  if (isMockDataMode()) {
    return mockJobsLocal.find((j) => j.id === jobId) ?? null;
  }
  const snap = await getDoc(doc(db, 'job_postings', jobId));
  if (!snap.exists()) return null;
  return mapJobPosting(snap.id, snap.data());
}

export async function upsertJobPosting(posting: JobPosting): Promise<void> {
  if (isMockDataMode()) {
    const idx = mockJobsLocal.findIndex((j) => j.id === posting.id);
    if (idx >= 0) {
      mockJobsLocal[idx] = posting;
    } else {
      mockJobsLocal = [posting, ...mockJobsLocal];
    }
    return;
  }
  const isNew = !(await getDoc(doc(db, 'job_postings', posting.id))).exists();
  await setDoc(
    doc(db, 'job_postings', posting.id),
    {
      id: posting.id,
      employerUid: posting.employerUid,
      title: posting.title,
      role: posting.role,
      pay: posting.pay,
      schedule: posting.schedule,
      location: posting.location,
      description: posting.description,
      requiredSkills: posting.requiredSkills,
      status: posting.status,
      sector: posting.sector ?? '',
      imageUrl: posting.imageUrl?.trim() ?? '',
      ...(isNew ? { createdAt: serverTimestamp() } : {}),
      updatedAt: serverTimestamp(),
    },
    { merge: true },
  );
}

export function createNewJobId(): string {
  if (isMockDataMode()) {
    return `mock-job-${Date.now()}`;
  }
  return doc(collection(db, 'job_postings')).id;
}

export function buildJobPostingFromForm(params: {
  id: string;
  employerUid: string;
  existing?: JobPosting | null;
  title: string;
  role: string;
  pay: string;
  schedule: string;
  location: string;
  description: string;
  requiredSkills: string;
  sector?: string | null;
  imageUrl?: string | null;
  status?: JobPostingStatus;
}): JobPosting {
  const now = new Date();
  return {
    id: params.id,
    employerUid: params.employerUid,
    title: params.title.trim(),
    role: params.role.trim(),
    pay: params.pay.trim(),
    schedule: params.schedule.trim(),
    location: params.location.trim(),
    description: params.description.trim(),
    requiredSkills: params.requiredSkills.trim(),
    status: params.status ?? params.existing?.status ?? 'active',
    sector: params.sector?.trim() || null,
    imageUrl: params.imageUrl?.trim() || null,
    createdAt: params.existing?.createdAt ?? now,
    updatedAt: now,
  };
}
