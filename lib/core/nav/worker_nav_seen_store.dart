import 'dart:async';

import 'nav_seen_local_storage.dart';

/// Tracks when the worker last viewed Likes / Chat / Work tabs (per uid).
final class WorkerNavSeenStore {
  WorkerNavSeenStore._();

  static final WorkerNavSeenStore instance = WorkerNavSeenStore._();

  final Map<String, DateTime> _incomingLikesSeenAt = <String, DateTime>{};
  final Map<String, DateTime> _chatTabSeenAt = <String, DateTime>{};
  final Map<String, DateTime> _workTabSeenAt = <String, DateTime>{};
  final Set<String> _hydrated = <String>{};

  final StreamController<void> _changes = StreamController<void>.broadcast();

  Stream<void> get changes => _changes.stream;

  Future<void> hydrateForUser(String uid) async {
    final id = uid.trim();
    if (id.isEmpty || _hydrated.contains(id)) return;
    _hydrated.add(id);

    final snapshot = await loadWorkerNavSeen(id);
    final incoming = snapshot['incomingLikes'];
    final chat = snapshot['chat'];
    final work = snapshot['work'];
    if (incoming != null) _incomingLikesSeenAt[id] = incoming;
    if (chat != null) _chatTabSeenAt[id] = chat;
    if (work != null) _workTabSeenAt[id] = work;
    _changes.add(null);
  }

  DateTime? incomingLikesSeenAt(String uid) => _incomingLikesSeenAt[uid.trim()];

  DateTime? chatTabSeenAt(String uid) => _chatTabSeenAt[uid.trim()];

  DateTime? workTabSeenAt(String uid) => _workTabSeenAt[uid.trim()];

  void markIncomingLikesSeen(String uid, DateTime at) {
    final id = uid.trim();
    if (id.isEmpty) return;
    _incomingLikesSeenAt[id] = at;
    _changes.add(null);
    unawaited(saveWorkerNavSeenField(id, 'incomingLikes', at));
  }

  void markChatTabSeen(String uid, DateTime at) {
    final id = uid.trim();
    if (id.isEmpty) return;
    _chatTabSeenAt[id] = at;
    _changes.add(null);
    unawaited(saveWorkerNavSeenField(id, 'chat', at));
  }

  void markWorkTabSeen(String uid, DateTime at) {
    final id = uid.trim();
    if (id.isEmpty) return;
    _workTabSeenAt[id] = at;
    _changes.add(null);
    unawaited(saveWorkerNavSeenField(id, 'work', at));
  }

  void clearForUser(String uid) {
    final id = uid.trim();
    if (id.isEmpty) return;
    _incomingLikesSeenAt.remove(id);
    _chatTabSeenAt.remove(id);
    _workTabSeenAt.remove(id);
    _hydrated.remove(id);
    _changes.add(null);
    unawaited(clearWorkerNavSeen(id));
  }
}
