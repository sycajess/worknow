import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/firestore/firestore_get.dart';
import '../../domain/chat_conversation_unread.dart';

/// Resolves a participant uid to a human-readable label for chat UI.
class ChatParticipantDisplayNameResolver {
  ChatParticipantDisplayNameResolver(this._firestore);

  final FirebaseFirestore _firestore;
  static final Map<String, String> _nameCache = <String, String>{};

  Future<String> resolve({
    required String participantUid,
    String? workerUid,
    String? employerUid,
  }) async {
    final uid = participantUid.trim();
    if (uid.isEmpty) return 'Unknown';

    final normalizedWorker = workerUid?.trim() ?? '';
    final normalizedEmployer = employerUid?.trim() ?? '';
    final cacheKey = '$uid|$normalizedWorker|$normalizedEmployer';
    final cached = _nameCache[cacheKey];
    if (cached != null) return cached;

    String result = 'Unknown';

    if (normalizedWorker == uid) {
      final name = await _readWorkerName(uid);
      if (name != null) result = name;
    } else if (normalizedEmployer == uid) {
      final name = await _readEmployerName(uid);
      if (name != null) result = name;
    } else {
      final role = await _readUserRole(uid);
      if (role == 'worker') {
        final name = await _readWorkerName(uid);
        if (name != null) result = name;
      } else if (role == 'employer') {
        final name = await _readEmployerName(uid);
        if (name != null) result = name;
      } else {
        final workerName = await _readWorkerName(uid);
        if (workerName != null) {
          result = workerName;
        } else {
          final employerName = await _readEmployerName(uid);
          if (employerName != null) result = employerName;
        }
      }
    }

    _nameCache[cacheKey] = result;
    return result;
  }

  /// Warms the in-memory cache so list tiles resolve without per-tile spinners.
  Future<void> prefetchForConversations({
    required List<({String participantUid, String? workerUid, String? employerUid})>
        participants,
  }) async {
    await Future.wait(
      participants.map(
        (p) => resolve(
          participantUid: p.participantUid,
          workerUid: p.workerUid,
          employerUid: p.employerUid,
        ),
      ),
    );
  }

  Future<String?> _readWorkerName(String uid) async {
    final snap = await firestoreGetOnce(
      _firestore.collection('worker_profiles').doc(uid),
      preferCache: true,
    );
    if (!snap.exists) return null;
    final data = snap.data();
    if (data == null) return null;

    final legacyName = (data['name'] as String?)?.trim() ?? '';
    if (legacyName.isNotEmpty) return legacyName;

    final first = (data['firstName'] as String?)?.trim() ?? '';
    final middle = (data['middleName'] as String?)?.trim() ?? '';
    final last = (data['lastName'] as String?)?.trim() ?? '';
    final parts = <String>[
      if (first.isNotEmpty) first,
      if (middle.isNotEmpty) middle,
      if (last.isNotEmpty) last,
    ];
    final combined = parts.join(' ').trim();
    return combined.isEmpty ? null : combined;
  }

  Future<String?> _readUserRole(String uid) async {
    final snap = await firestoreGetOnce(
      _firestore.collection('users').doc(uid),
      preferCache: true,
    );
    if (!snap.exists) return null;
    final role = (snap.data()?['role'] as String? ?? '').trim().toLowerCase();
    return role.isEmpty ? null : role;
  }

  Future<String?> _readEmployerName(String uid) async {
    final snap = await firestoreGetOnce(
      _firestore.collection('employer_profiles').doc(uid),
      preferCache: true,
    );
    if (!snap.exists) return null;
    final data = snap.data();
    if (data == null) return null;

    final company = (data['companyName'] as String?)?.trim() ?? '';
    if (company.isNotEmpty) return company;

    final contact = (data['contactName'] as String?)?.trim() ?? '';
    return contact.isEmpty ? null : contact;
  }
}

String otherParticipantUid({
  required List<String> participantUids,
  required String currentUid,
}) =>
    ChatConversationUnread.otherParticipantUid(
      participantUids: participantUids,
      currentUid: currentUid,
    );
