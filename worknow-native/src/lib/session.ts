import AsyncStorage from '@react-native-async-storage/async-storage';

export type UserRole = 'worker' | 'employer';

const KEYS = {
  role: '@worknow/role',
  onboardingDone: '@worknow/onboarding_done',
} as const;

export type SessionPrefs = {
  role: UserRole | null;
  onboardingDone: boolean;
};

export async function loadSessionPrefs(): Promise<SessionPrefs> {
  const [role, done] = await Promise.all([
    AsyncStorage.getItem(KEYS.role),
    AsyncStorage.getItem(KEYS.onboardingDone),
  ]);
  return {
    role: role === 'worker' || role === 'employer' ? role : null,
    onboardingDone: done === '1',
  };
}

export async function setUserRole(role: UserRole): Promise<void> {
  await AsyncStorage.setItem(KEYS.role, role);
}

export async function setOnboardingDone(done: boolean): Promise<void> {
  await AsyncStorage.setItem(KEYS.onboardingDone, done ? '1' : '0');
}

export async function clearSessionPrefs(): Promise<void> {
  await Promise.all([
    AsyncStorage.removeItem(KEYS.role),
    AsyncStorage.removeItem(KEYS.onboardingDone),
  ]);
}

export function homeRouteFor(
  prefs: SessionPrefs,
): '/worker/home' | '/employer/home' | '/role-selection' | '/onboarding/worker-choice' | '/onboarding/employer-1' {
  if (!prefs.role) return '/role-selection';
  if (!prefs.onboardingDone) {
    return prefs.role === 'employer' ? '/onboarding/employer-1' : '/onboarding/worker-choice';
  }
  return prefs.role === 'employer' ? '/employer/home' : '/worker/home';
}
