import { useRouter, type Href } from 'expo-router';
import { useEffect, useRef } from 'react';
import { useAuth } from '../context/AuthContext';
import { setupPushNotificationRouting } from '../services/pushNotifications';

/** Wires FCM / expo-notification taps → expo-router (chat, match, notifications). */
export function PushNotificationRouter() {
  const router = useRouter();
  const { user, initializing, sessionReady } = useAuth();
  const pendingPath = useRef<string | null>(null);

  useEffect(() => {
    if (!user?.uid) return;
    return setupPushNotificationRouting((path) => {
      if (initializing || !sessionReady) {
        pendingPath.current = path;
        return;
      }
      router.push(path as Href);
    });
  }, [user?.uid, initializing, sessionReady, router]);

  useEffect(() => {
    if (initializing || !sessionReady || !pendingPath.current) return;
    const path = pendingPath.current;
    pendingPath.current = null;
    router.push(path as Href);
  }, [initializing, sessionReady, router]);

  return null;
}
