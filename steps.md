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
- [x] Implement backend match creation when both sides like each other.
- [x] Prevent duplicate matches and race conditions.
- [x] Create match records with participants + linked job.
- [x] Trigger match events for chat unlock and notifications.

### 7.1 Match decision ingestion and validation
- [x] Capture worker/employer `like` actions with normalized payloads (actor, target, role, jobId, timestamp).
- [x] Validate required references (users/job posting) before evaluating match creation.
- [x] Add idempotency keys or deterministic document IDs to avoid duplicate processing of same decision.

### 7.2 Mutual match detection and record creation
- [x] Implement match evaluation service that checks reciprocal `like` existence.
- [x] Create canonical match record containing participants, linked job, status, and created timestamps.
- [x] Ensure atomicity for creation using transaction/batched write patterns.

### 7.3 Duplicate/race-condition protection
- [x] Enforce unique match constraints per participant pair + job context.
- [x] Add transaction guards for concurrent swipe events arriving near-simultaneously.
- [x] Add retry-safe behavior so repeated client submissions do not create extra matches.

### 7.4 Match event fan-out and integration hooks
- [x] Emit match-created event payload for downstream chat unlock and notification flows.
- [x] Persist minimal event/audit metadata for observability and debugging.
- [x] Return deterministic match outcome states to clients (`created`, `already_exists`, `no_match_yet`).

## 8) Real-Time Chat
- [x] Create conversations/messages schema in Firestore.
- [x] Restrict chat creation to confirmed matches only.
- [x] Implement real-time chat UI (message list, send, read state basics).
- [x] Support attachments (documents/images) in chat.

### 8.1 Chat data model and repository foundation
- [x] Define Firestore schema for conversations, participants, messages, read markers, and timestamps.
- [x] Build repository/service interfaces for conversation lookup, message send, and stream subscriptions.
- [x] Add mappers/validators for message payload consistency across text and attachment types.

### 8.2 Match-gated conversation creation
- [x] Allow conversation creation only when a valid confirmed match exists.
- [x] Enforce participant-level access rules for conversation read/write operations.
- [x] Add safeguards against duplicate conversation threads for same match context.

### 8.3 Real-time messaging experience
- [x] Build chat screen with live message stream, message composer, and optimistic send behavior.
- [x] Add loading/empty/error/retry states and basic delivery/read indicators.
- [x] Implement pagination/cursor loading for long message histories.

### 8.4 Attachment pipeline for chat
- [x] Add image/document picking and upload to storage with progress/error states.
- [x] Persist attachment metadata in message documents (type, URL, filename, size).
- [x] Render attachment previews/actions in chat message bubbles.

## 9) Interview/Trial Shift Scheduling
- [x] Add quick scheduling actions inside chat.
- [x] Create schedule proposal + accept/decline flow.
- [x] Persist appointment status updates.
- [x] Add reminders/notifications for upcoming interviews/shifts.

### 9.1 Scheduling actions in chat surface
- [x] Add quick action entry points in chat for proposing interview/trial shift times.
- [x] Pre-fill participant and job context from the active match conversation.
- [x] Keep action UX lightweight with modal/sheet-based input.

### 9.2 Proposal and response workflow
- [x] Create schedule proposal model (proposer, proposed time(s), note, expiry, status).
- [x] Implement accept/decline/counter actions with clear status transitions.
- [x] Prevent invalid transitions and duplicate responses using server-side checks.

### 9.3 Appointment persistence and timeline updates
- [x] Persist finalized appointment records with canonical status history.
- [x] Reflect updates in both chat thread and dedicated scheduling data layer.
- [x] Add edit/cancel/reschedule hooks with audit fields (`updatedBy`, `updatedAt`).

### 9.4 Reminder and notification integration
- [x] Trigger reminders for upcoming confirmed interviews/shifts at configurable windows.
- [x] Send in-app/push notifications for proposal created, accepted, declined, and changed events.
- [x] Add fallback retry handling for missed notification dispatches.

## 10) Filters and Search Controls
- [x] Worker feed filters: distance, pay range, role category.
- [x] Employer feed filters: skills, availability window, visa status.
- [x] Save last-used filters per user.
- [x] Optimize query performance for combined filters.

