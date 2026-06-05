import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/rating_participant_policy.dart';

class RatingRepository {
  RatingRepository(this._firestore);

  final FirebaseFirestore _firestore;
  static const int maxReviewLength = 500;
  static const String requiredAppointmentStatus = 'completed';
  static const Set<String> _flaggedTerms = <String>{
    'spam',
    'scam',
    'fraud',
    'abuse',
    'offensive',
  };

  Future<bool> hasSubmittedRating({
    required String appointmentId,
    required String raterUid,
  }) async {
    final docId = '${appointmentId.trim()}_${raterUid.trim()}';
    final snapshot = await _firestore.collection('ratings').doc(docId).get();
    return snapshot.exists;
  }

  Future<void> queueRatingReminderIfUnrated({
    required String raterUid,
    required String rateeUid,
    required String matchId,
    required String appointmentId,
    required String conversationId,
  }) async {
    final alreadySubmitted = await hasSubmittedRating(
      appointmentId: appointmentId,
      raterUid: raterUid,
    );
    if (alreadySubmitted) return;

    final reminderId =
        'rating_review_reminder_${appointmentId.trim()}_${raterUid.trim()}';
    await _firestore.collection('notification_events').doc(reminderId).set({
      'eventType': 'rating_review_reminder',
      'source': 'ratings',
      'actorUid': rateeUid.trim(),
      'targetUid': raterUid.trim(),
      'targetUids': <String>[raterUid.trim()],
      'conversationId': conversationId.trim(),
      'matchId': matchId.trim(),
      'entity': {'type': 'rating', 'appointmentId': appointmentId.trim()},
      'idempotencyKey': reminderId,
      'deepLink': {
        'routePath': '/chat/${conversationId.trim()}',
        'fallbackRoutePath': '/notifications',
        'context': {
          'appointmentId': appointmentId.trim(),
          'matchId': matchId.trim(),
          'conversationId': conversationId.trim(),
        },
      },
      'payload': {
        'appointmentId': appointmentId.trim(),
        'matchId': matchId.trim(),
        'raterUid': raterUid.trim(),
        'rateeUid': rateeUid.trim(),
      },
      'delivery': {
        'status': 'pending',
        'retryCount': 0,
        'maxRetries': 5,
        'nextAttemptAt': FieldValue.serverTimestamp(),
      },
      'createdAt': FieldValue.serverTimestamp(),
      'occurredAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<bool> hasSubmittedShiftRating({
    required String shiftId,
    required String raterUid,
  }) async {
    final docId = '${shiftId.trim()}_${raterUid.trim()}';
    final snapshot = await _firestore.collection('ratings').doc(docId).get();
    return snapshot.exists;
  }

  Future<void> submitShiftRating({
    required String raterUid,
    required String rateeUid,
    required String matchId,
    required String shiftId,
    required String? jobId,
    required int score,
    String? reviewText,
    bool allowEdit = false,
  }) async {
    if (score < 1 || score > 5) {
      throw ArgumentError('Rating score must be between 1 and 5.');
    }
    final normalizedReview = reviewText?.trim();
    if ((normalizedReview?.length ?? 0) > maxReviewLength) {
      throw ArgumentError('Review must be <= $maxReviewLength characters.');
    }
    if (raterUid.trim() == rateeUid.trim()) {
      throw ArgumentError('raterUid and rateeUid must be different.');
    }

    final docId = '${shiftId.trim()}_${raterUid.trim()}';
    final ratingRef = _firestore.collection('ratings').doc(docId);
    final shiftRef = _firestore.collection('shift_logs').doc(shiftId.trim());
    final matchRef = _firestore.collection('matches').doc(matchId.trim());

    await _firestore.runTransaction((transaction) async {
      final shiftSnap = await transaction.get(shiftRef);
      if (!shiftSnap.exists) {
        throw FirebaseException(
          plugin: 'cloud_firestore',
          code: 'not-found',
          message: 'Completed shift not found for rating.',
        );
      }
      final shift = shiftSnap.data() ?? <String, dynamic>{};
      final shiftStatus = (shift['shiftStatus'] as String? ?? '')
          .trim()
          .toLowerCase();
      if (shiftStatus != 'completed') {
        throw FirebaseException(
          plugin: 'cloud_firestore',
          code: 'failed-precondition',
          message: 'Ratings are allowed only after shift completion.',
        );
      }
      final shiftMatchId = (shift['matchId'] as String? ?? '').trim();
      if (shiftMatchId != matchId.trim()) {
        throw FirebaseException(
          plugin: 'cloud_firestore',
          code: 'failed-precondition',
          message: 'Rating context mismatch for match/shift.',
        );
      }

      final matchSnap = await transaction.get(matchRef);
      if (!matchSnap.exists) {
        throw FirebaseException(
          plugin: 'cloud_firestore',
          code: 'not-found',
          message: 'Match not found for rating submission.',
        );
      }
      final match = matchSnap.data() ?? <String, dynamic>{};
      final participants =
          (match['participantUids'] as List<dynamic>? ?? const <dynamic>[])
              .whereType<String>()
              .map((value) => value.trim())
              .toSet();
      if (!RatingParticipantPolicy.bothAreMatchParticipants(
        participants,
        raterUid,
        rateeUid,
      )) {
        throw FirebaseException(
          plugin: 'cloud_firestore',
          code: 'permission-denied',
          message: 'Only matched participants can submit ratings.',
        );
      }

      final existing = await transaction.get(ratingRef);
      if (existing.exists && !allowEdit) {
        throw FirebaseException(
          plugin: 'cloud_firestore',
          code: 'already-exists',
          message: 'Rating already exists for this shift context.',
        );
      }

      final abuseSignals = _buildAbuseSignals(normalizedReview);
      transaction.set(ratingRef, <String, dynamic>{
        'raterUid': raterUid.trim(),
        'rateeUid': rateeUid.trim(),
        'matchId': matchId.trim(),
        'shiftId': shiftId.trim(),
        'jobId': jobId?.trim(),
        'score': score,
        'reviewText': (normalizedReview?.isEmpty ?? true)
            ? null
            : normalizedReview,
        'contextKey':
            '${matchId.trim()}_${shiftId.trim()}_${(jobId ?? '').trim()}',
        'audit': <String, dynamic>{
          'submittedAt': FieldValue.serverTimestamp(),
          'submittedBy': raterUid.trim(),
          'edited': existing.exists,
        },
        'moderation': abuseSignals,
        'updatedAt': FieldValue.serverTimestamp(),
        if (!existing.exists) 'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    });
  }

  Future<void> submitRating({
    required String raterUid,
    required String rateeUid,
    required String matchId,
    required String appointmentId,
    required String? jobId,
    required int score,
    String? reviewText,
    bool allowEdit = false,
  }) async {
    if (score < 1 || score > 5) {
      throw ArgumentError('Rating score must be between 1 and 5.');
    }
    final normalizedReview = reviewText?.trim();
    if ((normalizedReview?.length ?? 0) > maxReviewLength) {
      throw ArgumentError('Review must be <= $maxReviewLength characters.');
    }
    if (raterUid.trim() == rateeUid.trim()) {
      throw ArgumentError('raterUid and rateeUid must be different.');
    }

    final docId = '${appointmentId}_$raterUid';
    final ratingRef = _firestore.collection('ratings').doc(docId);
    final appointmentRef = _firestore
        .collection('schedule_appointments')
        .doc(appointmentId);
    final matchRef = _firestore.collection('matches').doc(matchId);

    await _firestore.runTransaction((transaction) async {
      final appointmentSnap = await transaction.get(appointmentRef);
      if (!appointmentSnap.exists) {
        throw FirebaseException(
          plugin: 'cloud_firestore',
          code: 'not-found',
          message: 'Completed appointment not found for rating.',
        );
      }
      final appointment = appointmentSnap.data() ?? <String, dynamic>{};
      final appointmentStatus = (appointment['status'] as String? ?? '')
          .trim()
          .toLowerCase();
      if (appointmentStatus != requiredAppointmentStatus) {
        throw FirebaseException(
          plugin: 'cloud_firestore',
          code: 'failed-precondition',
          message: 'Ratings are allowed only after appointment completion.',
        );
      }
      final appointmentMatchId = (appointment['matchId'] as String? ?? '')
          .trim();
      if (appointmentMatchId != matchId.trim()) {
        throw FirebaseException(
          plugin: 'cloud_firestore',
          code: 'failed-precondition',
          message: 'Rating context mismatch for match/appointment.',
        );
      }

      final matchSnap = await transaction.get(matchRef);
      if (!matchSnap.exists) {
        throw FirebaseException(
          plugin: 'cloud_firestore',
          code: 'not-found',
          message: 'Match not found for rating submission.',
        );
      }
      final match = matchSnap.data() ?? <String, dynamic>{};
      final participants =
          (match['participantUids'] as List<dynamic>? ?? const <dynamic>[])
              .whereType<String>()
              .map((value) => value.trim())
              .toSet();
      if (!RatingParticipantPolicy.bothAreMatchParticipants(
        participants,
        raterUid,
        rateeUid,
      )) {
        throw FirebaseException(
          plugin: 'cloud_firestore',
          code: 'permission-denied',
          message: 'Only matched participants can submit ratings.',
        );
      }

      final existing = await transaction.get(ratingRef);
      if (existing.exists && !allowEdit) {
        throw FirebaseException(
          plugin: 'cloud_firestore',
          code: 'already-exists',
          message: 'Rating already exists for this appointment context.',
        );
      }

      final abuseSignals = _buildAbuseSignals(normalizedReview);
      transaction.set(ratingRef, <String, dynamic>{
        'raterUid': raterUid.trim(),
        'rateeUid': rateeUid.trim(),
        'matchId': matchId.trim(),
        'appointmentId': appointmentId.trim(),
        'jobId': jobId?.trim(),
        'score': score,
        'reviewText': (normalizedReview?.isEmpty ?? true)
            ? null
            : normalizedReview,
        'contextKey':
            '${matchId.trim()}_${appointmentId.trim()}_${(jobId ?? '').trim()}',
        'audit': <String, dynamic>{
          'submittedAt': FieldValue.serverTimestamp(),
          'submittedBy': raterUid.trim(),
          'edited': existing.exists,
        },
        'moderation': abuseSignals,
        'updatedAt': FieldValue.serverTimestamp(),
        if (!existing.exists) 'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    });
  }

  Map<String, dynamic> _buildAbuseSignals(String? reviewText) {
    final text = (reviewText ?? '').trim();
    final lowered = text.toLowerCase();
    final flaggedTerms = _flaggedTerms
        .where(lowered.contains)
        .toList(growable: false);
    final uppercaseRatio = text.isEmpty
        ? 0.0
        : text.runes.where((r) {
                final ch = String.fromCharCode(r);
                return ch.toUpperCase() == ch && ch.toLowerCase() != ch;
              }).length /
              text.length;
    return <String, dynamic>{
      'flaggedTerms': flaggedTerms,
      'flaggedTermsCount': flaggedTerms.length,
      'highUppercaseRatio': uppercaseRatio > 0.6,
      'requiresReview': flaggedTerms.isNotEmpty || uppercaseRatio > 0.6,
    };
  }
}
