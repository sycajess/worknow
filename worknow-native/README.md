# WorkNow — React Native (Expo)

Self-contained React Native rebuild of **WorkNow**, styled from Banani exports in `../design/banani/` and wired to Firebase project `worknow-3af75` (same as the Flutter app).

## Run locally

```bash
cd worknow-native
npm install
npm start
```

Press `a` for Android or scan the QR code in **Expo Go** for UI-only flows (email/password auth, mock data, navigation).

## Production / native features

These require a **development or production build** (not Expo Go):

| Feature | Package | Notes |
|---------|---------|--------|
| Google Sign-In | `@react-native-google-signin/google-signin` | After `npx expo prebuild`, run on device |
| Push notifications | `expo-notifications` | Physical device; tokens saved to Firestore `users/{uid}` |
| Agora video calls | `react-native-agora` | Camera/mic permissions in `app.json`; prebuild required |

Press `a` for Android or scan the QR code in **Expo Go** for UI-only flows (email/password auth). **Live Firestore is the default** (see `.env`).

For mock-only UI demos: `EXPO_PUBLIC_USE_MOCK_DATA=true npm start`
cp .env.example .env.local
# Set EXPO_PUBLIC_USE_MOCK_DATA=false for live Firestore
# Set EXPO_PUBLIC_AGORA_APP_ID + EXPO_PUBLIC_AGORA_APP_CERTIFICATE for RTC

npx expo prebuild
npx expo run:android   # or: npm run android:dev
npx expo run:ios       # or: npm run ios:dev
```

A dismissible **Development mode** banner appears in Expo Go and when mock data is enabled.

## Environment

| Variable | Purpose |
|----------|---------|
| `EXPO_PUBLIC_USE_MOCK_DATA` | `false` → live Firestore (default: mock) |
| `EXPO_PUBLIC_AGORA_APP_ID` | Agora RTC app id |
| `EXPO_PUBLIC_AGORA_APP_CERTIFICATE` | Dev token minting (use Cloud Function in prod) |
| `EXPO_PUBLIC_API_BASE_URL` | Optional hospitality skills API |

## Firebase

- **Project:** `worknow-3af75` (`src/firebase/config.ts`)
- **Native configs:** `google-services.json`, `GoogleService-Info.plist` (package `com.worknow.app`)

## Banani design sources

| Flow ID | Folder | RN usage |
|---------|--------|----------|
| `UlzpRvXrPS_g` | `worknow-hiring-app/` | Auth, landing, onboarding (excludes ProfileReview, JobPreferences) |
| `7dvZDZq3yJ78` | `swipehire/` | Worker & employer tab shells |

Themes: `src/theme/bananiOnboarding.ts`, `src/theme/bananiSwipeHire.ts`

## Navigation map

| Route | Screen |
|-------|--------|
| `/` | Redirect → `/splash` |
| `/splash` | Animated splash |
| `/landing` | Mobile landing swipe → `/landing-unfold` |
| `/landing-unfold` | Unfold hero → sign-up / sign-in |
| `/landing-web` | Scroll marketing page (Banani `Landing.jsx`) |
| `/sign-in`, `/sign-up` | Auth → `/role-selection` after sign-up |
| `/role-selection` | Worker → `/onboarding/worker-choice`, Employer → `/onboarding/employer-1` |
| `/onboarding/worker-choice` | CV vs manual path |
| `/onboarding/worker-cv` | CV upload flow → `/worker/home` |
| `/onboarding/worker-manual-1` … `3` | Manual steps → `/worker/home` |
| `/onboarding/employer-1`, `employer-2` | Company setup → `/employer/home` |
| `/worker/home` | Tabs: Likes, Work, Discover, Chats, Profile |
| `/employer/home` | Tabs: Talent, Chat, Jobs, Payroll, Company |
| `/job-form/new` | Create job posting (from Jobs tab **Post a Job**) |
| `/job-form/[id]` | Edit existing posting |
| `/admin` | Admin Control Center (**web only**, same Firestore actions as Flutter) |

Discover and Talent include **DetailOverlay** (info button on swipe card) with slide-up animation and real Storage URLs when available.

## Structure

```
worknow-native/
  app/              # expo-router routes
  src/
    components/     # SwipeCard, nav bars, Banani inputs, DetailOverlay
    screens/        # Screen implementations
    theme/          # Banani token maps
    firebase/       # JS SDK config
    config/         # dataMode, runtimeCapabilities
    lib/            # mediaUri, bananiMotion
```

## Moving out of this repo

Copy the entire `worknow-native` folder. Runtime does not depend on Flutter `lib/`—only Firebase config was mirrored from the parent project.

## Fidelity notes

Swipe cards use Banani enter + live-pill pulse animations (`src/lib/bananiMotion.ts`). Images prefer Firestore/Storage URLs via `src/lib/mediaUri.ts`, with Unsplash fallbacks only when empty. ProfileReview and JobPreferences are intentionally omitted.
