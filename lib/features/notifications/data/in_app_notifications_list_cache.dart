import '../domain/models/in_app_notification.dart';

/// In-memory cache for fast notification bell + center reopen.
final class InAppNotificationsListCache {
  InAppNotificationsListCache._();

  static final InAppNotificationsListCache instance =
      InAppNotificationsListCache._();

  static const Duration ttl = Duration(minutes: 15);

  final Map<String, _Entry> _entries = <String, _Entry>{};

  List<InAppNotification>? get(String uid) {
    final entry = _entries[uid.trim()];
    if (entry == null) return null;
    if (DateTime.now().difference(entry.insertedAt) > ttl) {
      _entries.remove(uid.trim());
      return null;
    }
    return List<InAppNotification>.from(entry.notifications);
  }

  void put(String uid, List<InAppNotification> notifications) {
    final id = uid.trim();
    if (id.isEmpty) return;
    _entries[id] = _Entry(
      notifications: List<InAppNotification>.from(notifications),
      insertedAt: DateTime.now(),
    );
  }

  void clearForUser(String uid) {
    _entries.remove(uid.trim());
  }
}

class _Entry {
  _Entry({required this.notifications, required this.insertedAt});

  final List<InAppNotification> notifications;
  final DateTime insertedAt;
}
