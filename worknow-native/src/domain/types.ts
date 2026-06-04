import type { UserRole } from '../lib/session';

export type JobPostingStatus = 'active' | 'closed' | 'draft';

export type JobPosting = {
  id: string;
  employerUid: string;
  title: string;
  role: string;
  pay: string;
  schedule: string;
  location: string;
  description: string;
  requiredSkills: string;
  status: JobPostingStatus;
  sector?: string | null;
  imageUrl?: string | null;
  createdAt: Date;
  updatedAt: Date;
};

export type WorkerProfileDocument = {
  url: string;
  name: string;
  sizeBytes: number;
  uploadedAtMs: number;
};

export type WorkerProfile = {
  uid: string;
  firstName: string;
  middleName: string;
  lastName: string;
  roleInterests: string[];
  skills: string[];
  availability: string;
  location: string;
  photoUrl?: string | null;
  videoUrl?: string | null;
  showcasePhotoUrls?: string[];
  showcaseVideoUrls?: string[];
  documents?: WorkerProfileDocument[];
  isReadyNow: boolean;
  activatedAt?: Date | null;
  expiresAt?: Date | null;
  createdAt: Date;
  updatedAt: Date;
};

export type EmployerProfile = {
  uid: string;
  companyName: string;
  location: string;
  contactName: string;
  contactEmail: string;
  contactPhone: string;
  description: string;
  logoUrl?: string | null;
  showcasePhotoUrls?: string[];
  showcaseVideoUrls?: string[];
  documents?: WorkerProfileDocument[];
  createdAt: Date;
  updatedAt: Date;
};

export type SwipeAction = {
  id: string;
  actorUid: string;
  targetUid: string;
  actorRole: UserRole;
  targetRole: UserRole;
  action: 'like' | 'pass';
  jobId?: string | null;
  sourceScreen: string;
  inputMethod: string;
  timestamp: Date;
};

export type ChatConversation = {
  id: string;
  matchId: string;
  participantUids: string[];
  workerUid?: string | null;
  employerUid?: string | null;
  lastMessageText?: string | null;
  lastMessageAt?: Date | null;
  updatedAt: Date;
};

export type ChatMessage = {
  id: string;
  conversationId: string;
  senderUid: string;
  type: 'text';
  text?: string | null;
  createdAt: Date;
};

export type WorkContract = {
  id: string;
  matchId: string;
  jobId: string;
  conversationId: string;
  employerUid: string;
  workerUid: string;
  jobTitle: string;
  companyName: string;
  payRateLabel: string;
  scheduleLabel: string;
  jobLocation: string;
  termsOfWork?: string;
  status: string;
  updatedAt: Date;
};

export type ShiftLog = {
  id: string;
  contractId: string;
  matchId: string;
  jobId?: string;
  conversationId?: string;
  workerUid: string;
  employerUid: string;
  shiftStatus: string;
  paymentStatus: string;
  hourlyRate: number;
  hoursWorked: number;
  totalPay: number;
  updatedAt: Date;
};

export type InAppNotification = {
  id: string;
  eventType: string;
  title: string;
  body: string;
  read: boolean;
  createdAt: Date;
  conversationId?: string | null;
  matchId?: string | null;
  deepLink?: {
    routePath?: string;
    fallbackRoutePath?: string;
    context?: Record<string, unknown>;
  } | null;
};

export type DiscoverCandidate = {
  uid: string;
  displayName: string;
  subtitle: string;
  location: string;
  pay: string;
  tags: string[];
  imageUri?: string;
  galleryUris?: string[];
  ratingLabel?: string | null;
  ratingCount?: number;
};

export type ScheduleProposalStatus = 'pending' | 'accepted' | 'declined' | 'countered';

export type ScheduleProposal = {
  id: string;
  conversationId: string;
  matchId: string;
  proposerUid: string;
  proposedAt: Date;
  status: ScheduleProposalStatus;
  scheduleType: string;
  jobId?: string | null;
  note?: string | null;
  lastResponderUid?: string | null;
  updatedAt: Date;
};

export type ScheduleAppointmentStatus = 'confirmed' | 'rescheduled' | 'cancelled' | 'completed';

export type ScheduleAppointment = {
  id: string;
  conversationId: string;
  matchId: string;
  proposalId: string;
  scheduledAt: Date;
  status: ScheduleAppointmentStatus;
  scheduleType: string;
  updatedBy: string;
  updatedAt: Date;
  jobId?: string | null;
};

export type RatingSummary = {
  average: number;
  count: number;
};

export type RatingReview = {
  id: string;
  raterUid: string;
  rateeUid: string;
  score: number;
  reviewText?: string | null;
  createdAt: Date;
};
