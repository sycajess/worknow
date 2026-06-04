import 'package:cloud_firestore/cloud_firestore.dart';

class AdminOverview {
  const AdminOverview({
    required this.totalUsers,
    required this.totalWorkers,
    required this.totalEmployers,
    required this.activeJobs,
    required this.activeMatches,
    required this.ongoingChats,
    required this.reportsOpen,
    required this.paymentsPending,
    required this.paymentsProcessing,
    required this.paymentsPaid,
  });

  final int totalUsers;
  final int totalWorkers;
  final int totalEmployers;
  final int activeJobs;
  final int activeMatches;
  final int ongoingChats;
  final int reportsOpen;
  final int paymentsPending;
  final int paymentsProcessing;
  final int paymentsPaid;
}

class AdminUserRow {
  const AdminUserRow({
    required this.uid,
    required this.role,
    required this.email,
    required this.accountStatus,
    required this.verified,
    required this.ratingAverage,
    required this.isReadyNow,
  });

  final String uid;
  final String role;
  final String email;
  final String accountStatus;
  final bool verified;
  final double ratingAverage;
  final bool isReadyNow;
}

class AdminJobRow {
  const AdminJobRow({
    required this.id,
    required this.title,
    required this.employerUid,
    required this.pay,
    required this.status,
    required this.moderationStatus,
  });

  final String id;
  final String title;
  final String employerUid;
  final String pay;
  final String status;
  final String moderationStatus;
}

class AdminChatMetaRow {
  const AdminChatMetaRow({
    required this.id,
    required this.matchId,
    required this.lastMessageType,
    required this.lastMessageText,
    required this.isLocked,
    required this.isFlagged,
    required this.participantCount,
  });

  final String id;
  final String matchId;
  final String lastMessageType;
  final String lastMessageText;
  final bool isLocked;
  final bool isFlagged;
  final int participantCount;
}

class AdminReportRow {
  const AdminReportRow({
    required this.id,
    required this.type,
    required this.status,
    required this.reporterUid,
    required this.targetUid,
    required this.targetJobId,
    required this.targetConversationId,
    required this.evidenceSummary,
  });

  final String id;
  final String type;
  final String status;
  final String reporterUid;
  final String targetUid;
  final String targetJobId;
  final String targetConversationId;
  final String evidenceSummary;
}

class AdminRatingRow {
  const AdminRatingRow({
    required this.id,
    required this.raterUid,
    required this.rateeUid,
    required this.rating,
    required this.review,
  });

  final String id;
  final String raterUid;
  final String rateeUid;
  final double rating;
  final String review;
}

class AdminPayrollRow {
  const AdminPayrollRow({
    required this.id,
    required this.employerUid,
    required this.workerUid,
    required this.shiftStatus,
    required this.paymentStatus,
    required this.totalPay,
    required this.hoursWorked,
  });

  final String id;
  final String employerUid;
  final String workerUid;
  final String shiftStatus;
  final String paymentStatus;
  final double totalPay;
  final double hoursWorked;
}

class AdminAnalyticsRow {
  const AdminAnalyticsRow({required this.label, required this.value});

  final String label;
  final String value;
}

class AdminRepository {
  AdminRepository(this._firestore);
  final FirebaseFirestore _firestore;

  Future<AdminOverview> fetchOverview() async {
    final users = await _firestore.collection('users').get();
    final jobs = await _firestore
        .collection('job_postings')
        .where('status', isEqualTo: 'active')
        .get();
    final matches = await _firestore.collection('matches').get();
    final chats = await _firestore.collection('conversations').get();
    final reports = await _firestore
        .collection('moderation_reports')
        .where('status', whereIn: const ['open', 'pending', 'in_review'])
        .get();
    final shiftLogs = await _firestore.collection('shift_logs').get();

    final totalUsers = users.docs.length;
    final totalWorkers = users.docs
        .where((d) => (d.data()['role'] as String? ?? '') == 'worker')
        .length;
    final totalEmployers = users.docs
        .where((d) => (d.data()['role'] as String? ?? '') == 'employer')
        .length;
    final paymentsPending = shiftLogs.docs
        .where(
          (d) => (d.data()['paymentStatus'] as String? ?? '') == 'not_paid',
        )
        .length;
    final paymentsProcessing = shiftLogs.docs
        .where(
          (d) => (d.data()['paymentStatus'] as String? ?? '') == 'processing',
        )
        .length;
    final paymentsPaid = shiftLogs.docs
        .where((d) => (d.data()['paymentStatus'] as String? ?? '') == 'paid')
        .length;

    return AdminOverview(
      totalUsers: totalUsers,
      totalWorkers: totalWorkers,
      totalEmployers: totalEmployers,
      activeJobs: jobs.docs.length,
      activeMatches: matches.docs.length,
      ongoingChats: chats.docs.length,
      reportsOpen: reports.docs.length,
      paymentsPending: paymentsPending,
      paymentsProcessing: paymentsProcessing,
      paymentsPaid: paymentsPaid,
    );
  }