### 10.1 Worker discovery filters
- [x] Implement worker-side controls for distance radius, pay range, and role category.
- [x] Apply filter state to discovery queries with clear default values and reset option.
- [x] Display active filter chips for quick visibility and removal.

### 10.2 Employer discovery filters
- [x] Implement employer-side controls for required skills, availability window, and visa status.
- [x] Support multi-select/toggle behavior for skills and availability preferences.
- [x] Keep filter UX lightweight (sheet/panel) without disrupting swipe flow.

### 10.3 Filter persistence and restore
- [x] Persist last-used filter selections per user profile/context.
- [x] Restore saved filters on app restart/session restore with version-safe defaults.
- [x] Add explicit clear-all action that resets persisted filter state.

### 10.4 Query performance and combined-filter tuning
- [x] Optimize repository queries/indexing strategy for common filter combinations.
- [x] Add pagination-aware filtered querying to avoid overfetching.
- [x] Add telemetry/logging for slow filter queries to guide further optimization.

## 11) "Ready to Work Now" Priority Feature
- [x] Add worker toggle for priority visibility.
- [x] Implement 48-hour expiry logic.
- [x] Boost ranking in employer discovery while active.
- [x] Show clear active/expired state in UI.

### 11.1 Priority toggle foundation
- [x] Add worker-facing toggle to enable/disable `Ready to Work Now` status.
- [x] Persist activation metadata (`isReadyNow`, `activatedAt`, `expiresAt`) in profile.
- [x] Enforce eligibility checks before allowing activation.

### 11.2 Expiry lifecycle and enforcement
- [x] Implement 48-hour expiry calculation on activation and refresh flows.
- [x] Auto-expire stale priority states via backend validation on reads/writes.
- [x] Prevent client clock drift issues by using server timestamp references.

### 11.3 Discovery ranking boost integration
- [x] Incorporate active priority signal into employer-side candidate ranking logic.
- [x] Ensure boost is bounded and does not break baseline relevance filtering.
- [x] Add guardrails so expired priority states never receive ranking boosts.

### 11.4 Priority state UX and feedback
- [x] Show active/expired countdown indicators in worker profile and discovery surfaces.
- [x] Add clear visual badge for priority-active workers in employer cards.
- [x] Provide user feedback events for activation success, nearing expiry, and expiry completion.

## 12) Ratings and Reviews
- Allow both sides to rate after completed shift/trial.
- Add optional written feedback.
- Compute and display aggregate rating on profiles.
- Add anti-abuse checks (only matched/completed interactions can review).

### 12.1 Ratings submission flow
- Add worker/employer rating action after completed shift/trial records.
- Support scalar score input (e.g., 1-5) with validation and required bounds.
- Store rater/ratee/match/job context in rating payload.

### 12.2 Optional written reviews
- Add optional free-text review field with length limits and moderation-safe validation.
- Persist review text alongside score and context metadata.
- Show confirmation/error states for review submit/update attempts.

### 12.3 Aggregate rating computation
- Compute profile-level aggregate metrics (average score, count, distribution).
- Update aggregates incrementally on rating create/update to avoid full re-scan.
- Display aggregate rating summary on worker/employer profile surfaces.

### 12.4 Abuse prevention and eligibility
- [x] Enforce eligibility checks (only matched + completed interactions can rate).
- [x] Prevent duplicate ratings per rater/ratee/job/shift context unless explicit edit flow.
- [x] Add audit fields and basic reporting flags for suspicious review patterns.

## 13) Notifications
- Push notification triggers for match, message, schedule updates.
- In-app notification center (basic activity timeline).
- Notification preferences per user.
- Deep-link into relevant screen from notification.

### 13.1 Notification event generation
- [x] Emit normalized notification events for match, message, and scheduling lifecycle updates.
- [x] Include actor, target, type, entity references, and timestamp metadata in each event.
- [x] Add idempotency keys to avoid duplicate notification dispatches.

### 13.2 Delivery channels (push + in-app)
- [x] Implement push delivery pipeline with retry-safe dispatch tracking.
- [x] Persist in-app notification entries for timeline/activity center rendering.
- [x] Mark channel-specific delivery status (`pending`, `sent`, `failed`) for observability.

### 13.3 User preferences and filtering
- [x] Add per-user notification preference model by category/channel.
- [x] Respect preference checks before dispatching push/in-app notifications.
- [x] Add mute/snooze controls and fallback defaults for new users.

