import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/pages/employer_home_page.dart';
import '../../features/admin/presentation/pages/admin_dashboard_page.dart';
import '../../features/auth/presentation/pages/sign_in_page.dart';
import '../../features/auth/presentation/pages/role_selection_page.dart';
import '../../features/auth/presentation/pages/sign_up_page.dart';
import '../../features/auth/presentation/pages/terms_and_conditions_page.dart';
import '../../features/auth/presentation/pages/web_auth_page.dart';
import '../../features/auth/presentation/pages/employer_onboarding_preview_page.dart';
import '../../features/auth/presentation/pages/employer_post_job_page.dart';
import '../../features/auth/presentation/pages/employer_candidates_page.dart';
import '../../features/auth/presentation/pages/employer_messages_page.dart';
import '../../features/auth/presentation/pages/employer_company_page.dart';
import '../../features/billing/presentation/pages/employer_billing_page.dart';
import '../../features/auth/presentation/pages/worker_home_page.dart';
import '../../features/auth/presentation/pages/worker_discover_page.dart';
import '../../features/auth/presentation/pages/worker_applications_page.dart';
import '../../features/auth/presentation/pages/worker_messages_page.dart';
import '../../features/auth/presentation/pages/worker_onboarding_preview_page.dart';
import '../../features/chat/presentation/pages/chat_page.dart';
import '../../features/employer_profile/presentation/pages/employer_profile_form_page.dart';
import '../../features/employer_profile/presentation/pages/employer_profile_setup_preview_page.dart';
import '../../features/geolocation/presentation/pages/location_setup_page.dart';
import '../../features/job_posting/presentation/pages/job_posting_detail_page.dart';
import '../../features/job_posting/presentation/pages/job_posting_form_page.dart';
import '../../features/notifications/presentation/pages/notification_center_page.dart';
import '../../features/swipe/presentation/pages/swipe_demo_page.dart';
import '../../features/worker_profile/presentation/pages/worker_profile_form_page.dart';
import '../../features/worker_profile/presentation/pages/worker_profile_setup_preview_page.dart';
import '../../features/worker_profile/presentation/pages/worker_profile_summary_page.dart';
import '../../features/splash/presentation/splash_page.dart';
import '../../features/onboarding/presentation/pages/worker_job_preferences_page.dart';
import '../../work_now_landing.dart';
import 'app_route_guard.dart';
import 'auth_router_refresh_notifier.dart';

final _authRouterRefreshNotifier = _buildRouterRefreshNotifier();

Listenable _buildRouterRefreshNotifier() {
  if (Firebase.apps.isEmpty) {
    return ValueNotifier<int>(0);
  }
  return AuthRouterRefreshNotifier();
}

final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

