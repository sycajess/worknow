import { useEffect, useState } from 'react';
import {
  collection,
  limit,
  onSnapshot,
  orderBy,
  query,
  where,
} from 'firebase/firestore';
import { db } from '@/lib/firebase';
import { bucketDocsByLast7Days } from '@/admin/utils';

export function useLiveCollection(collectionName, options = {}) {
  const { orderField = 'createdAt', max = 200, filters = [] } = options;
  const [docs, setDocs] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);
  const filterKey = JSON.stringify(filters);

  useEffect(() => {
    setLoading(true);
    const constraints = [limit(max)];
    if (orderField) constraints.push(orderBy(orderField, 'desc'));
    filters.forEach(([field, op, value]) => constraints.push(where(field, op, value)));
    const q = query(collection(db, collectionName), ...constraints);

    const unsub = onSnapshot(
      q,
      (snap) => {
        setDocs(snap.docs);
        setLoading(false);
        setError(null);
      },
      (err) => {
        setError(err.message);
        setLoading(false);
      },
    );

    return unsub;
  }, [collectionName, orderField, max, filterKey]);

  return { docs, loading, error };
}

export function useLiveWeeklyChart(collectionName, dateField = 'createdAt', max = 500) {
  const { docs, loading, error } = useLiveCollection(collectionName, {
    orderField: dateField,
    max,
  });
  return {
    data: bucketDocsByLast7Days(docs, dateField),
    loading,
    error,
    total: docs.length,
  };
}

export function useLiveOverview() {
  const [overview, setOverview] = useState({
    totalUsers: 0,
    activeJobs: 0,
    totalMatches: 0,
    reportsOpen: 0,
  });
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);

  useEffect(() => {
    const unsubs = [
      onSnapshot(
        collection(db, 'users'),
        (snap) => {
          setOverview((prev) => ({ ...prev, totalUsers: snap.size }));
          setLoading(false);
        },
        (err) => setError(err.message),
      ),
      onSnapshot(
        query(collection(db, 'job_postings'), where('status', '==', 'active')),
        (snap) => {
          setOverview((prev) => ({ ...prev, activeJobs: snap.size }));
          setLoading(false);
        },
        (err) => setError(err.message),
      ),
      onSnapshot(
        collection(db, 'matches'),
        (snap) => {
          setOverview((prev) => ({ ...prev, totalMatches: snap.size }));
          setLoading(false);
        },
        (err) => setError(err.message),
      ),
      onSnapshot(
        query(
          collection(db, 'moderation_reports'),
          where('status', 'in', ['open', 'pending', 'in_review']),
        ),
        (snap) => {
          setOverview((prev) => ({ ...prev, reportsOpen: snap.size }));
          setLoading(false);
        },
        (err) => setError(err.message),
      ),
    ];

    return () => unsubs.forEach((u) => u());
  }, []);

  return { overview, loading, error };
}

export function useAnalyticsEventsChart(max = 300) {
  const { docs, loading, error } = useLiveCollection('analytics_events', {
    orderField: 'createdAt',
    max,
  });
  return {
    data: bucketDocsByLast7Days(docs, 'createdAt'),
    loading,
    error,
    total: docs.length,
  };
}
