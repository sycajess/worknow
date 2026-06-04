import {
  createContext,
  useCallback,
  useContext,
  useEffect,
  useMemo,
  useRef,
  useState,
  type ReactNode,
} from 'react';
import { isMockDataMode } from '../config/dataMode';
import {
  isReadyNowEligible,
  setWorkerReadyNowStatus,
} from '../data/workerReadyNow';
import {
  fetchEmployerProfile,
  fetchWorkerProfile,
  saveSwipeAction,
  sendChatMessage,
  subscribeActiveJobs,
  subscribeConversations,
  subscribeEmployerContracts,
  subscribeEmployerJobs,
  subscribeEmployerProfile,
  subscribeEmployerShiftLogs,
  subscribeShiftLogs,
  subscribeWorkerContracts,
  subscribeWorkerLikes,
  subscribeWorkerProfile,
  updateJobStatus,
  upsertEmployerProfile,
  upsertWorkerProfile,
} from '../data/backend';
import {
  resolveGeoPointFromLocationLabel,
  saveJobGeoPoint,
  saveWorkerGeoPoint,
} from '../data/geoDiscovery';
import {
  buildJobPostingFromForm,
  createNewJobId,
  fetchJobPostingById,
  getMockJobsMutable,
  upsertJobPosting,
} from '../data/jobPosting';
import {
  completeShiftLog,
  createWorkContract,
  fetchContractCreationSourceData,
  listMockContractsForEmployer,
  listMockShiftLogsForEmployer,
  sendShiftToWorker,
  startShiftFromContract,
  updateShiftPaymentStatus,
  type ContractCreationSourceData,
  type CreateContractParams,
  type SendShiftParams,
} from '../data/contractsPayroll';
import { getMockContractsMutable, getMockShiftLogsMutable } from '../data/mockPayrollStore';
import { tryUnlockMutualMatch } from '../data/matches';
import {
  fetchEmployerTalentFeed,
  fetchWorkerJobFeed,
  type TalentFeedItem,
  type WorkerJobFeedItem,
} from '../data/swipeGeoFeed';
import type {
  ChatConversation,
  EmployerProfile,
  JobPosting,
  ShiftLog,
  SwipeAction,
  WorkContract,
  WorkerProfile,
  WorkerProfileDocument,
} from '../domain/types';
import {
  pickAndUploadProfilePhoto,
  pickAndUploadProfileVideo,
  pickAndUploadResume,
  pickAndUploadShowcasePhoto,
  removeMediaUrl,
} from '../services/workerProfileMediaStorage';
import {
  pickAndUploadEmployerDocument,
  pickAndUploadEmployerLogo,
  pickAndUploadEmployerShowcasePhoto,
  pickAndUploadEmployerShowcaseVideo,
  removeEmployerMediaUrl,
} from '../services/employerProfileMediaStorage';
import { MAX_SHOWCASE_PHOTOS } from '../lib/workerProfileShowcase';
import type { UserRole } from '../lib/session';
import { useAuth } from './AuthContext';

type JobFormState = {
  id: string;
  title: string;
  role: string;
  pay: string;
  schedule: string;
  location: string;
  description: string;
  requiredSkills: string;
  sector?: string | null;
  imageUrl?: string | null;
};

