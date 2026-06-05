import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../auth/auth_session.dart';
import '../firestore/firestore_get.dart';
import 'user_role_session_cache.dart';
import '../../features/auth/domain/models/app_user_role.dart';
import '../../features/admin/presentation/pages/admin_dashboard_page.dart';
import 'route_role_policy.dart';
import '../../features/auth/presentation/pages/employer_home_page.dart';
import '../../features/auth/presentation/pages/employer_onboarding_preview_page.dart';
import '../../features/auth/presentation/pages/role_selection_page.dart';
import '../../features/auth/presentation/pages/sign_in_page.dart';
import '../../features/auth/presentation/pages/sign_up_page.dart';
import '../../features/auth/presentation/pages/terms_and_conditions_page.dart';
import '../../features/auth/presentation/pages/web_auth_page.dart';
import '../../features/auth/presentation/pages/worker_home_page.dart';
import '../../features/auth/presentation/pages/worker_onboarding_preview_page.dart';
import '../../features/splash/presentation/splash_page.dart';
import '../../features/employer_profile/presentation/pages/employer_profile_form_page.dart';
import '../../features/employer_profile/presentation/pages/employer_profile_setup_preview_page.dart';
import '../../features/onboarding/presentation/pages/worker_job_preferences_page.dart';
import '../../features/worker_profile/presentation/pages/worker_profile_setup_preview_page.dart';
import '../../work_now_landing.dart';

class AppRouteGuard {
  const AppRouteGuard._();
  static const Set<String> _seedAdminEmails = {
    'main@worknow.com',
    'support@worknow.com',
  };

  static String? _cachedRoleUid;
  static AppUserRole? _cachedRole;

  /// Clears in-memory role cache (e.g. after sign-out).
  static void clearRoleCache() {
    final uid = _cachedRoleUid;
    _cachedRoleUid = null;
    _cachedRole = null;
    if (uid != null) {
      UserRoleSessionCache.clear(uid);
    }
  }

  static const Set<String> _publicPaths = {
    WorkNowLandingPage.routePath,
    SplashPage.routePath,
    SignInPage.routePath,
    TermsAndConditionsPage.routePath,
    SignUpPage.routePath,
    WebAuthPage.routePath,
  };

  static const Set<String> _onboardingPaths = {
    RoleSelectionPage.routePath,
    WorkerOnboardingPreviewPage.routePath,
    EmployerOnboardingPreviewPage.routePath,
    WorkerJobPreferencesPage.routePath,
    WorkerProfileSetupPreviewPage.routePath,
  };

  /// Employer can finish company setup after role is persisted (guard otherwise sends them home).
  static const Set<String> _employerCompanySetupPaths = {
    EmployerProfileFormPage.routePath,
    EmployerProfileSetupPreviewPage.routePath,
  };

  static Future<String?> redirect(
    BuildContext context,
    GoRouterState state,
  ) async {
    if (Firebase.apps.isEmpty) {
      return null;
    }

    final path = state.uri.path;

    if (!AuthSession.isInitialized) {
      if (path != SplashPage.routePath) {
        return SplashPage.routePath;
      }
      return null;
    }

    // Splash hosts the swipe landing for signed-out users until they navigate away.
    if (path == SplashPage.routePath) {
      return null;
    }

    // Marketing landing is for signed-out visitors only.
    if (path == WorkNowLandingPage.routePath) {
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) {
        return null;
      }
      return _redirectForSignedInUser(currentUser.uid);
    }

    final isPublic = _publicPaths.contains(path);
    final isOnboarding = _onboardingPaths.contains(path);
    final isWorkerRoute = path.startsWith('/worker/');
    final isEmployerRoute = path.startsWith('/employer/');
    final isAdminRoute = path.startsWith('/admin');
    final isProtected = !isPublic;

    if (isAdminRoute && !kIsWeb) {
      return WorkNowLandingPage.routePath;
    }

    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      if (isAdminRoute) {
        return null;
      }
      if (isProtected) {
        return WorkNowLandingPage.routePath;
      }
      return null;
    }

    if (_isSeedAdmin(currentUser)) {
      if (!isAdminRoute) {
        return AdminDashboardPage.routePath;
      }
      return null;
    }

    final role = await _loadPersistedRole(currentUser.uid);

    if (role == null) {
      if (isAdminRoute) {
        return WorkNowLandingPage.routePath;
      }
      if (isPublic) {
        return RoleSelectionPage.routePath;
      }
      if (isWorkerRoute || isEmployerRoute) {
        return RoleSelectionPage.routePath;
      }
      return null;
    }

    final homePath = _homePathForRole(role);

    if (isPublic ||
        (isOnboarding && !_employerCompanySetupPaths.contains(path))) {
      return homePath;
    }

    if (role == AppUserRole.admin && !isAdminRoute) {
      return AdminDashboardPage.routePath;
    }

    if (!RouteRolePolicy.isRoleAllowedForPath(role, path)) {
      return homePath;
    }

    return null;
  }

  /// Destination after the branded splash animation completes.
  static Future<String> resolvePostSplashDestination() async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      return WorkNowLandingPage.routePath;
    }
    if (_isSeedAdmin(currentUser)) {
      return AdminDashboardPage.routePath;
    }
    return await _redirectForSignedInUser(currentUser.uid) ??
        WorkNowLandingPage.routePath;
  }

  static Future<String?> _redirectForSignedInUser(String uid) async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser != null && _isSeedAdmin(currentUser)) {
      return AdminDashboardPage.routePath;
    }
    final role = await _loadPersistedRole(uid);
    if (role == null) {
      return RoleSelectionPage.routePath;
    }
    return _homePathForRole(role);
  }

  static Future<AppUserRole?> _loadPersistedRole(String uid) async {
    if (_cachedRoleUid == uid) {
      return _cachedRole;
    }

    if (kIsWeb) {
      final sessionRole = UserRoleSessionCache.read(uid);
      if (sessionRole != null) {
        _cachedRoleUid = uid;
        _cachedRole = sessionRole;
        return sessionRole;
      }
    }

    try {
      final snapshot = await firestoreGetOnce(
        FirebaseFirestore.instanceFor(
          app: Firebase.app(),
          databaseId: 'default',
        ).collection('users').doc(uid),
        preferCache: true,
      );
      final data = snapshot.data();
      AppUserRole? role;
      if (data != null) {
        final rawRole = data['role'];
        if (rawRole is String && rawRole.isNotEmpty) {
          role = AppUserRole.fromValue(rawRole);
        }
      }
      _cachedRoleUid = uid;
      _cachedRole = role;
      if (role != null) {
        UserRoleSessionCache.write(uid, role);
      }
      return role;
    } catch (_) {
      _cachedRoleUid = uid;
      _cachedRole = null;
      return null;
    }
  }

  static String _homePathForRole(AppUserRole role) {
    return switch (role) {
      AppUserRole.worker => WorkerHomePage.routePath,
      AppUserRole.employer => EmployerHomePage.routePath,
      AppUserRole.admin => AdminDashboardPage.routePath,
    };
  }

  static bool _isSeedAdmin(User user) {
    final email = user.email?.trim().toLowerCase() ?? '';
    return _seedAdminEmails.contains(email);
  }
}