  Future<List<AdminUserRow>> fetchUsers({int limit = 120}) async {
    final users = await _firestore.collection('users').limit(limit).get();
    final ratings = await _firestore.collection('ratings').limit(600).get();
    final workerProfiles = await _firestore.collection('worker_profiles').get();

    final ratingMap = <String, List<double>>{};
    for (final doc in ratings.docs) {
      final data = doc.data();
      final ratee = (data['rateeUid'] as String? ?? '').trim();
      if (ratee.isEmpty) continue;
      final value = (data['rating'] as num?)?.toDouble();
      if (value == null) continue;
      ratingMap.putIfAbsent(ratee, () => <double>[]).add(value);
    }
    final readyNowWorkerSet = workerProfiles.docs
        .where((d) => d.data()['isReadyNow'] == true)
        .map((d) => d.id)
        .toSet();

    return users.docs
        .map((doc) {
          final data = doc.data();
          final uid = doc.id;
          final ratingsForUser = ratingMap[uid] ?? const <double>[];
          final avg = ratingsForUser.isEmpty
              ? 0.0
              : ratingsForUser.reduce((a, b) => a + b) / ratingsForUser.length;
          return AdminUserRow(
            uid: uid,
            role: (data['role'] as String? ?? '').trim(),
            email: (data['email'] as String? ?? '').trim(),
            accountStatus: (data['accountStatus'] as String? ?? 'active')
                .trim(),
            verified: data['verified'] == true,
            ratingAverage: avg,
            isReadyNow: readyNowWorkerSet.contains(uid),
          );
        })
        .toList(growable: false);
  }

  Future<List<AdminJobRow>> fetchJobs({int limit = 200}) async {
    final snapshot = await _firestore
        .collection('job_postings')
        .orderBy('updatedAt', descending: true)
        .limit(limit)
        .get();
    return snapshot.docs
        .map((doc) {
          final data = doc.data();
          return AdminJobRow(
            id: doc.id,
            title: (data['title'] as String? ?? '').trim(),
            employerUid: (data['employerUid'] as String? ?? '').trim(),
            pay: (data['pay'] as String? ?? '').trim(),
            status: (data['status'] as String? ?? '').trim(),
            moderationStatus: (data['moderationStatus'] as String? ?? 'clean')
                .trim(),
          );
        })
        .toList(growable: false);
  }

  Future<List<AdminChatMetaRow>> fetchChatMetadata({int limit = 200}) async {
    final snapshot = await _firestore
        .collection('conversations')
        .orderBy('updatedAt', descending: true)
        .limit(limit)
        .get();
    return snapshot.docs
        .map((doc) {
          final data = doc.data();
          final participants =
              (data['participantUids'] as List<dynamic>? ?? const [])
                  .whereType<String>()
                  .toList(growable: false);
          return AdminChatMetaRow(
            id: doc.id,
            matchId: (data['matchId'] as String? ?? '').trim(),
            lastMessageType: (data['lastMessageType'] as String? ?? '').trim(),
            lastMessageText: (data['lastMessageText'] as String? ?? '').trim(),
            isLocked: data['isLocked'] == true,
            isFlagged: data['isFlagged'] == true,
            participantCount: participants.length,
          );
        })
        .toList(growable: false);
  }

  Future<List<AdminReportRow>> fetchReports({int limit = 200}) async {
    final snapshot = await _firestore
        .collection('moderation_reports')
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .get();
    return snapshot.docs
        .map((doc) {
          final data = doc.data();
          return AdminReportRow(
            id: doc.id,
            type: (data['type'] as String? ?? '').trim(),
            status: (data['status'] as String? ?? 'open').trim(),
            reporterUid: (data['reporterUid'] as String? ?? '').trim(),
            targetUid: (data['targetUid'] as String? ?? '').trim(),
            targetJobId: (data['targetJobId'] as String? ?? '').trim(),
            targetConversationId:
                (data['targetConversationId'] as String? ?? '').trim(),
            evidenceSummary: (data['evidenceSummary'] as String? ?? '').trim(),
          );
        })
        .toList(growable: false);
  }

  Future<List<AdminReportRow>> fetchModerationQueue({int limit = 120}) async {
    final reports = await fetchReports(limit: limit * 2);
    const queueStatuses = {'open', 'pending', 'in_review'};
    return reports
        .where((report) => queueStatuses.contains(report.status.toLowerCase()))
        .take(limit)
        .toList(growable: false);
  }

