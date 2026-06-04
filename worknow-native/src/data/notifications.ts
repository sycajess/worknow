import { collection, onSnapshot, orderBy, query, type Unsubscribe } from 'firebase/firestore';
import { isMockDataMode } from '../config/dataMode';
import type { InAppNotification } from '../domain/types';
import { db } from '../firebase/config';
import { toDate } from './firestoreUtils';
import { mockNotifications } from './mock/fixtures';

export function subscribeInAppNotifications(
  uid: string,
  onData: (items: InAppNotification[]) => void,
): Unsubscribe {
  if (isMockDataMode()) {
    onData([...mockNotifications]);
    return () => {};
  }
  const q = query(
    collection(db, 'users', uid, 'in_app_notifications'),
    orderBy('createdAt', 'desc'),
  );
  return onSnapshot(q, (snap) => {
    onData(
      snap.docs.map((d) => {
        const data = d.data();
        const deepLinkRaw = data.deepLink as Record<string, unknown> | undefined;
        return {
          id: d.id,
          eventType: String(data.eventType ?? ''),
          title: String(data.title ?? ''),
          body: String(data.body ?? ''),
          read: Boolean(data.read),
          createdAt: toDate(data.createdAt),
          conversationId: data.conversationId ? String(data.conversationId) : null,
          matchId: data.matchId ? String(data.matchId) : null,
          deepLink: deepLinkRaw
            ? {
                routePath: deepLinkRaw.routePath ? String(deepLinkRaw.routePath) : undefined,
                fallbackRoutePath: deepLinkRaw.fallbackRoutePath
                  ? String(deepLinkRaw.fallbackRoutePath)
                  : undefined,
                context:
                  typeof deepLinkRaw.context === 'object' && deepLinkRaw.context !== null
                    ? (deepLinkRaw.context as Record<string, unknown>)
                    : undefined,
              }
            : null,
        };
      }),
    );
  });
}