final GoRouter appRouter = GoRouter(
  navigatorKey: appNavigatorKey,
  initialLocation: SplashPage.routePath,
  redirect: AppRouteGuard.redirect,
  refreshListenable: _authRouterRefreshNotifier,
  routes: [
    GoRoute(
      path: AdminDashboardPage.routePath,
      name: AdminDashboardPage.routeName,
      builder: (context, state) => const AdminDashboardPage(),
    ),
    GoRoute(
      path: WorkNowLandingPage.routePath,
      name: WorkNowLandingPage.routeName,
      pageBuilder: (context, state) {
        final extra = state.extra;
        final launchExtra = extra is WorkNowLandingLaunchExtra
            ? extra
            : const WorkNowLandingLaunchExtra();
        return CustomTransitionPage<void>(
          key: state.pageKey,
          transitionDuration: launchExtra.fromSplash
              ? Duration.zero
              : const Duration(milliseconds: 280),
          reverseTransitionDuration: const Duration(milliseconds: 220),
          child: WorkNowLandingPage(launchExtra: launchExtra),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        );
      },
    ),
    GoRoute(
      path: SplashPage.routePath,
      name: SplashPage.routeName,
      builder: (context, state) => const SplashPage(),
    ),
    GoRoute(
      path: SignInPage.routePath,
      name: SignInPage.routeName,
      builder: (context, state) => const SignInPage(),
    ),
    GoRoute(
      path: TermsAndConditionsPage.routePath,
      name: TermsAndConditionsPage.routeName,
      builder: (context, state) => const TermsAndConditionsPage(),
    ),
    GoRoute(
      path: SignUpPage.routePath,
      name: SignUpPage.routeName,
      builder: (context, state) => const SignUpPage(),
    ),
    GoRoute(
      path: WebAuthPage.routePath,
      name: WebAuthPage.routeName,
      builder: (context, state) {
        final raw = state.uri.queryParameters['tab'];
        final tab = int.tryParse(raw ?? '') ?? 0;
        return WebAuthPage(initialTab: tab == 1 ? 1 : 0);
      },
    ),
    GoRoute(
      path: RoleSelectionPage.routePath,
      name: RoleSelectionPage.routeName,
      builder: (context, state) => const RoleSelectionPage(),
    ),
    GoRoute(
      path: WorkerOnboardingPreviewPage.routePath,
      name: WorkerOnboardingPreviewPage.routeName,
      builder: (context, state) => const WorkerOnboardingPreviewPage(),
    ),
    GoRoute(
      path: EmployerOnboardingPreviewPage.routePath,
      name: EmployerOnboardingPreviewPage.routeName,
      builder: (context, state) => const EmployerOnboardingPreviewPage(),
    ),
    GoRoute(
      path: WorkerHomePage.routePath,
      name: WorkerHomePage.routeName,
      builder: (context, state) => const WorkerHomePage(),
    ),
    GoRoute(
      path: WorkerDiscoverPage.routePath,
      name: WorkerDiscoverPage.routeName,
      builder: (context, state) => const WorkerDiscoverPage(),
    ),
    GoRoute(
      path: WorkerApplicationsPage.routePath,
      name: WorkerApplicationsPage.routeName,
      builder: (context, state) => const WorkerApplicationsPage(),
    ),
    GoRoute(
      path: WorkerMessagesPage.routePath,
      name: WorkerMessagesPage.routeName,
      redirect: (context, state) =>
          WorkerHomePage.routeWithTab(WorkerHomePage.tabMessages),
    ),
    GoRoute(
      path: WorkerProfileSummaryPage.routePath,
      name: WorkerProfileSummaryPage.routeName,
      builder: (context, state) => const WorkerProfileSummaryPage(),
    ),
    GoRoute(
      path: WorkerProfileFormPage.routePath,
      name: WorkerProfileFormPage.routeName,
      builder: (context, state) => const WorkerProfileFormPage(),
    ),
    GoRoute(
      path: LocationSetupPage.routePath,
      name: LocationSetupPage.routeName,
      builder: (context, state) => const LocationSetupPage(),
    ),
    GoRoute(
      path: WorkerProfileSetupPreviewPage.routePath,
      name: WorkerProfileSetupPreviewPage.routeName,
      builder: (context, state) => const WorkerProfileSetupPreviewPage(),
    ),
    GoRoute(
      path: WorkerJobPreferencesPage.routePath,
      name: WorkerJobPreferencesPage.routeName,
      builder: (context, state) => const WorkerJobPreferencesPage(),
    ),
    GoRoute(
      path: SwipeDemoPage.routePath,
      name: SwipeDemoPage.routeName,
      builder: (context, state) => const SwipeDemoPage(),
    ),
    GoRoute(
      path: EmployerHomePage.routePath,
      name: EmployerHomePage.routeName,
      builder: (context, state) => const EmployerHomePage(),
    ),
    GoRoute(
      path: EmployerPostJobPage.routePath,
      name: EmployerPostJobPage.routeName,
      redirect: (context, state) =>
          EmployerHomePage.routeWithTab(EmployerHomePage.tabJobs),
    ),
    GoRoute(
      path: EmployerCandidatesPage.routePath,
      name: EmployerCandidatesPage.routeName,
      builder: (context, state) => const EmployerCandidatesPage(),
    ),
    GoRoute(
      path: EmployerMessagesPage.routePath,
      name: EmployerMessagesPage.routeName,
      redirect: (context, state) =>
          EmployerHomePage.routeWithTab(EmployerHomePage.tabChat),
    ),
    GoRoute(
      path: EmployerCompanyPage.routePath,
      name: EmployerCompanyPage.routeName,
      redirect: (context, state) =>
          EmployerHomePage.routeWithTab(EmployerHomePage.tabCompany),
    ),
    GoRoute(
      path: EmployerBillingPage.routePath,
      name: EmployerBillingPage.routeName,
      builder: (context, state) => const EmployerBillingPage(),
    ),
    GoRoute(
      path: EmployerProfileFormPage.routePath,
      name: EmployerProfileFormPage.routeName,
      builder: (context, state) => const EmployerProfileFormPage(),
    ),
    GoRoute(
      path: EmployerProfileSetupPreviewPage.routePath,
      name: EmployerProfileSetupPreviewPage.routeName,
      builder: (context, state) => const EmployerProfileSetupPreviewPage(),
    ),
    GoRoute(
      path: JobPostingFormPage.routePath,
      name: JobPostingFormPage.routeName,
      builder: (context, state) => const JobPostingFormPage(),
    ),
    GoRoute(
      path: JobPostingFormPage.editRoutePath,
      name: '${JobPostingFormPage.routeName}-edit',
      builder: (context, state) =>
          JobPostingFormPage(jobId: state.pathParameters['jobId']),
    ),
    GoRoute(
      path: JobPostingDetailPage.routePath,
      name: JobPostingDetailPage.routeName,
      builder: (context, state) =>
          JobPostingDetailPage(jobId: state.pathParameters['jobId'] ?? ''),
    ),
    GoRoute(
      path: ChatPage.routePath,
      name: ChatPage.routeName,
      builder: (context, state) => ChatPage(
        conversationId: state.pathParameters['conversationId'] ?? '',
        otherParticipantName: state.uri.queryParameters['name'],
      ),
    ),
    GoRoute(
      path: NotificationCenterPage.routePath,
      name: NotificationCenterPage.routeName,
      builder: (context, state) => const NotificationCenterPage(),
    ),
  ],
  errorBuilder: (context, state) =>
      Scaffold(body: Center(child: Text('Route not found: ${state.uri}'))),
);
