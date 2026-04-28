import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/domain/models/app_user_role.dart';
import '../../features/auth/presentation/pages/employer_home_page.dart';
import '../../features/auth/presentation/pages/employer_onboarding_preview_page.dart';
import '../../features/auth/presentation/pages/role_selection_page.dart';
import '../../features/auth/presentation/pages/sign_in_page.dart';
import '../../features/auth/presentation/pages/sign_up_page.dart';
import '../../features/auth/presentation/pages/worker_home_page.dart';
import '../../features/auth/presentation/pages/worker_onboarding_preview_page.dart';
import '../../features/splash/presentation/splash_page.dart';

class AppRouteGuard {
  const AppRouteGuard._();

  static const Set<String> _publicPaths = {
    SplashPage.routePath,
    SignInPage.routePath,
    SignUpPage.routePath,
  };

  static const Set<String> _onboardingPaths = {
    RoleSelectionPage.routePath,
    WorkerOnboardingPreviewPage.routePath,
    EmployerOnboardingPreviewPage.routePath,
  };

  static Future<String?> redirect(BuildContext context, GoRouterState state) async {
    if (Firebase.apps.isEmpty) {
      return null;
    }

    final path = state.uri.path;
    final isPublic = _publicPaths.contains(path);
    final isOnboarding = _onboardingPaths.contains(path);
    final isWorkerRoute = path.startsWith('/worker/');
    final isEmployerRoute = path.startsWith('/employer/');
    final isProtected = !isPublic;

    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      if (isProtected) {
        return SignInPage.routePath;
      }
      return null;
    }

    final role = await _loadPersistedRole(currentUser.uid);

    if (role == null) {
      if (isPublic) {
        return RoleSelectionPage.routePath;
      }
      if (isWorkerRoute || isEmployerRoute) {
        return RoleSelectionPage.routePath;
      }
      return null;
    }

    final homePath = _homePathForRole(role);

    if (isPublic || isOnboarding) {
      return homePath;
    }

    if (isWorkerRoute && role != AppUserRole.worker) {
      return homePath;
    }
    if (isEmployerRoute && role != AppUserRole.employer) {
      return homePath;
    }

    return null;
  }

  static Future<AppUserRole?> _loadPersistedRole(String uid) async {
    try {
      final snapshot =
          await FirebaseFirestore.instance.collection('users').doc(uid).get();
      final data = snapshot.data();
      if (data == null) {
        return null;
      }
      final rawRole = data['role'];
      if (rawRole is! String || rawRole.isEmpty) {
        return null;
      }
      return AppUserRole.fromValue(rawRole);
    } catch (_) {
      return null;
    }
  }

  static String _homePathForRole(AppUserRole role) {
    return switch (role) {
      AppUserRole.worker => WorkerHomePage.routePath,
      AppUserRole.employer => EmployerHomePage.routePath,
    };
  }
}
