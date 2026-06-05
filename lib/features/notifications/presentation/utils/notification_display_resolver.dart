import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/firestore/firestore_get.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../domain/models/in_app_notification.dart';

class NotificationDisplayTexts {
  const NotificationDisplayTexts({
    required this.title,
    required this.body,
  });

  final String title;
  final String body;
}

/// Resolves human-readable notification title/body (including legacy generic rows).
class NotificationCopyResolver {
  const NotificationCopyResolver._();

  static bool isGeneric(InAppNotification notification) {
    final title = notification.title.trim().toLowerCase();
    final body = notification.body.trim().toLowerCase();
    if (body.contains('you have a new notification')) return true;
    if (title == 'worknow update') return true;
    if (title == 'new match' && body.contains('mutual match')) return true;
    if (title.startsWith('match with someone')) return true;
    if (body.contains('you and someone matched')) return true;
    if (title == 'someone liked you') return true;
    if (title == 'new message' && body == 'you have a new message.') return true;
    if (body.contains('an employer liked your profile for a job')) return true;
    return false;
  }

  static Future<NotificationDisplayTexts> resolve(
    Ref ref,
    InAppNotification notification,
  ) async {
    final eventType = notification.eventType.trim().toLowerCase();
    if (eventType == 'match_created') {
      final actorUid = (notification.actorUid ?? '').trim();
      if (actorUid.isNotEmpty) {
        final firestore = ref.read(firebaseFirestoreProvider);
        final actorName = await _loadProfileLabel(firestore, actorUid);
        var jobTitle = (notification.payload['jobTitle'] as String? ?? '').trim();
        if (jobTitle.isEmpty) {
          final jobId = (notification.payload['jobId'] as String? ?? '').trim();
          if (jobId.isNotEmpty) {
            jobTitle = await _loadJobTitle(firestore, jobId);
          }
        }
        return _fromStructuredPayload(
          notification,
          actorName,
          jobTitle: jobTitle,
        );
      }
    }

    if (!isGeneric(notification)) {
      return NotificationDisplayTexts(
        title: _nonEmpty(notification.title, fallback: 'Update'),
        body: notification.body.trim(),
      );
    }

    final payloadName =
        (notification.payload['actorDisplayName'] as String? ?? '').trim();
    if (payloadName.isNotEmpty) {
      return _fromStructuredPayload(notification, payloadName);
    }

    final actorUid = (notification.actorUid ?? '').trim();
    if (actorUid.isEmpty) {
      return NotificationDisplayTexts(
        title: _nonEmpty(notification.title, fallback: 'Update'),
        body: notification.body.trim(),
      );
    }

    final firestore = ref.read(firebaseFirestoreProvider);
    final actorName = await _loadProfileLabel(firestore, actorUid);
    var jobTitle = (notification.payload['jobTitle'] as String? ?? '').trim();
    if (jobTitle.isEmpty) {
      final jobId = (notification.payload['jobId'] as String? ?? '').trim();
      if (jobId.isNotEmpty) {
        jobTitle = await _loadJobTitle(firestore, jobId);
      }
    }
    return _fromStructuredPayload(
      notification,
      actorName,
      jobTitle: jobTitle,
    );
  }

  static NotificationDisplayTexts _fromStructuredPayload(
    InAppNotification notification,
    String actorName, {
    String jobTitle = '',
  }) {
    final name = _truncate(actorName);
    final eventType = notification.eventType.trim().toLowerCase();
    final resolvedJobTitle =
        jobTitle.isNotEmpty
            ? jobTitle
            : (notification.payload['jobTitle'] as String? ?? '').trim();

    switch (eventType) {
      case 'match_created':
        return NotificationDisplayTexts(
          title: 'Match with $name',
          body: 'You and $name matched — open chat to say hello.',
        );
      case 'worker_incoming_like':
        if (resolvedJobTitle.isNotEmpty) {
          return NotificationDisplayTexts(
            title: 'New like',
            body:
                '$name liked you for ${_truncate(resolvedJobTitle, max: 48)}',
          );
        }
        return NotificationDisplayTexts(
          title: 'New like',
          body: '$name liked your profile',
        );
      case 'chat_message_created':
        final payloadPreview =
            (notification.payload['preview'] as String? ?? '').trim();
        var preview = payloadPreview.isNotEmpty
            ? payloadPreview
            : notification.body.trim();
        if (preview.toLowerCase() == 'you have a new message.') {
          preview = '';
        }
        return NotificationDisplayTexts(
          title: name,
          body: preview.isNotEmpty ? preview : '$name sent you a message',
        );
      case 'chat_attachment_shared':
        return NotificationDisplayTexts(
          title: name,
          body: '$name shared a file in chat',
        );
      case 'shift_completed':
        return NotificationDisplayTexts(
          title: 'Shift complete',
          body:
              'Your scheduled shift has ended. Open Work to review pay and rate your experience.',
        );
      case 'rating_upcoming_reminder':
        return NotificationDisplayTexts(
          title: 'Rating opens after your shift',
          body:
              'When your shift ends, you can leave a quick rating from the Work tab.',
        );
      case 'rating_review_reminder':
        return NotificationDisplayTexts(
          title: 'Rate your shift',
          body: 'How did this shift go? Leave a 1–5 star rating when you have a moment.',
        );
      case 'payment_received':
        return NotificationDisplayTexts(
          title: 'Payment received',
          body: 'Funds for a completed shift have been marked as paid.',
        );
      default:
        return NotificationDisplayTexts(
          title: _nonEmpty(notification.title, fallback: 'Update'),
          body: notification.body.trim(),
        );
    }
  }

  static Future<String> _loadJobTitle(
    FirebaseFirestore firestore,
    String jobId,
  ) async {
    final snap = await firestore.collection('job_postings').doc(jobId).get();
    return (snap.data()?['title'] as String? ?? '').trim();
  }

  static Future<String> _loadProfileLabel(
    FirebaseFirestore firestore,
    String uid,
  ) async {
    final workerRef = firestore.collection('worker_profiles').doc(uid);
    final worker = await firestoreGetOnce(workerRef, preferCache: true);
    final workerData = worker.data() ?? const <String, dynamic>{};
    final legacyName = (workerData['name'] as String? ??
            workerData['displayName'] as String? ??
            '')
        .trim();
    if (legacyName.isNotEmpty) return legacyName;
    final first = (workerData['firstName'] as String? ?? '').trim();
    final middle = (workerData['middleName'] as String? ?? '').trim();
    final last = (workerData['lastName'] as String? ?? '').trim();
    final combined = [
      if (first.isNotEmpty) first,
      if (middle.isNotEmpty) middle,
      if (last.isNotEmpty) last,
    ].join(' ').trim();
    if (combined.isNotEmpty) return combined;

    final employerRef = firestore.collection('employer_profiles').doc(uid);
    final employer = await firestoreGetOnce(employerRef, preferCache: true);
    final company =
        (employer.data()?['companyName'] as String? ?? '').trim();
    if (company.isNotEmpty) return company;

    return 'Someone';
  }

  static String _truncate(String value, {int max = 40}) {
    final trimmed = value.trim();
    if (trimmed.length <= max) return trimmed;
    return '${trimmed.substring(0, max - 1)}…';
  }

  static String _nonEmpty(String value, {required String fallback}) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? fallback : trimmed;
  }
}

final notificationDisplayTextsProvider = FutureProvider.autoDispose
    .family<NotificationDisplayTexts, InAppNotification>((ref, notification) {
  return NotificationCopyResolver.resolve(ref, notification);
});
