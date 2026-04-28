# WorkNow Implementation Steps

## 1) Project Foundation
- [x] Initialize Flutter app structure (features, shared, core layers).
- [x] Set up environments (dev/staging/prod) and config handling.
- [x] Connect Firebase project (Auth, Firestore, Storage, Cloud Messaging).
- [x] Add state management, routing, dependency injection, and error logging base.

## 2) Authentication and User Roles
- [x] Implement sign up/sign in/sign out flows.
- [x] Add role selection during onboarding (`worker` or `employer`).
- [x] Persist role in user profile and enforce role-based screens/routes.
- [x] Add session restore and protected routes.

### 2.1 Auth foundation and data model
- [x] Set up auth repository/service interfaces and Riverpod providers.
- [x] Define user profile schema (`uid`, `email`, `role`, `createdAt`, `updatedAt`).
- [x] Add validation rules/constants for auth forms and role values.

### 2.2 Sign up/sign in/sign out flows
- [x] Build UI screens and form validation for sign up and sign in.
- [x] Implement Firebase Auth calls and standardized error handling/messages.
- [x] Add sign out action and clear any user-scoped in-memory state.

### 2.3 Onboarding role selection (routing-only first)
- [x] After initial auth, show a role choice screen (`worker` or `employer`).
- [x] Use the selected role only for immediate onboarding navigation.
- [x] Keep this step temporary until backend/profile persistence confirms role.

### 2.4 Persist role and enforce role-based access
- [x] Save final role in user profile after onboarding completion.
- [x] Load persisted role on app start and map it to allowed route groups.
- [x] Enforce role guards so worker/employer-only screens are protected.

### 2.5 Session restore and protected routes
- [x] Implement startup session restore from Firebase Auth current user.
- [x] Add route guards for unauthenticated and unauthorized access.
- [x] Redirect users to the right entry point (auth, worker home, employer home).

## 3) Worker Profile Module
- [x] Create worker profile form (name, role interests, skills, availability, location).
- [x] Add media upload (photo/video) to Firebase Storage.
- [x] Add profile completeness rules and validation.
- [x] Build worker profile view/edit screens.

### 3.1 Worker profile data model and form foundation
- [x] Define worker profile schema and Firestore mapping (name, interests, skills, availability, location, media URLs).
- [x] Build modular form sections with reusable input widgets and validators.
- [x] Add Riverpod providers/controllers for form state and save/update actions.

### 3.2 Media upload and profile completeness logic
- [x] Implement photo/video pickers with upload to Firebase Storage and progress/error states.
- [x] Save uploaded media URLs in worker profile and handle replacement/removal flows.
- [x] Add profile completeness scoring rules and block submission until required fields are valid.

### 3.3 Worker profile experience (view/edit)
- [x] Build worker profile summary screen for read-only viewing.
- [x] Build edit screen with prefilled data and update capability.
- [x] Add loading, empty, success, and error states across profile create/view/edit flows.

## 4) Employer Profile + Job Posting Module
- [x] Create employer profile form (company info, location, contact basics).
- [x] Implement job posting create/edit/archive.
- [x] Enforce required job fields (pay, schedule, role, location).
- [x] Build employer dashboard for managing active postings.

### 4.1 Employer profile foundation
- [x] Define employer profile schema and Firestore mapping (company name, location, contact basics, description).
- [x] Build modular employer profile form sections with reusable inputs and validators.
- [x] Add Riverpod providers/controllers for employer profile create/update/load flows.

### 4.2 Job posting management and validation
- [x] Define job posting schema and repository/service layer for create/edit/archive operations.
- [x] Build job posting form with required fields (pay, schedule, role, location) and strict validation rules.
- [x] Add status handling (`active`, `archived`) and update flows for existing postings.

### 4.3 Employer dashboard experience
- [x] Build employer dashboard list for active and archived postings with clear grouping.
- [x] Add loading, empty, success, and error states for profile and posting actions.
- [x] Add quick actions from dashboard cards (edit, archive/unarchive, view details).

## 5) Geolocation and Discovery Data Layer
- [x] Add permission flow for location access.
- [x] Store geo points for workers and jobs.
- [x] Implement radius-based query strategy for candidate/job discovery.
- [x] Add distance calculation display in cards.

