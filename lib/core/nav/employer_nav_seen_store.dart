import 'dart:async';

import 'nav_seen_local_storage.dart';

/// Tracks when the employer last viewed Talent / Chat / Shifts tabs (per uid).
final class EmployerNavSeenStore {
  EmployerNavSeenStore._();

  static final EmployerNavSeenStore instance = EmployerNavSeenStore._();

  final Map<String, DateTime> _talentLikesSeenAt = <String, DateTime>{};
  final Map<String, DateTime> _chatTabSeenAt = <String, DateTime>{};
  final Map<String, DateTime> _shiftsTabSeenAt = <String, DateTime>{};
  final Set<String> _hydrated = <String>{};

  final StreamController<void> _changes = StreamController<void>.broadcast();

  Stream<void> get changes => _changes.stream;

  Future<void> hydrateForUser(String uid) async {
    final id = uid.trim();
    if (id.isEmpty || _hydrated.contains(id)) return;
    _hydrated.add(id);

    final snapshot = await loadEmployerNavSeen(id);
    final talent = snapshot['talentLikes'];
    final chat = snapshot['chat'];
    final shifts = snapshot['shifts'];
    if (talent != null) _talentLikesSeenAt[id] = talent;
    if (chat != null) _chatTabSeenAt[id] = chat;
    if (shifts != null) _shiftsTabSeenAt[id] = shifts;
    _changes.add(null);
  }

  DateTime? talentLikesSeenAt(String uid) => _talentLikesSeenAt[uid.trim()];

  DateTime? chatTabSeenAt(String uid) => _chatTabSeenAt[uid.trim()];

  DateTime? shiftsTabSeenAt(String uid) => _shiftsTabSeenAt[uid.trim()];

  void markTalentLikesSeen(String uid, DateTime at) {
    final id = uid.trim();
    if (id.isEmpty) return;
    _talentLikesSeenAt[id] = at;
    _changes.add(null);
    unawaited(saveEmployerNavSeenField(id, 'talentLikes', at));
  }

  void markChatTabSeen(String uid, DateTime at) {
    final id = uid.trim();
    if (id.isEmpty) return;
    _chatTabSeenAt[id] = at;
    _changes.add(null);
    unawaited(saveEmployerNavSeenField(id, 'chat', at));
  }

  void markShiftsTabSeen(String uid, DateTime at) {
    final id = uid.trim();
    if (id.isEmpty) return;
    _shiftsTabSeenAt[id] = at;
    _changes.add(null);
    unawaited(saveEmployerNavSeenField(id, 'shifts', at));
  }

  void clearForUser(String uid) {
    final id = uid.trim();
    if (id.isEmpty) return;
    _talentLikesSeenAt.remove(id);
    _chatTabSeenAt.remove(id);
    _shiftsTabSeenAt.remove(id);
    _hydrated.remove(id);
    _changes.add(null);
    unawaited(clearEmployerNavSeen(id));
  }
}
