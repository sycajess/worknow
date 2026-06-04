import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/firestore/firestore_get.dart';
import '../../domain/chat_conversation_unread.dart';

/// Resolves a chat participant's profile image URL (worker photo or employer logo).
class ChatParticipantAvatarResolver {
  ChatParticipantAvatarResolver(this._firestore);

  final FirebaseFirestore _firestore;
  static final Map<String, String?> _avatarCache = <String, String?>{};

  Future<String?> resolve({
    required String participantUid,
    String? workerUid,
    String? employerUid,
  }) async {
    final uid = participantUid.trim();
    if (uid.isEmpty) return null;

    final normalizedWorker = workerUid?.trim() ?? '';
    final normalizedEmployer = employerUid?.trim() ?? '';
    final cacheKey = '$uid|$normalizedWorker|$normalizedEmployer';
    if (_avatarCache.containsKey(cacheKey)) {
      return _avatarCache[cacheKey];
    }

    String? result;

    if (normalizedWorker == uid) {
      result = await _readWorkerPhoto(uid);
    } else if (normalizedEmployer == uid) {
      result = await _readEmployerLogo(uid);
    } else {
      final role = await _readUserRole(uid);
      if (role == 'worker') {
        result = await _readWorkerPhoto(uid);
      } else if (role == 'employer') {
        result = await _readEmployerLogo(uid);
      } else {
        result = await _readWorkerPhoto(uid) ?? await _readEmployerLogo(uid);
      }
    }

    final trimmed = result?.trim();
    _avatarCache[cacheKey] = trimmed != null && trimmed.isNotEmpty ? trimmed : null;
    return _avatarCache[cacheKey];
  }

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

  Future<String?> _readWorkerPhoto(String uid) async {
    final snap = await firestoreGetOnce(
      _firestore.collection('worker_profiles').doc(uid),
      preferCache: true,
    );
    if (!snap.exists) return null;
    final url = (snap.data()?['photoUrl'] as String? ?? '').trim();
    return url.isEmpty ? null : url;
  }

  Future<String?> _readEmployerLogo(String uid) async {
    final snap = await firestoreGetOnce(
      _firestore.collection('employer_profiles').doc(uid),
      preferCache: true,
    );
    if (!snap.exists) return null;
    final data = snap.data();
    if (data == null) return null;
    for (final key in ['logoUrl', 'logo', 'companyLogoUrl']) {
      final url = (data[key] as String? ?? '').trim();
      if (url.isNotEmpty) return url;
    }
    return null;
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
}

typedef ChatParticipantParams = ({
  String participantUid,
  String? workerUid,
  String? employerUid,
});

ChatParticipantParams chatParticipantParams({
  required String participantUid,
  String? workerUid,
  String? employerUid,
}) =>
    (
      participantUid: ChatConversationUnread.normalizeUid(participantUid),
      workerUid: workerUid?.trim().isEmpty == true ? null : workerUid?.trim(),
      employerUid:
          employerUid?.trim().isEmpty == true ? null : employerUid?.trim(),
    );