  Future<List<AdminRatingRow>> fetchRatings({int limit = 200}) async {
    final snapshot = await _firestore
        .collection('ratings')
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .get();
    return snapshot.docs
        .map((doc) {
          final data = doc.data();
          return AdminRatingRow(
            id: doc.id,
            raterUid: (data['raterUid'] as String? ?? '').trim(),
            rateeUid: (data['rateeUid'] as String? ?? '').trim(),
            rating: (data['rating'] as num?)?.toDouble() ?? 0,
            review: (data['review'] as String? ?? '').trim(),
          );
        })
        .toList(growable: false);
  }

  Future<List<AdminPayrollRow>> fetchPayroll({int limit = 240}) async {
    final snapshot = await _firestore
        .collection('shift_logs')
        .orderBy('updatedAt', descending: true)
        .limit(limit)
        .get();
    return snapshot.docs
        .map((doc) {
          final data = doc.data();
          return AdminPayrollRow(
            id: doc.id,
            employerUid: (data['employerUid'] as String? ?? '').trim(),
            workerUid: (data['workerUid'] as String? ?? '').trim(),
            shiftStatus: (data['shiftStatus'] as String? ?? '').trim(),
            paymentStatus: (data['paymentStatus'] as String? ?? '').trim(),
            totalPay: (data['totalPay'] as num?)?.toDouble() ?? 0,
            hoursWorked: (data['hoursWorked'] as num?)?.toDouble() ?? 0,
          );
        })
        .toList(growable: false);
  }

  Future<List<AdminAnalyticsRow>> fetchAnalytics() async {
    final users = await _firestore.collection('users').get();
    final matches = await _firestore.collection('matches').get();
    final jobs = await _firestore.collection('job_postings').get();
    final completedShifts = await _firestore
        .collection('shift_logs')
        .where('shiftStatus', isEqualTo: 'completed')
        .get();
    final onboardingHowHeard = await _firestore
        .collection('onboarding_how_heard')
        .get();

    final activeUsers = users.docs
        .where(
          (d) => (d.data()['accountStatus'] as String? ?? 'active') == 'active',
        )
        .length;
    final successRate = jobs.docs.isEmpty
        ? 0
        : ((completedShifts.docs.length / jobs.docs.length) * 100).round();

    return <AdminAnalyticsRow>[
      AdminAnalyticsRow(
        label: 'Matches total',
        value: '${matches.docs.length}',
      ),
      AdminAnalyticsRow(label: 'Active users', value: '$activeUsers'),
      AdminAnalyticsRow(label: 'Job success rate', value: '$successRate%'),
      AdminAnalyticsRow(
        label: 'Onboarding drop-off (est.)',
        value:
            '${(users.docs.length - onboardingHowHeard.docs.length).clamp(0, users.docs.length)}',
      ),
    ];
  }

  Future<void> setUserAccountStatus({
    required String adminUid,
    required String userUid,
    required String status,
  }) async {
    await _firestore.collection('users').doc(userUid).set({
      'accountStatus': status.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
      'moderatedByAdminUid': adminUid.trim(),
    }, SetOptions(merge: true));
    await _writeAudit(
      adminUid: adminUid,
      action: 'set_user_status',
      targetType: 'user',
      targetId: userUid,
      metadata: {'status': status},
    );
  }

  Future<void> setUserVerification({
    required String adminUid,
    required String userUid,
    required bool verified,
  }) async {
    await _firestore.collection('users').doc(userUid).set({
      'verified': verified,
      'updatedAt': FieldValue.serverTimestamp(),
      'moderatedByAdminUid': adminUid.trim(),
    }, SetOptions(merge: true));
    await _writeAudit(
      adminUid: adminUid,
      action: 'set_user_verification',
      targetType: 'user',
      targetId: userUid,
      metadata: {'verified': verified},
    );
  }

