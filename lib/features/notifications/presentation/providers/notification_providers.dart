import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/firebase_in_app_notification_repository.dart';
import '../../domain/models/in_app_notification.dart';

export '../utils/notification_display_resolver.dart';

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
      return ref
          .watch(inAppNotificationRepositoryProvider)
          .watchForUid(user.uid);
    });

final unreadInAppNotificationCountProvider = StreamProvider<int>((ref) {
  ref.keepAlive();
  final user = ref.watch(authStateChangesProvider).valueOrNull;
  if (user == null) {
    return Stream<int>.value(0);
  }
  return ref
      .watch(inAppNotificationRepositoryProvider)
      .watchUnreadCount(user.uid);
});