### 13.4 Deep linking and navigation handling
- [x] Attach deep-link payloads to notification events for target screens.
- [x] Resolve payload safely on app open/background resume paths.
- [x] Handle stale/invalid deep links with graceful fallback navigation.

## 14) Security and Data Rules
- Define Firestore security rules for role-based access.
- Restrict profile, job, match, and chat document permissions.
- Validate critical writes through Cloud Functions where needed.
- Add basic audit logging for sensitive actions.

### 14.1 Role-based Firestore rules
- [x] Define role claims/profile checks for worker/employer read/write boundaries.
- [x] Restrict collection access by ownership and participant membership logic.
- [x] Add explicit deny-by-default guards for unmatched rule paths.

### 14.2 Resource permission hardening
- [x] Enforce document-level permissions for profiles, jobs, matches, chats, and scheduling docs.
- [x] Restrict write fields for sensitive status transitions and system-managed metadata.
- [x] Add tests/emulator rule cases for authorized vs unauthorized scenarios.

### 14.3 Server-side critical write validation
- [x] Route critical mutations (match creation, schedule finalize, review eligibility) through Functions.
- [x] Validate payload references and state transitions server-side before commit.
- [x] Return deterministic error codes/messages for rejected writes.

### 14.4 Audit logging baseline
- [x] Persist audit logs for sensitive actions (permissioned writes, status changes, moderation actions).
- [x] Include actor UID, target entity, action type, and timestamps.
- [x] Add lightweight retention/rotation strategy notes for audit collection growth.

## 15) Reliability and Performance
- [x] Add loading/empty/error states across main flows.
- [x] Implement retry and offline-friendly behavior where possible.
- [x] Optimize media upload/compression for profile video/images.
- [x] Reduce chat/swipe latency with caching and indexed queries.

### 15.1 UX state resilience
- [x] Ensure loading/empty/error/retry states exist across auth, swipe, chat, scheduling, and profile flows.
- [x] Standardize error copy and retry affordances for recoverable failures.
- [x] Add skeleton/progressive loading patterns for high-latency screens.

### 15.2 Retry + offline tolerance
- [x] Add retry wrappers/backoff for transient network failures on critical actions.
- [x] Introduce offline-safe queueing where user actions can be safely replayed.
- [x] Surface sync state indicators for pending/failed background retries.

### 15.3 Media performance optimization
- [x] Add image/video compression rules before upload with configurable quality thresholds.
- [x] Enforce file-size and duration caps with clear user feedback.
- [x] Track upload duration/error telemetry for tuning.

### 15.4 Query/caching performance
- [x] Add local caching strategy for hot discovery/chat reads.
- [x] Validate index coverage for frequent filtered/sorted queries.
- [x] Measure and reduce p95 latency for swipe feed and message stream fetches.

## 16) QA and Release Readiness (Technical)
- [x] Write unit tests for match logic, filters, expiry logic, and permissions.
- [x] Add widget/integration tests for auth, swipe, match, and chat critical flows.
- [x] Run end-to-end smoke tests on Android and iOS.
- [x] Prepare production build configs, monitoring, and crash tracking.

### 16.1 Unit test coverage
- [x] Add unit tests for match engine, scheduling transitions, filter logic, and ready-now expiry.
- [x] Add repository/service tests for payload validation and idempotency behavior.
- [x] Add permission/rule-adjacent logic tests for role-based access helpers.

### 16.2 Widget/integration critical-path tests
- [x] Cover auth onboarding, swipe decisions, match creation, chat messaging, and scheduling actions.
- [x] Validate loading/error/retry UI states in key screens.
- [x] Add regression tests for deep-link navigation from notifications.

### 16.3 Cross-platform smoke verification
- [x] Run smoke tests on Android and iOS for sign-in, discovery, chat, and schedule workflows.
- [x] Validate media pick/upload and notification receipt behavior on both platforms.
- [x] Record known platform-specific issues with mitigation notes.

### 16.4 Release hardening checklist
- [x] Finalize production build flavors/configs and secrets handling.
- [x] Enable monitoring/crash reporting dashboards and alert thresholds.
- [x] Verify deployment scripts and rollback plan for Firebase + app releases.
