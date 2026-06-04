import {
  User,
  onAuthStateChanged,
  signInWithEmailAndPassword,
  createUserWithEmailAndPassword,
  signOut as firebaseSignOut,
} from 'firebase/auth';
import { createContext, useCallback, useContext, useEffect, useMemo, useState, type ReactNode } from 'react';
import { auth } from '../firebase/config';
import { configureGoogleSignIn, signInWithGoogleFirebase, signOutGoogle } from '../firebase/googleAuth';
import { resolveAuthRoute, type AuthRoute } from '../lib/authRouting';
import {
  clearSessionPrefs,
  loadSessionPrefs,
  setOnboardingDone,
  setUserRole,
  type SessionPrefs,
  type UserRole,
} from '../lib/session';
import { getUserProfile, upsertUserProfile } from '../services/userProfileService';
import { registerPushNotifications } from '../services/pushNotifications';

type AuthContextValue = {
  user: User | null;
  initializing: boolean;
  session: SessionPrefs;
  sessionReady: boolean;
  signIn: (email: string, password: string) => Promise<void>;
  signUp: (email: string, password: string) => Promise<void>;
  signInWithGoogle: () => Promise<{ isNewUser: boolean; displayName: string | null }>;
  signOut: () => Promise<void>;
  saveRole: (role: UserRole) => Promise<void>;
  completeOnboarding: () => Promise<void>;
  resolvePostAuthRoute: () => Promise<AuthRoute>;
  refreshSession: () => Promise<void>;
};

const AuthContext = createContext<AuthContextValue | null>(null);

export function AuthProvider({ children }: { children: ReactNode }) {
  const [user, setUser] = useState<User | null>(null);
  const [initializing, setInitializing] = useState(true);
  const [session, setSession] = useState<SessionPrefs>({ role: null, onboardingDone: false });
  const [sessionReady, setSessionReady] = useState(false);

  const refreshSession = useCallback(async () => {
    const local = await loadSessionPrefs();
    if (user) {
      const profile = await getUserProfile(user.uid);
      setSession({
        role: profile?.role ?? local.role,
        onboardingDone: profile?.role != null,
      });
    } else {
      setSession(local);
    }
    setSessionReady(true);
  }, [user]);

  useEffect(() => {
    configureGoogleSignIn();
  }, []);

  useEffect(() => {
    refreshSession();
  }, [refreshSession]);

  useEffect(() => {
    const unsub = onAuthStateChanged(auth, async (next) => {
      setUser(next);
      setInitializing(false);
      if (next?.uid && next.email) {
        const profile = await getUserProfile(next.uid);
        if (!profile) {
          const local = await loadSessionPrefs();
          if (local.role) {
            await upsertUserProfile({ uid: next.uid, email: next.email, role: local.role });
          }
        }
        void registerPushNotifications(next.uid);
      }
    });
    return unsub;
  }, []);

  const value = useMemo<AuthContextValue>(
    () => ({
      user,
      initializing,
      session,
      sessionReady,
      signIn: async (email, password) => {
        await signInWithEmailAndPassword(auth, email.trim(), password);
      },
      signUp: async (email, password) => {
        await createUserWithEmailAndPassword(auth, email.trim(), password);
      },
      signInWithGoogle: () => signInWithGoogleFirebase(),
      signOut: async () => {
        await firebaseSignOut(auth);
        await signOutGoogle();
        await clearSessionPrefs();
        setSession({ role: null, onboardingDone: false });
      },
      saveRole: async (role) => {
        await setUserRole(role);
        await setOnboardingDone(false);
        setSession({ role, onboardingDone: false });
      },
      completeOnboarding: async () => {
        const current = auth.currentUser;
        if (!current?.email) {
          throw new Error('No authenticated user for onboarding completion.');
        }
        const local = await loadSessionPrefs();
        if (!local.role) {
          throw new Error('Select worker or employer before finishing onboarding.');
        }
        await upsertUserProfile({
          uid: current.uid,
          email: current.email,
          role: local.role,
        });
        await setOnboardingDone(true);
        setSession({ role: local.role, onboardingDone: true });
      },
      resolvePostAuthRoute: async () => resolveAuthRoute(auth.currentUser),
      refreshSession,
    }),
    [user, initializing, session, sessionReady, refreshSession],
  );

  return <AuthContext.Provider value={value}>{children}</AuthContext.Provider>;
}

export function useAuth() {
  const ctx = useContext(AuthContext);
  if (!ctx) throw new Error('useAuth must be used within AuthProvider');
  return ctx;
}
