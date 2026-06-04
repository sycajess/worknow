// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html show window;

import '../../features/auth/domain/models/app_user_role.dart';

String _key(String uid) => 'worknow_user_role_$uid';

AppUserRole? readUserRoleSession(String uid) {
  try {
    final raw = html.window.localStorage[_key(uid)];
    if (raw == null || raw.isEmpty) return null;
    return AppUserRole.fromValue(raw);
  } catch (_) {
    return null;
  }
}

void writeUserRoleSession(String uid, AppUserRole role) {
  try {
    html.window.localStorage[_key(uid)] = role.value;
  } catch (_) {}
}

void clearUserRoleSession(String uid) {
  try {
    html.window.localStorage.remove(_key(uid));
  } catch (_) {}
}