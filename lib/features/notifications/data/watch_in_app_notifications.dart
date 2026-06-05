import 'dart:async';

import '../domain/models/in_app_notification.dart';
import 'firebase_in_app_notification_repository.dart';
import 'in_app_notifications_list_cache.dart';

/// Emits cached notifications immediately, then live Firestore updates.
Stream<List<InAppNotification>> watchInAppNotificationsWithCache({
  required FirebaseInAppNotificationRepository repository,
  required String uid,
  int limit = 50,
}) {
  final trimmedUid = uid.trim();
  if (trimmedUid.isEmpty) {
    return Stream<List<InAppNotification>>.value(const []);
  }

  final cached = InAppNotificationsListCache.instance.get(trimmedUid);

  Stream<List<InAppNotification>> live() {
    return repository.watchForUid(trimmedUid, limit: limit).map(
      (notifications) {
        InAppNotificationsListCache.instance.put(trimmedUid, notifications);
        return notifications;
      },
    );
  }

  return Stream.multi((controller) {
    var emittedInitial = false;
    void emitInitial(List<InAppNotification> value) {
      if (emittedInitial) return;
      emittedInitial = true;
      controller.add(value);
    }

    if (cached != null && cached.isNotEmpty) {
      emitInitial(cached);
    }
    final firstEmissionFallback = Timer(const Duration(seconds: 2), () {
      emitInitial(cached ?? const <InAppNotification>[]);
    });
    final subscription = live().listen(
      (notifications) {
        if (!emittedInitial) {
          emitInitial(notifications);
        } else {
          controller.add(notifications);
        }
      },
      onError: (error, stackTrace) {
        emitInitial(cached ?? const <InAppNotification>[]);
        controller.addError(error, stackTrace);
      },
    );
    controller.onCancel = () {
      firstEmissionFallback.cancel();
      return subscription.cancel();
    };
  });
}

int unreadCountFromNotifications(List<InAppNotification> notifications) {
  return notifications.where((notification) => !notification.read).length;
}
