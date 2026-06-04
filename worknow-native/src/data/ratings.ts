import {
  collection,
  doc,
  getDoc,
  getDocs,
  limit,
  orderBy,
  query,
  serverTimestamp,
  setDoc,
  where,
} from 'firebase/firestore';
import { isMockDataMode } from '../config/dataMode';
import type { RatingReview, RatingSummary } from '../domain/types';
import { db } from '../firebase/config';
import { toDate } from './firestoreUtils';
import { mockRatingReviews } from './mock/fixtures';

export async function fetchRatingSummary(rateeUid: string): Promise<RatingSummary> {
  if (isMockDataMode()) {
    const reviews = mockRatingReviews.filter((r) => r.rateeUid === rateeUid);
    if (!reviews.length) return { average: 0, count: 0 };
    const sum = reviews.reduce((a, r) => a + r.score, 0);
    return { average: sum / reviews.length, count: reviews.length };
  }
  try {
    const snap = await getDocs(
      query(collection(db, 'ratings'), where('rateeUid', '==', rateeUid), limit(50)),
    );
    if (!snap.docs.length) return { average: 0, count: 0 };
    const scores = snap.docs
      .map((d) => Number(d.data().score ?? 0))
      .filter((s) => s >= 1 && s <= 5);
    if (!scores.length) return { average: 0, count: 0 };
    return {
      average: scores.reduce((a, b) => a + b, 0) / scores.length,
      count: scores.length,
    };
  } catch {
    return { average: 0, count: 0 };
  }
}

export async function fetchReviewsForUser(rateeUid: string, max = 20): Promise<RatingReview[]> {
  if (isMockDataMode()) {
    return mockRatingReviews.filter((r) => r.rateeUid === rateeUid).slice(0, max);
  }
  try {
    const snap = await getDocs(
      query(
        collection(db, 'ratings'),
        where('rateeUid', '==', rateeUid),
        orderBy('createdAt', 'desc'),
        limit(max),
      ),
    );
    return snap.docs.map((d) => mapRatingDoc(d.id, d.data()));
  } catch {
    const snap = await getDocs(
      query(collection(db, 'ratings'), where('rateeUid', '==', rateeUid), limit(max)),
    );
    return snap.docs.map((d) => mapRatingDoc(d.id, d.data()));
  }
}

function mapRatingDoc(id: string, data: Record<string, unknown>): RatingReview {
  return {
    id,
    raterUid: String(data.raterUid ?? ''),
    rateeUid: String(data.rateeUid ?? ''),
    score: Number(data.score ?? 0),
    reviewText: data.reviewText ? String(data.reviewText) : null,
    createdAt: toDate(data.createdAt),
  };
}

export function formatRatingLabel(summary: RatingSummary): string | null {
  if (summary.count <= 0) return null;
  return summary.average.toFixed(1);
}