### 5.1 Location permission and coordinate capture
- [x] Implement location permission request/denied/permanently-denied flows with clear UX messaging.
- [x] Capture current coordinates from device location services and normalize into a shared geo model.
- [x] Add fallback behavior for users who skip location access (limited discovery mode).

### 5.2 Geo data persistence and query layer
- [x] Store worker/job geo points in Firestore with consistent field structure and update timestamps.
- [x] Build repository/query methods for radius-based lookup around a reference point.
- [x] Add indexing strategy notes for geo-related fields to keep discovery queries performant.

### 5.3 Distance-aware discovery presentation
- [x] Compute distance between current user and candidate/job cards using geo coordinates.
- [x] Format and display distance labels consistently (e.g., km/mi with rounding rules).
- [x] Add loading/empty/error states for geolocation-powered discovery results.

## 6) Swipe Engine (Worker Side and Employer Side)
- [x] Build swipe card UI with smooth gestures and card stack behavior.
- [x] Show key card info (pay, role, distance, availability/skills).
- [x] Record swipe actions (`like` / `pass`) in backend.
- [x] Add pagination/prefetch to avoid swipe lag.

### 6.1 Swipe card foundation and gestures
- [x] Build reusable swipe card components and stack container for worker/employer discovery.
- [x] Implement smooth horizontal swipe gestures with thresholds, animations, and snap-back behavior.
- [x] Add card lifecycle callbacks (`onLike`, `onPass`, `onCardChanged`) for state updates.

### 6.2 Card content and action persistence
- [x] Populate cards with key fields (pay, role, distance, availability/skills) using normalized view models.
- [x] Add explicit action controls (buttons) as alternatives to gestures for accessibility.
- [x] Persist swipe actions (`like` / `pass`) to backend with metadata (actor, target, timestamp, context).

### 6.3 Feed performance and continuity
- [x] Add pagination strategy for discovery feeds with cursor-based loading.
- [x] Implement prefetch of upcoming cards to reduce visible latency during fast swipes.
- [x] Add loading/empty/error/retry states and guard against duplicate swipe submissions.

## 7) Mutual Match Logic
- Implement backend match creation when both sides like each other.
- Prevent duplicate matches and race conditions.
- Create match records with participants + linked job.
- Trigger match events for chat unlock and notifications.

## 8) Real-Time Chat
- Create conversations/messages schema in Firestore.
- Restrict chat creation to confirmed matches only.
- Implement real-time chat UI (message list, send, read state basics).
- Support attachments (documents/images) in chat.

## 9) Interview/Trial Shift Scheduling
- Add quick scheduling actions inside chat.
- Create schedule proposal + accept/decline flow.
- Persist appointment status updates.
- Add reminders/notifications for upcoming interviews/shifts.

## 10) Filters and Search Controls
- Worker feed filters: distance, pay range, role category.
- Employer feed filters: skills, availability window, visa status.
- Save last-used filters per user.
- Optimize query performance for combined filters.

## 11) "Ready to Work Now" Priority Feature
- Add worker toggle for priority visibility.
- Implement 48-hour expiry logic.
- Boost ranking in employer discovery while active.
- Show clear active/expired state in UI.

## 12) Ratings and Reviews
- Allow both sides to rate after completed shift/trial.
- Add optional written feedback.
- Compute and display aggregate rating on profiles.
- Add anti-abuse checks (only matched/completed interactions can review).

## 13) Notifications
- Push notification triggers for match, message, schedule updates.
- In-app notification center (basic activity timeline).
- Notification preferences per user.
- Deep-link into relevant screen from notification.

## 14) Security and Data Rules
- Define Firestore security rules for role-based access.
- Restrict profile, job, match, and chat document permissions.
- Validate critical writes through Cloud Functions where needed.
- Add basic audit logging for sensitive actions.

## 15) Reliability and Performance
- Add loading/empty/error states across main flows.
- Implement retry and offline-friendly behavior where possible.
- Optimize media upload/compression for profile video/images.
- Reduce chat/swipe latency with caching and indexed queries.

## 16) QA and Release Readiness (Technical)
- Write unit tests for match logic, filters, expiry logic, and permissions.
- Add widget/integration tests for auth, swipe, match, and chat critical flows.
- Run end-to-end smoke tests on Android and iOS.
- Prepare production build configs, monitoring, and crash tracking.
