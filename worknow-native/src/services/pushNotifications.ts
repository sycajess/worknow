import * as Device from 'expo-device';
import * as Notifications from 'expo-notifications';
import { arrayUnion, doc, serverTimestamp, setDoc } from 'firebase/firestore';
import { Platform } from 'react-native';
import { isExpoGo } from '../config/runtimeCapabilities';
import { db } from '../firebase/config';
import { payloadFromUnknown, resolveNotificationRoute } from './pushDeepLink';

Notifications.setNotificationHandler({
  handleNotification: async () => ({
    shouldShowAlert: true,
    shouldPlaySound: true,
    shouldSetBadge: true,
    shouldShowBanner: true,
    shouldShowList: true,
  }),
});

export async function registerPushNotifications(uid: string): Promise<string | null> {
  if (!Device.isDevice || isExpoGo()) return null;

  const { status: existing } = await Notifications.getPermissionsAsync();
  let final = existing;
  if (existing !== 'granted') {
    const { status } = await Notifications.requestPermissionsAsync();
    final = status;
  }
  if (final !== 'granted') return null;

  if (Platform.OS === 'android') {
    await Notifications.setNotificationChannelAsync('worknow_high_importance', {
      name: 'WorkNow Alerts',
      importance: Notifications.AndroidImportance.HIGH,
      description: 'Matches, chats, and scheduling',
    });
  }

  let token: string | null = null;
  try {
    const device = await Notifications.getDevicePushTokenAsync();
    token = device.data;
  } catch {
    try {
      const expo = await Notifications.getExpoPushTokenAsync();
      token = expo.data;
    } catch {
      return null;
    }
  }

  if (!token) return null;

  await setDoc(
    doc(db, 'users', uid),
    {
      fcmTokens: arrayUnion(token),
      fcmTokenUpdatedAt: serverTimestamp(),
    },
    { merge: true },
  );

  return token;
}

function routeFromNotificationContent(data: Record<string, unknown> | undefined): string {
  return resolveNotificationRoute(payloadFromUnknown(data));
}

/** Subscribe to notification taps (background + foreground). Returns cleanup. */
export function addNotificationResponseListener(handler: (path: string) => void): () => void {
  const sub = Notifications.addNotificationResponseReceivedListener((response) => {
    const data = response.notification.request.content.data as Record<string, unknown>;
    handler(routeFromNotificationContent(data));
  });
  return () => sub.remove();
}

/** App opened from quit state via notification tap. */
export async function consumeInitialNotificationRoute(): Promise<string | null> {
  const response = await Notifications.getLastNotificationResponseAsync();
  if (!response) return null;
  const data = response.notification.request.content.data as Record<string, unknown>;
  return routeFromNotificationContent(data);
}

export function setupPushNotificationRouting(onNavigate: (path: string) => void): () => void {
  const unsub = addNotificationResponseListener(onNavigate);

  void consumeInitialNotificationRoute().then((path) => {
    if (path) onNavigate(path);
  });

  return unsub;
}