type BackendContextValue = {
  useMock: boolean;
  activeJobs: JobPosting[];
  workerJobFeed: WorkerJobFeedItem[];
  employerJobs: JobPosting[];
  workerLikes: SwipeAction[];
  talentFeed: TalentFeedItem[];
  conversations: ChatConversation[];
  workerContracts: WorkContract[];
  employerContracts: WorkContract[];
  shiftLogs: ShiftLog[];
  workerProfile: WorkerProfile | null;
  employerProfile: EmployerProfile | null;
  recordJobSwipe: (
    jobId: string,
    action: 'like' | 'pass',
  ) => Promise<{ unlocked: boolean; conversationId?: string }>;
  recordTalentSwipe: (
    workerUid: string,
    jobId: string,
    action: 'like' | 'pass',
  ) => Promise<{ unlocked: boolean; conversationId?: string }>;
  setJobStatus: (jobId: string, status: 'active' | 'closed') => Promise<void>;
  sendMessage: (conversationId: string, text: string) => Promise<void>;
  persistWorkerProfile: (partial: Partial<WorkerProfile>) => Promise<void>;
  persistEmployerProfile: (partial: Partial<EmployerProfile>) => Promise<void>;
  refreshProfiles: () => Promise<void>;
  refreshGeoFeeds: () => Promise<void>;
  /** Clears bonus-refetch flag and reloads discovery (header refresh control). */
  userRefreshDiscovery: () => Promise<void>;
  discoveryRefreshing: boolean;
  loadJobForm: (jobId: string | null) => Promise<JobFormState>;
  saveJobPosting: (form: Omit<JobFormState, 'id'> & { id: string }) => Promise<void>;
  uploadWorkerPhoto: () => Promise<string | null>;
  uploadWorkerShowcasePhoto: () => Promise<string | null>;
  uploadWorkerVideo: (slotIndex?: number) => Promise<string | null>;
  uploadWorkerResume: () => Promise<WorkerProfileDocument | null>;
  uploadEmployerLogo: () => Promise<string | null>;
  uploadEmployerShowcasePhoto: (slotIndex?: number) => Promise<string | null>;
  uploadEmployerShowcaseVideo: (slotIndex?: number) => Promise<string | null>;
  uploadEmployerDocument: () => Promise<WorkerProfileDocument | null>;
  removeEmployerDocument: (index: number) => Promise<void>;
  setReadyNow: (enabled: boolean) => Promise<void>;
  fetchContractCreationSource: () => Promise<ContractCreationSourceData>;
  createEmployerContract: (params: Omit<CreateContractParams, 'employerUid'>) => Promise<void>;
  sendEmployerShift: (params: Omit<SendShiftParams, 'employerUid'>) => Promise<void>;
  startEmployerShift: (contract: WorkContract, hourlyRate: number) => Promise<void>;
  completeEmployerShift: (shiftId: string, hoursWorked: number) => Promise<void>;
  setEmployerShiftPaymentStatus: (
    shiftId: string,
    paymentStatus: 'processing' | 'paid',
  ) => Promise<void>;
};

const BackendContext = createContext<BackendContextValue | null>(null);

