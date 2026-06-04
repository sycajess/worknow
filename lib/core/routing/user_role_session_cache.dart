import '../../features/auth/domain/models/app_user_role.dart';
import 'user_role_session_cache_stub.dart'
    if (dart.library.html) 'user_role_session_cache_web.dart';

/// Local role cache on web (avoids Firestore `.get()` in route guard after restart).
abstract final class UserRoleSessionCache {
  static AppUserRole? read(String uid) => readUserRoleSession(uid);

  static void write(String uid, AppUserRole role) =>
      writeUserRoleSession(uid, role);

  static void clear(String uid) => clearUserRoleSession(uid);
}
