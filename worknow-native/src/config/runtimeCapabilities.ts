import Constants from 'expo-constants';
import { isMockDataMode } from './dataMode';

/** True when running inside the Expo Go client (no custom native modules). */
export function isExpoGo(): boolean {
  return Constants.appOwnership === 'expo';
}

export type NativeFeature = 'google_sign_in' | 'push_notifications' | 'agora_rtc';

const NATIVE_FEATURE_HINTS: Record<NativeFeature, string> = {
  google_sign_in: 'Google Sign-In requires a development build (expo prebuild + run on device). It does not work in Expo Go.',
  push_notifications: 'Reliable push tokens need a development or production build installed on a physical device.',
  agora_rtc: 'Video calls use react-native-agora and require a development build after expo prebuild — not Expo Go.',
};

export function nativeFeatureBlocked(feature: NativeFeature): boolean {
  return isExpoGo();
}

export function nativeFeatureHint(feature: NativeFeature): string {
  return NATIVE_FEATURE_HINTS[feature];
}

export function productionConfigSummary(): {
  mockData: boolean;
  expoGo: boolean;
  liveFirestore: boolean;
} {
  const mockData = isMockDataMode();
  return {
    mockData,
    expoGo: isExpoGo(),
    liveFirestore: !mockData,
  };
}
