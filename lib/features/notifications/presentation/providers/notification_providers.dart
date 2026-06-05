import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/firebase_in_app_notification_repository.dart';
import '../../data/in_app_notifications_list_cache.dart';
import '../../data/watch_in_app_notifications.dart';
import '../../domain/models/in_app_notification.dart';

export '../utils/notification_display_resolver.dart';

void invalidateInAppNotifications(Ref ref, {String? uid}) {
  final resolvedUid =
      uid?.trim() ?? ref.read(authRepositoryProvider).getCurrentUser()?.uid;
  if (resolvedUid != null && resolvedUid.isNotEmpty) {
    InAppNotificationsListCache.instance.clearForUser(resolvedUid);
  }
  ref.invalidate(userInAppNotificationsProvider);
}

final inAppNotificationRepositoryProvider =
    Provider<FirebaseInAppNotificationRepository>(
      (ref) => FirebaseInAppNotificationRepository(
        ref.watch(firebaseFirestoreProvider),
      ),
    );

final userInAppNotificationsProvider =
    StreamProvider<List<InAppNotification>>((ref) {
      ref.keepAlive();
      final user = ref.watch(authStateChangesProvider).valueOrNull;
      if (user == null) {
        return Stream<List<InAppNotification>>.value(const []);
      }
      return watchInAppNotificationsWithCache(
        repository: ref.watch(inAppNotificationRepositoryProvider),
        uid: user.uid,
      );
    });

final unreadInAppNotificationCountProvider = Provider<int>((ref) {
  ref.watch(userInAppNotificationsProvider);
  final user = ref.watch(authStateChangesProvider).valueOrNull;
  if (user == null) return 0;

  final live =
      ref.watch(userInAppNotificationsProvider).valueOrNull ??
      InAppNotificationsListCache.instance.get(user.uid) ??
      const <InAppNotification>[];
  return unreadCountFromNotifications(live);
});
