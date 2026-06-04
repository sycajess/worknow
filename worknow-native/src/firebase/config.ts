import { FirebaseOptions, getApps, initializeApp } from 'firebase/app';
import { getAuth } from 'firebase/auth';
import { getFirestore } from 'firebase/firestore';
import { getFunctions } from 'firebase/functions';
import { getStorage } from 'firebase/storage';
import { Platform } from 'react-native';

/** Same Firebase project as Flutter `lib/firebase_options.dart` (worknow-3af75). */
const shared = {
  authDomain: 'worknow-3af75.firebaseapp.com',
  projectId: 'worknow-3af75',
  storageBucket: 'worknow-3af75.firebasestorage.app',
  messagingSenderId: '354259919198',
} as const;

const androidOptions: FirebaseOptions = {
  ...shared,
  apiKey: 'AIzaSyBXVL4I7y3HBiNRz4mpevvo8iA23r8srZ8',
  appId: '1:354259919198:android:b0beb4306f4e6a53ecefcf',
};

const iosOptions: FirebaseOptions = {
  ...shared,
  apiKey: 'AIzaSyDprYKBT19fhyrI29jkwqn2lvpcT3nKp6g',
  appId: '1:354259919198:ios:63fbefbcd527e381ecefcf',
};

const webOptions: FirebaseOptions = {
  ...shared,
  apiKey: 'AIzaSyAet1RqRDDORaeFtfIvaegusSbCqRjVkLA',
  appId: '1:354259919198:web:0b55ec8f91d1e1d9ecefcf',
  measurementId: 'G-K8D39SKTDE',
};

export function getFirebaseOptions(): FirebaseOptions {
  if (Platform.OS === 'ios') return iosOptions;
  if (Platform.OS === 'web') return webOptions;
  return androidOptions;
}

export const firebaseOptions = getFirebaseOptions();

const app = getApps().length === 0 ? initializeApp(firebaseOptions) : getApps()[0]!;

export const firebaseApp = app;
export const auth = getAuth(app);
export const db = getFirestore(app);
export const storage = getStorage(app);
/** Cloud Functions v2 (generateAgoraRtcToken, match triggers) — default region. */
export const functions = getFunctions(app, 'us-central1');