export function BackendProvider({ children }: { children: ReactNode }) {
  const { user, session } = useAuth();
  const useMock = isMockDataMode();
  const uid = user?.uid ?? '';

  const [activeJobs, setActiveJobs] = useState<JobPosting[]>([]);
  const [workerJobFeed, setWorkerJobFeed] = useState<WorkerJobFeedItem[]>([]);
  const [employerJobs, setEmployerJobs] = useState<JobPosting[]>([]);
  const [talentFeed, setTalentFeed] = useState<TalentFeedItem[]>([]);
  const [discoveryRefreshing, setDiscoveryRefreshing] = useState(false);
  const bonusEmptyRefetchUsed = useRef(false);
  const [listRefresh, setListRefresh] = useState(0);
  const [payrollRefresh, setPayrollRefresh] = useState(0);
  const [workerLikes, setWorkerLikes] = useState<SwipeAction[]>([]);
  const [conversations, setConversations] = useState<ChatConversation[]>([]);
  const [workerContracts, setWorkerContracts] = useState<WorkContract[]>([]);
  const [employerContracts, setEmployerContracts] = useState<WorkContract[]>([]);
  const [shiftLogs, setShiftLogs] = useState<ShiftLog[]>([]);
  const [workerProfile, setWorkerProfile] = useState<WorkerProfile | null>(null);
  const [employerProfile, setEmployerProfile] = useState<EmployerProfile | null>(null);

  const role = session.role;
  const employerUid = role === 'employer' ? uid : uid;
  const workerUid = role === 'worker' ? uid : uid;

  useEffect(() => {
    if (useMock) {
      setActiveJobs(getMockJobsMutable().filter((j) => j.status === 'active'));
      return;
    }
    return subscribeActiveJobs(setActiveJobs);
  }, [useMock, listRefresh]);

  const loadDiscoveryFeeds = useCallback(async () => {
    if (!uid) return;
    if (role === 'worker') {
      let feed = await fetchWorkerJobFeed(uid);
      if (feed.length === 0 && !bonusEmptyRefetchUsed.current) {
        bonusEmptyRefetchUsed.current = true;
        feed = await fetchWorkerJobFeed(uid);
      }
      if (feed.length > 0) bonusEmptyRefetchUsed.current = false;
      setWorkerJobFeed(feed);
    }
    if (role === 'employer') {
      let feed = await fetchEmployerTalentFeed(uid);
      if (feed.length === 0 && !bonusEmptyRefetchUsed.current) {
        bonusEmptyRefetchUsed.current = true;
        feed = await fetchEmployerTalentFeed(uid);
      }
      if (feed.length > 0) bonusEmptyRefetchUsed.current = false;
      setTalentFeed(feed);
    }
  }, [uid, role]);

  const refreshGeoFeeds = useCallback(async () => {
    if (!uid) return;
    setDiscoveryRefreshing(true);
    try {
      await loadDiscoveryFeeds();
    } finally {
      setDiscoveryRefreshing(false);
    }
  }, [uid, loadDiscoveryFeeds]);

  const userRefreshDiscovery = useCallback(async () => {
    bonusEmptyRefetchUsed.current = false;
    await refreshGeoFeeds();
  }, [refreshGeoFeeds]);

  useEffect(() => {
    void loadDiscoveryFeeds();
  }, [loadDiscoveryFeeds, listRefresh]);
  useEffect(() => {
    if (!uid) return;
    if (useMock) {
      setEmployerJobs(getMockJobsMutable().filter((j) => j.employerUid === employerUid || employerUid.length > 0));
      return;
    }
    return subscribeEmployerJobs(employerUid || uid, setEmployerJobs);
  }, [uid, employerUid, useMock, listRefresh]);
  useEffect(() => {
    if (!uid) return;
    return subscribeWorkerLikes(workerUid || uid, setWorkerLikes);
  }, [uid, workerUid]);
  useEffect(() => {
    if (!uid) return;
    return subscribeConversations(uid, setConversations);
  }, [uid]);
  const refreshPayrollLists = useCallback(() => {
    if (!uid) return;
    if (role === 'employer') {
      setEmployerContracts(listMockContractsForEmployer(employerUid || uid));
      setShiftLogs(listMockShiftLogsForEmployer(employerUid || uid));
    } else {
      setWorkerContracts(getMockContractsMutable().filter((c) => c.workerUid === (workerUid || uid)));
      setShiftLogs(getMockShiftLogsMutable().filter((s) => s.workerUid === (workerUid || uid)));
    }
  }, [uid, role, employerUid, workerUid]);

  useEffect(() => {
    if (!uid) return;
    if (useMock) {
      setWorkerContracts(getMockContractsMutable().filter((c) => c.workerUid === (workerUid || uid)));
      return;
    }
    return subscribeWorkerContracts(workerUid || uid, setWorkerContracts);
  }, [uid, workerUid, useMock, payrollRefresh]);
  useEffect(() => {
    if (!uid) return;
    if (useMock) {
      setEmployerContracts(listMockContractsForEmployer(employerUid || uid));
      return;
    }
    return subscribeEmployerContracts(employerUid || uid, setEmployerContracts);
  }, [uid, employerUid, useMock, payrollRefresh]);
  useEffect(() => {
    if (!uid) return;
    if (useMock) {
      if (role === 'employer') {
        setShiftLogs(listMockShiftLogsForEmployer(employerUid || uid));
      } else {
        setShiftLogs(getMockShiftLogsMutable().filter((s) => s.workerUid === (workerUid || uid)));
      }
      return;
    }
    if (role === 'employer') {
      return subscribeEmployerShiftLogs(employerUid || uid, setShiftLogs);
    }
    return subscribeShiftLogs(workerUid || uid, setShiftLogs);
  }, [uid, role, employerUid, workerUid, useMock, payrollRefresh]);

  const refreshProfiles = useCallback(async () => {
    if (!uid) return;
    const [w, e] = await Promise.all([fetchWorkerProfile(uid), fetchEmployerProfile(uid)]);
    if (w) setWorkerProfile(w);
    if (e) setEmployerProfile(e);
  }, [uid]);

  useEffect(() => {
    if (!uid) {
      setWorkerProfile(null);
      setEmployerProfile(null);
      return;
    }
    if (useMock) {
      void refreshProfiles();
      return;
    }
    const unsubs = [
      subscribeWorkerProfile(uid, setWorkerProfile),
      subscribeEmployerProfile(uid, setEmployerProfile),
    ];
    return () => unsubs.forEach((u) => u());
  }, [uid, useMock, refreshProfiles]);

  useEffect(() => {
    if (!uid || useMock) return;
    void loadDiscoveryFeeds();
  }, [uid, role, useMock, loadDiscoveryFeeds, listRefresh]);

  const recordJobSwipe = useCallback(
    async (jobId: string, action: 'like' | 'pass') => {
      if (!uid) return { unlocked: false };
      const job = workerJobFeed.find((j) => j.id === jobId) ?? activeJobs.find((j) => j.id === jobId);
      const employerUid = job?.employerUid?.trim() ?? '';
      if (action === 'like' && !employerUid) return { unlocked: false };

      setWorkerJobFeed((prev) => {
        const next = prev.filter((j) => j.id !== jobId);
        if (next.length === 0) {
          queueMicrotask(() => void refreshGeoFeeds());
        }
        return next;
      });

      await saveSwipeAction({
        actorUid: uid,
        targetUid: employerUid || jobId,
        action,
        actorRole: 'worker',
        targetRole: 'employer',
        jobId: action === 'like' ? jobId : null,
        sourceScreen: 'worker_discover',
      });
      if (useMock && action === 'like') {
        setWorkerLikes((prev) => [
          {
            id: `local-${Date.now()}`,
            actorUid: uid,
            targetUid: jobId,
            actorRole: 'worker',
            targetRole: 'employer',
            action: 'like',
            jobId,
            sourceScreen: 'worker_discover',
            inputMethod: 'button',
            timestamp: new Date(),
          },
          ...prev,
        ]);
      }
      if (action !== 'like') return { unlocked: false };
      return tryUnlockMutualMatch({ actorUid: uid, otherUid: employerUid, jobId });
    },
    [uid, workerJobFeed, activeJobs, useMock, refreshGeoFeeds],
  );

  const loadJobForm = useCallback(
    async (jobId: string | null): Promise<JobFormState> => {
      const id = jobId?.trim() || createNewJobId();
      const existing = jobId ? await fetchJobPostingById(id) : null;
      return {
        id,
        title: existing?.title ?? '',
        role: existing?.role ?? '',
        pay: existing?.pay ?? '',
        schedule: existing?.schedule ?? '',
        location: existing?.location ?? '',
        description: existing?.description ?? '',
        requiredSkills: existing?.requiredSkills ?? '',
        sector: existing?.sector ?? null,
        imageUrl: existing?.imageUrl ?? null,
      };
    },
    [],
  );

  const persistWorkerProfile = useCallback(
    async (partial: Partial<WorkerProfile>) => {
      if (!uid) return;
      const base = workerProfile ?? {
        uid,
        firstName: '',
        middleName: '',
        lastName: '',
        roleInterests: [],
        skills: [],
        availability: '',
        location: '',
        isReadyNow: false,
        createdAt: new Date(),
        updatedAt: new Date(),
      };
      const next = { ...base, ...partial, uid, updatedAt: new Date() };
      setWorkerProfile(next);
      await upsertWorkerProfile(next);
      const geo = await resolveGeoPointFromLocationLabel(next.location);
      if (geo) {
        await saveWorkerGeoPoint({ workerUid: uid, point: geo });
      }
    },
    [uid, workerProfile],
  );

  const persistEmployerProfile = useCallback(
    async (partial: Partial<EmployerProfile>) => {
      if (!uid) return;
      const base = employerProfile ?? {
        uid,
        companyName: '',
        location: '',
        contactName: '',
        contactEmail: user?.email ?? '',
        contactPhone: '',
        description: '',
        createdAt: new Date(),
        updatedAt: new Date(),
      };
      const next = { ...base, ...partial, uid, updatedAt: new Date() };
      setEmployerProfile(next);
      await upsertEmployerProfile(next);
    },
    [uid, employerProfile, user?.email],
  );

  const saveJobPosting = useCallback(
    async (form: Omit<JobFormState, 'id'> & { id: string }) => {
      if (!uid) return;
      const existing = await fetchJobPostingById(form.id);
      const posting = buildJobPostingFromForm({
        id: form.id,
        employerUid: uid,
        existing,
        title: form.title,
        role: form.role,
        pay: form.pay,
        schedule: form.schedule,
        location: form.location,
        description: form.description,
        requiredSkills: form.requiredSkills,
        sector: form.sector,
        imageUrl: form.imageUrl,
      });
      await upsertJobPosting(posting);
      const geo = await resolveGeoPointFromLocationLabel(posting.location);
      if (geo) {
        await saveJobGeoPoint({ jobId: posting.id, employerUid: uid, point: geo });
      }
      setListRefresh((n) => n + 1);
      await refreshGeoFeeds();
    },
    [uid, refreshGeoFeeds],
  );

  const uploadWorkerPhoto = useCallback(async () => {
    if (!uid) return null;
    const prev = workerProfile?.photoUrl;
    try {
      const url = await pickAndUploadProfilePhoto({ uid });
      await persistWorkerProfile({ photoUrl: url });
      if (prev && prev !== url) await removeMediaUrl(prev);
      return url;
    } catch {
      return null;
    }
  }, [uid, workerProfile?.photoUrl, persistWorkerProfile]);

  const uploadWorkerShowcasePhoto = useCallback(async () => {
    if (!uid) return null;
    const existing = workerProfile?.showcasePhotoUrls ?? [];
    if (existing.length >= MAX_SHOWCASE_PHOTOS) return null;
    try {
      const url = await pickAndUploadShowcasePhoto({ uid });
      const next = [...existing, url].slice(0, MAX_SHOWCASE_PHOTOS);
      await persistWorkerProfile({ showcasePhotoUrls: next });
      return url;
    } catch {
      return null;
    }
  }, [uid, workerProfile?.showcasePhotoUrls, persistWorkerProfile]);

  const uploadWorkerVideo = useCallback(async (slotIndex = 0) => {
    if (!uid) return null;
    const existing = workerProfile?.showcaseVideoUrls ?? [];
    if (slotIndex < 0 || slotIndex > 2) return null;
    const prev = existing[slotIndex] ?? workerProfile?.videoUrl ?? null;
    try {
      const url = await pickAndUploadProfileVideo({ uid });
      const nextVideos = [...existing];
      if (slotIndex < nextVideos.length) nextVideos[slotIndex] = url;
      else nextVideos.push(url);
      const normalized = nextVideos.map((u) => u.trim()).filter(Boolean).slice(0, 3);
      await persistWorkerProfile({
        videoUrl: normalized[0] ?? url,
        showcaseVideoUrls: normalized,
      });
      if (prev && prev !== url) await removeMediaUrl(prev);
      return url;
    } catch {
      return null;
    }
  }, [uid, workerProfile?.showcaseVideoUrls, workerProfile?.videoUrl, persistWorkerProfile]);

  const setReadyNow = useCallback(
    async (enabled: boolean) => {
      if (!uid) return;
      const base = workerProfile ?? (await fetchWorkerProfile(uid));
      if (!base) return;
      if (enabled && !isReadyNowEligible(base)) {
        throw new Error('Complete name, location, and availability first.');
      }
      await setWorkerReadyNowStatus(uid, enabled);
      await refreshProfiles();
      await refreshGeoFeeds();
    },
    [uid, workerProfile, refreshProfiles, refreshGeoFeeds],
  );

  const uploadWorkerResume = useCallback(async () => {
    if (!uid) return null;
    try {
      const docMeta = await pickAndUploadResume({ uid });
      const docs = [...(workerProfile?.documents ?? []), docMeta];
      await persistWorkerProfile({ documents: docs });
      return docMeta;
    } catch {
      return null;
    }
  }, [uid, workerProfile?.documents, persistWorkerProfile]);

  const uploadEmployerLogo = useCallback(async () => {
    if (!uid) return null;
    const prev = employerProfile?.logoUrl;
    try {
      const url = await pickAndUploadEmployerLogo({ uid });
      await persistEmployerProfile({ logoUrl: url });
      if (prev && prev !== url) await removeEmployerMediaUrl(prev);
      return url;
    } catch {
      return null;
    }
  }, [uid, employerProfile?.logoUrl, persistEmployerProfile]);

  const uploadEmployerShowcasePhoto = useCallback(
    async (slotIndex?: number) => {
      if (!uid) return null;
      const existing = employerProfile?.showcasePhotoUrls ?? [];
      const slot =
        slotIndex ?? Math.min(existing.length, MAX_SHOWCASE_PHOTOS - 1);
      if (slot < 0 || slot >= MAX_SHOWCASE_PHOTOS) return null;
      const prev = existing[slot];
      try {
        const url = await pickAndUploadEmployerShowcasePhoto({ uid });
        const next = [...existing];
        if (slot < next.length) next[slot] = url;
        else next.push(url);
        const normalized = next.map((u) => u.trim()).filter(Boolean).slice(0, MAX_SHOWCASE_PHOTOS);
        await persistEmployerProfile({ showcasePhotoUrls: normalized });
        if (prev && prev !== url) await removeEmployerMediaUrl(prev);
        return url;
      } catch {
        return null;
      }
    },
    [uid, employerProfile?.showcasePhotoUrls, persistEmployerProfile],
  );

  const uploadEmployerShowcaseVideo = useCallback(
    async (slotIndex = 0) => {
      if (!uid) return null;
      const existing = employerProfile?.showcaseVideoUrls ?? [];
      if (slotIndex < 0 || slotIndex > 2) return null;
      const prev = existing[slotIndex];
      try {
        const url = await pickAndUploadEmployerShowcaseVideo({ uid });
        const next = [...existing];
        if (slotIndex < next.length) next[slotIndex] = url;
        else next.push(url);
        const normalized = next.map((u) => u.trim()).filter(Boolean).slice(0, 3);
        await persistEmployerProfile({ showcaseVideoUrls: normalized });
        if (prev && prev !== url) await removeEmployerMediaUrl(prev);
        return url;
      } catch {
        return null;
      }
    },
    [uid, employerProfile?.showcaseVideoUrls, persistEmployerProfile],
  );

  const uploadEmployerDocument = useCallback(async () => {
    if (!uid) return null;
    try {
      const docMeta = await pickAndUploadEmployerDocument({ uid });
      const docs = [...(employerProfile?.documents ?? []), docMeta];
      await persistEmployerProfile({ documents: docs });
      return docMeta;
    } catch {
      return null;
    }
  }, [uid, employerProfile?.documents, persistEmployerProfile]);

  const removeEmployerDocument = useCallback(
    async (index: number) => {
      const docs = [...(employerProfile?.documents ?? [])];
      if (index < 0 || index >= docs.length) return;
      const removed = docs[index];
      docs.splice(index, 1);
      await persistEmployerProfile({ documents: docs });
      await removeEmployerMediaUrl(removed.url);
    },
    [employerProfile?.documents, persistEmployerProfile],
  );

  const bumpPayrollRefresh = useCallback(() => {
    setPayrollRefresh((n) => n + 1);
    if (useMock) refreshPayrollLists();
  }, [useMock, refreshPayrollLists]);

  const fetchContractCreationSource = useCallback(async () => {
    if (!uid) {
      return { matches: [], jobs: [], conversations: [], companyName: '' };
    }
    return fetchContractCreationSourceData(uid);
  }, [uid]);

  const createEmployerContract = useCallback(
    async (params: Omit<CreateContractParams, 'employerUid'>) => {
      if (!uid) return;
      await createWorkContract({ ...params, employerUid: uid });
      bumpPayrollRefresh();
    },
    [uid, bumpPayrollRefresh],
  );

  const sendEmployerShift = useCallback(
    async (params: Omit<SendShiftParams, 'employerUid'>) => {
      if (!uid) return;
      await sendShiftToWorker({ ...params, employerUid: uid });
      bumpPayrollRefresh();
    },
    [uid, bumpPayrollRefresh],
  );

  const startEmployerShift = useCallback(
    async (contract: WorkContract, hourlyRate: number) => {
      if (!uid) return;
      await startShiftFromContract({ contract, employerUid: uid, hourlyRate });
      bumpPayrollRefresh();
    },
    [uid, bumpPayrollRefresh],
  );

  const completeEmployerShift = useCallback(
    async (shiftId: string, hoursWorked: number) => {
      if (!uid) return;
      await completeShiftLog({ shiftId, employerUid: uid, hoursWorked });
      bumpPayrollRefresh();
    },
    [uid, bumpPayrollRefresh],
  );

  const setEmployerShiftPaymentStatus = useCallback(
    async (shiftId: string, paymentStatus: 'processing' | 'paid') => {
      if (!uid) return;
      await updateShiftPaymentStatus({ shiftId, employerUid: uid, paymentStatus });
      bumpPayrollRefresh();
    },
    [uid, bumpPayrollRefresh],
  );

  const recordTalentSwipe = useCallback(
    async (workerTargetUid: string, jobId: string, action: 'like' | 'pass') => {
      if (!uid) return { unlocked: false };

      setTalentFeed((prev) => {
        const next = prev.filter((c) => c.uid !== workerTargetUid);
        if (next.length === 0) {
          queueMicrotask(() => void refreshGeoFeeds());
        }
        return next;
      });

      await saveSwipeAction({
        actorUid: uid,
        targetUid: workerTargetUid,
        action,
        actorRole: 'employer',
        targetRole: 'worker',
        jobId: action === 'like' ? jobId : null,
        sourceScreen: 'employer_talent',
      });
      if (action !== 'like') return { unlocked: false };
      return tryUnlockMutualMatch({ actorUid: uid, otherUid: workerTargetUid, jobId });
    },
    [uid, refreshGeoFeeds],
  );

  const value = useMemo<BackendContextValue>(
    () => ({
      useMock,
      activeJobs,
      workerJobFeed,
      employerJobs,
      workerLikes,
      talentFeed,
      conversations,
      workerContracts,
      employerContracts,
      shiftLogs,
      workerProfile,
      employerProfile,
      recordJobSwipe,
      recordTalentSwipe,
      setJobStatus: async (jobId, status) => {
        await updateJobStatus(jobId, status);
        setListRefresh((n) => n + 1);
      },
      sendMessage: async (conversationId, text) => {
        if (!uid) return;
        await sendChatMessage({ conversationId, senderUid: uid, text });
      },
      persistWorkerProfile,
      persistEmployerProfile,
      refreshProfiles,
      refreshGeoFeeds,
      userRefreshDiscovery,
      discoveryRefreshing,
      loadJobForm,
      saveJobPosting,
      uploadWorkerPhoto,
      uploadWorkerShowcasePhoto,
      uploadWorkerVideo,
      uploadWorkerResume,
      uploadEmployerLogo,
      uploadEmployerShowcasePhoto,
      uploadEmployerShowcaseVideo,
      uploadEmployerDocument,
      removeEmployerDocument,
      fetchContractCreationSource,
      createEmployerContract,
      sendEmployerShift,
      startEmployerShift,
      completeEmployerShift,
      setEmployerShiftPaymentStatus,
      setReadyNow,
    }),
    [
      useMock,
      activeJobs,
      workerJobFeed,
      employerJobs,
      workerLikes,
      talentFeed,
      conversations,
      workerContracts,
      employerContracts,
      shiftLogs,
      workerProfile,
      employerProfile,
      recordJobSwipe,
      recordTalentSwipe,
      persistWorkerProfile,
      persistEmployerProfile,
      uid,
      user?.email,
      refreshProfiles,
      refreshGeoFeeds,
      userRefreshDiscovery,
      discoveryRefreshing,
      loadJobForm,
      saveJobPosting,
      uploadWorkerPhoto,
      uploadWorkerShowcasePhoto,
      uploadWorkerVideo,
      uploadWorkerResume,
      uploadEmployerLogo,
      uploadEmployerShowcasePhoto,
      uploadEmployerShowcaseVideo,
      uploadEmployerDocument,
      removeEmployerDocument,
      fetchContractCreationSource,
      createEmployerContract,
      sendEmployerShift,
      startEmployerShift,
      completeEmployerShift,
      setEmployerShiftPaymentStatus,
      setReadyNow,
    ],
  );

  return <BackendContext.Provider value={value}>{children}</BackendContext.Provider>;
}

export function useBackend() {
  const ctx = useContext(BackendContext);
  if (!ctx) throw new Error('useBackend must be used within BackendProvider');
  return ctx;
}