  Future<void> removeFakeProfile({
    required String adminUid,
    required String userUid,
    required String role,
  }) async {
    final batch = _firestore.batch();
    if (role == 'worker') {
      batch.delete(_firestore.collection('worker_profiles').doc(userUid));
    } else if (role == 'employer') {
      batch.delete(_firestore.collection('employer_profiles').doc(userUid));
    }
    batch.set(_firestore.collection('users').doc(userUid), {
      'accountStatus': 'removed_fake',
      'removedByAdminAt': FieldValue.serverTimestamp(),
      'moderatedByAdminUid': adminUid.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    await batch.commit();
    await _writeAudit(
      adminUid: adminUid,
      action: 'remove_fake_profile',
      targetType: 'user',
      targetId: userUid,
      metadata: {'role': role},
    );
  }

  Future<void> removeJob({
    required String adminUid,
    required String jobId,
  }) async {
    await _firestore.collection('job_postings').doc(jobId).set({
      'moderationStatus': 'removed',
      'status': 'archived',
      'updatedAt': FieldValue.serverTimestamp(),
      'moderatedByAdminUid': adminUid.trim(),
    }, SetOptions(merge: true));
    await _writeAudit(
      adminUid: adminUid,
      action: 'remove_job_listing',
      targetType: 'job_posting',
      targetId: jobId,
    );
  }

  Future<void> flagEmployer({
    required String adminUid,
    required String employerUid,
  }) async {
    await _firestore.collection('users').doc(employerUid).set({
      'flags': {'badEmployer': true, 'updatedAt': FieldValue.serverTimestamp()},
      'updatedAt': FieldValue.serverTimestamp(),
      'moderatedByAdminUid': adminUid.trim(),
    }, SetOptions(merge: true));
    await _writeAudit(
      adminUid: adminUid,
      action: 'flag_bad_employer',
      targetType: 'user',
      targetId: employerUid,
    );
  }

  Future<void> lockConversation({
    required String adminUid,
    required String conversationId,
    required bool isLocked,
  }) async {
    await _firestore.collection('conversations').doc(conversationId).set({
      'isLocked': isLocked,
      'isFlagged': true,
      'updatedAt': FieldValue.serverTimestamp(),
      'moderatedByAdminUid': adminUid.trim(),
    }, SetOptions(merge: true));
    await _writeAudit(
      adminUid: adminUid,
      action: isLocked ? 'lock_conversation' : 'unlock_conversation',
      targetType: 'conversation',
      targetId: conversationId,
    );
  }

  Future<void> removeAbusiveMessage({
    required String adminUid,
    required String conversationId,
    required String messageId,
  }) async {
    await _firestore
        .collection('conversations')
        .doc(conversationId)
        .collection('messages')
        .doc(messageId)
        .set({
          'isRemovedByAdmin': true,
          'removedAt': FieldValue.serverTimestamp(),
          'removedByAdminUid': adminUid.trim(),
          'text': '[Removed by moderation]',
          'attachmentUrl': null,
          'attachmentName': null,
          'attachmentSizeBytes': null,
        }, SetOptions(merge: true));
    await _writeAudit(
      adminUid: adminUid,
      action: 'remove_abusive_message',
      targetType: 'chat_message',
      targetId: '$conversationId/$messageId',
    );
  }

  Future<void> resolveReport({
    required String adminUid,
    required String reportId,
    required String status,
    required String actionTaken,
    required String note,
  }) async {
    await _firestore.collection('moderation_reports').doc(reportId).set({
      'status': status.trim(),
      'actionTaken': actionTaken.trim(),
      'resolutionNote': note.trim(),
      'resolvedAt': FieldValue.serverTimestamp(),
      'resolvedByAdminUid': adminUid.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    await _writeAudit(
      adminUid: adminUid,
      action: 'resolve_report',
      targetType: 'moderation_report',
      targetId: reportId,
      metadata: {'status': status, 'actionTaken': actionTaken},
    );
  }

  Future<void> deleteRating({
    required String adminUid,
    required String ratingId,
  }) async {
    await _firestore.collection('ratings').doc(ratingId).set({
      'isDeletedByAdmin': true,
      'deletedAt': FieldValue.serverTimestamp(),
      'deletedByAdminUid': adminUid.trim(),
      'review': '[Removed by moderation]',
    }, SetOptions(merge: true));
    await _writeAudit(
      adminUid: adminUid,
      action: 'delete_rating_review',
      targetType: 'rating',
      targetId: ratingId,
    );
  }

  Future<void> flagUnpaidEmployer({
    required String adminUid,
    required String employerUid,
    required String shiftId,
  }) async {
    await _firestore.collection('users').doc(employerUid).set({
      'flags': {
        'unpaidEmployer': true,
        'relatedShiftId': shiftId.trim(),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      'updatedAt': FieldValue.serverTimestamp(),
      'moderatedByAdminUid': adminUid.trim(),
    }, SetOptions(merge: true));
    await _writeAudit(
      adminUid: adminUid,
      action: 'flag_unpaid_employer',
      targetType: 'user',
      targetId: employerUid,
      metadata: {'shiftId': shiftId},
    );
  }

  Future<void> _writeAudit({
    required String adminUid,
    required String action,
    required String targetType,
    required String targetId,
    Map<String, dynamic>? metadata,
  }) {
    return _firestore.collection('admin_audit_logs').add({
      'adminUid': adminUid.trim(),
      'action': action.trim(),
      'target': {'type': targetType.trim(), 'id': targetId.trim()},
      'metadata': metadata ?? <String, dynamic>{},
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
