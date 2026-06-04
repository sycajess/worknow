import type { DocumentData } from 'firebase/firestore';

export function toDate(value: unknown): Date {
  if (value && typeof value === 'object' && 'toDate' in value && typeof (value as { toDate: () => Date }).toDate === 'function') {
    return (value as { toDate: () => Date }).toDate();
  }
  if (value instanceof Date) return value;
  return new Date();
}

export function toStringList(value: unknown): string[] {
  if (!Array.isArray(value)) return [];
  return value.filter((v): v is string => typeof v === 'string');
}

export function mapJobPosting(id: string, data: DocumentData) {
  return {
    id,
    employerUid: String(data.employerUid ?? ''),
    title: String(data.title ?? ''),
    role: String(data.role ?? ''),
    pay: String(data.pay ?? ''),
    schedule: String(data.schedule ?? ''),
    location: String(data.location ?? ''),
    description: String(data.description ?? ''),
    requiredSkills: String(data.requiredSkills ?? ''),
    status: (String(data.status ?? 'active') as 'active' | 'closed' | 'draft'),
    sector: data.sector ? String(data.sector) : null,
    imageUrl: data.imageUrl ? String(data.imageUrl) : null,
    createdAt: toDate(data.createdAt),
    updatedAt: toDate(data.updatedAt),
  };
}
