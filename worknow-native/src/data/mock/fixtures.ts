import { PLACEHOLDER_IMAGES } from '../../lib/placeholders';
import type {
  ChatConversation,
  ChatMessage,
  DiscoverCandidate,
  EmployerProfile,
  InAppNotification,
  JobPosting,
  RatingReview,
  ShiftLog,
  SwipeAction,
  WorkContract,
  WorkerProfile,
} from '../../domain/types';

const now = new Date();

export const MOCK_EMPLOYER_UID = 'mock-employer-1';
export const MOCK_WORKER_UID = 'mock-worker-1';
export const MOCK_JOB_ID = 'mock-job-senior-barista';

export const mockJobs: JobPosting[] = [
  {
    id: MOCK_JOB_ID,
    employerUid: MOCK_EMPLOYER_UID,
    title: 'Senior Barista',
    role: 'Barista',
    pay: '$25.00/hr',
    schedule: 'Mon - Fri • 08:00 AM - 04:00 PM',
    location: 'SOMA, San Francisco',
    description: 'Specialty espresso, latte art, high-volume service.',
    requiredSkills: 'Latte Art, POS',
    status: 'active',
    imageUrl: PLACEHOLDER_IMAGES.swipeJob,
    createdAt: now,
    updatedAt: now,
  },
  {
    id: 'mock-job-weekend-cashier',
    employerUid: MOCK_EMPLOYER_UID,
    title: 'Weekend Cashier',
    role: 'Cashier',
    pay: '$19.00/hr',
    schedule: 'Sat - Sun • 10:00 AM - 06:00 PM',
    location: 'SOMA, San Francisco',
    description: 'Weekend register and customer service.',
    requiredSkills: 'POS, Customer Care',
    status: 'closed',
    createdAt: now,
    updatedAt: now,
  },
];

export const mockWorkers: DiscoverCandidate[] = [
  {
    uid: 'mock-worker-alex',
    displayName: 'Alex Chen',
    subtitle: 'Specialty Barista • 3.5 years experience',
    location: 'San Francisco • 2.1 mi',
    pay: '$24.00/hr',
    tags: ['Latte Art Pro', 'ServSafe Mgr'],
    imageUri: PLACEHOLDER_IMAGES.swipeWorker,
    ratingLabel: '4.8',
    ratingCount: 12,
  },
];

export const mockRatingReviews: RatingReview[] = [
  {
    id: 'rating-1',
    raterUid: MOCK_EMPLOYER_UID,
    rateeUid: 'mock-worker-alex',
    score: 5,
    reviewText: 'Excellent latte art and calm under morning rush.',
    createdAt: now,
  },
  {
    id: 'rating-2',
    raterUid: 'mock-employer-2',
    rateeUid: 'mock-worker-alex',
    score: 4,
    reviewText: 'Reliable, friendly with customers.',
    createdAt: now,
  },
];

export const mockWorkerProfile: WorkerProfile = {
  uid: MOCK_WORKER_UID,
  firstName: 'Alex',
  middleName: '',
  lastName: 'Chen',
  roleInterests: ['Barista', 'Cocktail Bars'],
  skills: ['Latte Art', 'POS Cashier', 'ServSafe'],
  availability: 'Mon - Fri • 07:00 AM - 05:00 PM',
  location: 'SOMA, San Francisco',
  photoUrl: PLACEHOLDER_IMAGES.profileHero,
  showcaseVideoUrls: [],
  isReadyNow: true,
  createdAt: now,
  updatedAt: now,
};

export const mockEmployerProfile: EmployerProfile = {
  uid: MOCK_EMPLOYER_UID,
  companyName: 'Artisanal Coffee Lab',
  location: 'SOMA, San Francisco',
  contactName: 'Marcus Lee',
  contactEmail: 'marcus@artisanalcoffee.test',
  contactPhone: '+1 415 555 0100',
  description: 'Specialty coffee & pastries in SOMA.',
  logoUrl: PLACEHOLDER_IMAGES.company,
  showcasePhotoUrls: [],
  showcaseVideoUrls: [],
  createdAt: now,
  updatedAt: now,
};

export const mockSwipeActions: SwipeAction[] = [
  {
    id: 'mock-like-1',
    actorUid: MOCK_WORKER_UID,
    targetUid: MOCK_JOB_ID,
    actorRole: 'worker',
    targetRole: 'employer',
    action: 'like',
    jobId: MOCK_JOB_ID,
    sourceScreen: 'worker_discover',
    inputMethod: 'button',
    timestamp: now,
  },
];

export const mockConversations: ChatConversation[] = [
  {
    id: 'conversation_mock_match_1',
    matchId: 'mock_match_1',
    participantUids: [MOCK_WORKER_UID, MOCK_EMPLOYER_UID],
    workerUid: MOCK_WORKER_UID,
    employerUid: MOCK_EMPLOYER_UID,
    lastMessageText: 'Hey Alex, we loved your bio! Can you start this Friday?',
    lastMessageAt: now,
    updatedAt: now,
  },
];

export const mockMessages: Record<string, ChatMessage[]> = {
  conversation_mock_match_1: [
    {
      id: 'msg-1',
      conversationId: 'conversation_mock_match_1',
      senderUid: MOCK_EMPLOYER_UID,
      type: 'text',
      text: 'Hey Alex, we loved your bio! Can you start this Friday?',
      createdAt: now,
    },
  ],
};

export const mockContracts: WorkContract[] = [
  {
    id: 'mock-contract-1',
    matchId: 'mock_match_1',
    jobId: MOCK_JOB_ID,
    conversationId: 'conversation_mock_match_1',
    employerUid: MOCK_EMPLOYER_UID,
    workerUid: MOCK_WORKER_UID,
    jobTitle: 'Lead Specialty Barista',
    companyName: 'Artisanal Coffee Lab',
    payRateLabel: '$25.00/hr',
    scheduleLabel: 'Fri Oct 27 • 08:00 - 16:00',
    jobLocation: 'SOMA, San Francisco',
    termsOfWork: 'Follow agreed shift schedule and safety requirements.',
    status: 'accepted',
    updatedAt: now,
  },
];

export const mockShiftLogs: ShiftLog[] = [
  {
    id: 'mock-shift-1',
    contractId: 'mock-contract-1',
    matchId: 'mock_match_1',
    workerUid: MOCK_WORKER_UID,
    employerUid: MOCK_EMPLOYER_UID,
    shiftStatus: 'completed',
    paymentStatus: 'paid',
    hourlyRate: 25,
    hoursWorked: 8,
    totalPay: 200,
    updatedAt: now,
  },
];

export const mockNotifications: InAppNotification[] = [
  {
    id: 'mock-notif-1',
    eventType: 'match_created',
    title: 'New match',
    body: 'Artisanal Coffee Lab liked you back for Senior Barista.',
    read: false,
    createdAt: now,
    matchId: 'match_mock_pair',
    deepLink: { routePath: '/notifications', fallbackRoutePath: '/notifications' },
  },
  {
    id: 'mock-notif-2',
    eventType: 'chat_message',
    title: 'New message',
    body: 'Thanks for applying — when can you start?',
    read: false,
    createdAt: now,
    conversationId: 'mock-conversation-1',
    deepLink: { routePath: '/chat/mock-conversation-1', fallbackRoutePath: '/notifications' },
  },
];
