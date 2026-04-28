import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/pages/employer_home_page.dart';
import '../../features/auth/presentation/pages/sign_in_page.dart';
import '../../features/auth/presentation/pages/role_selection_page.dart';
import '../../features/auth/presentation/pages/sign_up_page.dart';
import '../../features/auth/presentation/pages/employer_onboarding_preview_page.dart';
import '../../features/auth/presentation/pages/worker_home_page.dart';
import '../../features/auth/presentation/pages/worker_onboarding_preview_page.dart';
import '../../features/employer_profile/presentation/pages/employer_profile_form_page.dart';
import '../../features/geolocation/presentation/pages/location_setup_page.dart';
import '../../features/job_posting/presentation/pages/job_posting_detail_page.dart';
import '../../features/job_posting/presentation/pages/job_posting_form_page.dart';
import '../../features/swipe/presentation/pages/swipe_demo_page.dart';
import '../../features/worker_profile/presentation/pages/worker_profile_form_page.dart';
import '../../features/worker_profile/presentation/pages/worker_profile_summary_page.dart';
import '../../features/splash/presentation/splash_page.dart';
import 'app_route_guard.dart';
import 'auth_router_refresh_notifier.dart';

final _authRouterRefreshNotifier = _buildRouterRefreshNotifier();

Listenable _buildRouterRefreshNotifier() {
  if (Firebase.apps.isEmpty) {
    return ValueNotifier<int>(0);
  }
  return AuthRouterRefreshNotifier();
}

final GoRouter appRouter = GoRouter(
  initialLocation: SplashPage.routePath,
  redirect: AppRouteGuard.redirect,
  refreshListenable: _authRouterRefreshNotifier,
  routes: [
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
      path: SignUpPage.routePath,
      name: SignUpPage.routeName,
      builder: (context, state) => const SignUpPage(),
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
      path: EmployerProfileFormPage.routePath,
      name: EmployerProfileFormPage.routeName,
      builder: (context, state) => const EmployerProfileFormPage(),
    ),
    GoRoute(
      path: JobPostingFormPage.routePath,
      name: JobPostingFormPage.routeName,
      builder: (context, state) => const JobPostingFormPage(),
    ),
    GoRoute(
      path: JobPostingFormPage.editRoutePath,
      name: '${JobPostingFormPage.routeName}-edit',
      builder: (context, state) => JobPostingFormPage(
        jobId: state.pathParameters['jobId'],
      ),
    ),
    GoRoute(
      path: JobPostingDetailPage.routePath,
      name: JobPostingDetailPage.routeName,
      builder: (context, state) => JobPostingDetailPage(
        jobId: state.pathParameters['jobId'] ?? '',
      ),
    ),
  ],
  errorBuilder: (context, state) => Scaffold(
    body: Center(
      child: Text('Route not found: ${state.uri}'),
    ),
  ),
);
