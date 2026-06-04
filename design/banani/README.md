# Banani design exports (source JSX)

This folder contains **the actual React/JSX code** exported from Banani via the Cursor MCP tool `banani_get_selected_designs` — not Flutter.

## How Banani is used in this project

| What you get from Banani | What the Flutter app uses today |
|--------------------------|----------------------------------|
| **JSX + Tailwind** screen files | **Dart widgets** rebuilt by hand to *look like* the design |
| `style.css` theme tokens | `worknow_banani_palette.dart` / `banani_swipe_hire_theme.dart` |
| Shared components (`SwipeCard.jsx`, nav bars, etc.) | Custom Flutter widgets (`banani_*`, `SwipeCardStack`, etc.) |

So: **we do not run Banani code in the app.** We read the export and approximate it in Flutter. That is why the web landing can look wrong if the wrong screen was used or the Flutter layout diverged from `Landing.jsx`.

## Flows in this folder

### `worknow-hiring-app/` (flow `UlzpRvXrPS_g`)

Splash → landing → auth → onboarding → role selection.

| Screen file | Banani name |
|-------------|-------------|
| `screens/Splash.jsx` | Splash |
| `screens/MobileLandingSwipe.jsx` | Mobile landing (swipe) |
| `screens/MobileLandingUnfold.jsx` | Mobile landing (unfolded) |
| `screens/Landing.jsx` | **Web/desktop landing** (full marketing page) |
| `screens/Login.jsx` | Sign in |
| `screens/SignUp.jsx` | Sign up |
| `screens/RoleSelection.jsx` | Role selection |
| `screens/Onboarding*.jsx` | Worker / employer onboarding steps |

### `swipehire/` (flow `7dvZDZq3yJ78`)

Worker + employer **main app tabs** after sign-in.

| Screen file | Tab |
|-------------|-----|
| `screens/WorkerDiscover.jsx` | Discover |
| `screens/WorkerLikes.jsx` | Likes |
| `screens/WorkerWork.jsx` | Work |
| `screens/WorkerChats.jsx` | Chats |
| `screens/WorkerProfile.jsx` | Profile |
| `screens/EmployerTalent.jsx` | Talent |
| `screens/EmployerChat.jsx` | Chat |
| `screens/EmployerJobs.jsx` | Jobs |
| `screens/EmployerPayroll.jsx` | Payroll |
| `screens/EmployerCompany.jsx` | Company |
| + `ProfileReview.jsx`, `JobPreferences.jsx` | Onboarding extras |

Shared: `components/SwipeCard.jsx`, `components/EmployerNavBar.jsx`, `style.css`

## Refresh exports from Banani

1. In [Banani](https://app.banani.co), open your flow and **select all screens** you want.
2. In Cursor, ensure the **Banani MCP** server is connected.
3. Run: `node tools/export_banani_designs.mjs`  
   (or ask the agent to call `banani_get_selected_designs` and re-run the script after saving the JSON response).

## Web landing note

The real Banani **web** landing is `worknow-hiring-app/screens/Landing.jsx` (full desktop layout with navbar, hero, bento grid, footer).

The Flutter file `lib/shared/presentation/widgets/banani_web_landing.dart` is a separate implementation — compare it to `Landing.jsx` when fixing the web landing.
