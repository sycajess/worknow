import AsyncStorage from '@react-native-async-storage/async-storage';
import {
  createContext,
  useCallback,
  useContext,
  useMemo,
  useState,
  type ReactNode,
} from 'react';
import { useAuth } from './AuthContext';

const WORKER_KEY = 'onboarding_worker_draft_v1';
const EMPLOYER_KEY = 'onboarding_employer_draft_v1';

export type WorkerOnboardingDraft = {
  firstName: string;
  middleName: string;
  lastName: string;
  location: string;
  availability: string;
  availabilityTypes: string[];
  skills: string[];
  roleInterests: string;
};

export type EmployerOnboardingDraft = {
  companyName: string;
  location: string;
  description: string;
  contactName: string;
  contactEmail: string;
  contactPhone: string;
  logoUrl?: string | null;
  documents?: { url: string; name: string; sizeBytes: number; uploadedAtMs: number }[];
};

const emptyWorker = (): WorkerOnboardingDraft => ({
  firstName: '',
  middleName: '',
  lastName: '',
  location: '',
  availability: '',
  availabilityTypes: [],
  skills: [],
  roleInterests: '',
});

const emptyEmployer = (email = ''): EmployerOnboardingDraft => ({
  companyName: '',
  location: '',
  description: '',
  contactName: '',
  contactEmail: email,
  contactPhone: '',
  logoUrl: null,
  documents: [],
});

type Ctx = {
  worker: WorkerOnboardingDraft;
  employer: EmployerOnboardingDraft;
  setWorker: (patch: Partial<WorkerOnboardingDraft>) => void;
  setEmployer: (patch: Partial<EmployerOnboardingDraft>) => void;
  toggleWorkerAvailability: (type: string) => void;
  toggleWorkerSkill: (skill: string) => void;
  persistWorkerDraft: () => Promise<void>;
  persistEmployerDraft: () => Promise<void>;
};

const OnboardingDraftContext = createContext<Ctx | null>(null);

function splitDisplayName(displayName: string | null | undefined): {
  firstName: string;
  middleName: string;
  lastName: string;
} {
  const parts = (displayName ?? '').trim().split(/\s+/).filter(Boolean);
  if (parts.length === 0) return { firstName: '', middleName: '', lastName: '' };
  if (parts.length === 1) return { firstName: parts[0], middleName: '', lastName: '' };
  if (parts.length === 2) return { firstName: parts[0], middleName: '', lastName: parts[1] };
  return {
    firstName: parts[0],
    middleName: parts.slice(1, -1).join(' '),
    lastName: parts[parts.length - 1],
  };
}

export function OnboardingDraftProvider({ children }: { children: ReactNode }) {
  const { user } = useAuth();
  const nameParts = splitDisplayName(user?.displayName);
  const [worker, setWorkerState] = useState<WorkerOnboardingDraft>(() => ({
    ...emptyWorker(),
    ...nameParts,
  }));
  const [employer, setEmployerState] = useState<EmployerOnboardingDraft>(() => {
    const parts = splitDisplayName(user?.displayName);
    const contactName = [parts.firstName, parts.lastName].filter(Boolean).join(' ');
    return { ...emptyEmployer(user?.email ?? ''), contactName };
  });

  const setWorker = useCallback((patch: Partial<WorkerOnboardingDraft>) => {
    setWorkerState((prev) => ({ ...prev, ...patch }));
  }, []);

  const setEmployer = useCallback((patch: Partial<EmployerOnboardingDraft>) => {
    setEmployerState((prev) => ({ ...prev, ...patch }));
  }, []);

  const toggleWorkerAvailability = useCallback((type: string) => {
    setWorkerState((prev) => {
      const set = new Set(prev.availabilityTypes);
      if (set.has(type)) set.delete(type);
      else set.add(type);
      const availability = [...set].join(', ');
      return { ...prev, availabilityTypes: [...set], availability };
    });
  }, []);

  const toggleWorkerSkill = useCallback((skill: string) => {
    setWorkerState((prev) => {
      const set = new Set(prev.skills);
      if (set.has(skill)) set.delete(skill);
      else set.add(skill);
      return { ...prev, skills: [...set] };
    });
  }, []);

  const persistWorkerDraft = useCallback(async () => {
    await AsyncStorage.setItem(WORKER_KEY, JSON.stringify(worker));
  }, [worker]);

  const persistEmployerDraft = useCallback(async () => {
    await AsyncStorage.setItem(EMPLOYER_KEY, JSON.stringify(employer));
  }, [employer]);

  const value = useMemo(
    () => ({
      worker,
      employer,
      setWorker,
      setEmployer,
      toggleWorkerAvailability,
      toggleWorkerSkill,
      persistWorkerDraft,
      persistEmployerDraft,
    }),
    [
      worker,
      employer,
      setWorker,
      setEmployer,
      toggleWorkerAvailability,
      toggleWorkerSkill,
      persistWorkerDraft,
      persistEmployerDraft,
    ],
  );

  return (
    <OnboardingDraftContext.Provider value={value}>{children}</OnboardingDraftContext.Provider>
  );
}

export function useOnboardingDraft(): Ctx {
  const ctx = useContext(OnboardingDraftContext);
  if (!ctx) throw new Error('useOnboardingDraft requires OnboardingDraftProvider');
  return ctx;
}
