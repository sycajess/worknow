import type { User } from 'firebase/auth';
import { getUserProfile } from '../services/userProfileService';
import { homeRouteFor, loadSessionPrefs, type SessionPrefs } from './session';

export type AuthRoute =
  | '/landing'
  | '/role-selection'
  | '/onboarding/worker-choice'
  | '/onboarding/employer-1'
  | '/worker/home'
  | '/employer/home';

/** Mirrors Flutter [AppRouteGuard] + post sign-in → role selection. */
export async function resolveAuthRoute(user: User | null): Promise<AuthRoute> {
  if (!user) return '/landing';

  const profile = await getUserProfile(user.uid);
  if (profile?.role) {
    return profile.role === 'employer' ? '/employer/home' : '/worker/home';
  }

  const local: SessionPrefs = await loadSessionPrefs();
  if (local.role) {
    return homeRouteFor({ ...local, onboardingDone: false });
  }

  return '/role-selection';
}
