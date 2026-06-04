import '../../features/auth/domain/models/app_user_role.dart';

/// Role checks for route prefixes used by [AppRouteGuard] (no Flutter imports).
abstract final class RouteRolePolicy {
  static bool isRoleAllowedForPath(AppUserRole role, String path) {
    if (path.startsWith('/admin')) {
      return role == AppUserRole.admin;
    }
    if (path.startsWith('/worker/')) {
      return role == AppUserRole.worker;
    }
    if (path.startsWith('/employer/')) {
      return role == AppUserRole.employer;
    }
    return true;
  }
}
