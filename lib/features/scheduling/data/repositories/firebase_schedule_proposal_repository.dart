import "package:cloud_firestore/cloud_firestore.dart";

import "../../../../core/firestore/firestore_snapshot_watch.dart";
import "../../domain/models/schedule_proposal.dart";
import "../../domain/models/schedule_appointment.dart";
import "../../domain/models/schedule_appointment_status.dart";
import "../../domain/models/schedule_proposal_status.dart";
import "../../domain/models/schedule_response_action.dart";
import "../../domain/repositories/schedule_proposal_repository.dart";
import "../../domain/schedule_notification_event_key.dart";
import "../../domain/schedule_proposal_rules.dart";
import "../mappers/schedule_appointment_mapper.dart";
import "../mappers/schedule_proposal_mapper.dart";

class FirebaseScheduleProposalRepository implements ScheduleProposalRepository {
  FirebaseScheduleProposalRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection("schedule_proposals");
  CollectionReference<Map<String, dynamic>> get _appointmentsCollection =>
      _firestore.collection("schedule_appointments");
  CollectionReference<Map<String, dynamic>> get _notificationsCollection =>
      _firestore.collection("notification_events");
  CollectionReference<Map<String, dynamic>> get _remindersCollection =>
      _firestore.collection("schedule_reminders");

  @override
  Stream<List<ScheduleProposal>> watchByConversation(String conversationId) {
    return firestoreMapQuery<List<ScheduleProposal>>(
      query: _collection
          .where("conversationId", isEqualTo: conversationId)
          .orderBy("updatedAt", descending: true),
      mapper: (snapshot) => snapshot.docs
          .map(
            (doc) => ScheduleProposalMapper.fromMap(doc.data(), id: doc.id),
          )
          .toList(growable: false),
    );
  }

  @override
  Stream<List<ScheduleAppointment>> watchAppointmentsByConversation(
    String conversationId,
  ) {
    return firestoreMapQuery<List<ScheduleAppointment>>(
      query: _appointmentsCollection
          .where("conversationId", isEqualTo: conversationId)
          .orderBy("updatedAt", descending: true),
      mapper: (snapshot) => snapshot.docs
          .map(
            (doc) => ScheduleAppointmentMapper.fromMap(doc.data(), id: doc.id),
          )
          .toList(growable: false),
    );
  }

  @override
  Future<void> createProposal({
    required String conversationId,
    required String matchId,
    required String proposerUid,
    required DateTime proposedAt,
    required String scheduleType,
    required String? jobId,
    String? note,
  }) async {
    final normalizedType = _normalizeScheduleType(scheduleType);
    String proposalId = "proposal_${DateTime.now().microsecondsSinceEpoch}";
    String notificationType = "schedule_proposal_created";

    await _firestore.runTransaction((transaction) async {
      final openProposalQuery = await _collection
          .where("conversationId", isEqualTo: conversationId)
          .where(
            "status",
            whereIn: <String>[
              ScheduleProposalStatus.pending.value,
              ScheduleProposalStatus.countered.value,
            ],
          )
          .limit(1)
          .get();

      if (openProposalQuery.docs.isEmpty) {
        final proposalRef = _collection.doc(proposalId);
        transaction.set(proposalRef, <String, dynamic>{
          "conversationId": conversationId,
          "matchId": matchId,
          "proposerUid": proposerUid,
          "proposedAt": Timestamp.fromDate(proposedAt),
          "status": ScheduleProposalStatus.pending.value,
          "scheduleType": normalizedType,
          "jobId": jobId,
          "note": note?.trim().isEmpty == true ? null : note?.trim(),
          "createdAt": FieldValue.serverTimestamp(),
          "updatedAt": FieldValue.serverTimestamp(),
        });
        return;
      }

      final openDoc = openProposalQuery.docs.first;
      final openData = openDoc.data();
      final openProposerUid = (openData["proposerUid"] as String? ?? "").trim();
      if (openProposerUid != proposerUid.trim()) {
        throw FirebaseException(
          plugin: "cloud_firestore",
          code: "failed-precondition",
          message:
              "An open schedule proposal already exists in this conversation.",
        );
      }

      proposalId = openDoc.id;
      notificationType = "schedule_proposal_updated";
      transaction.update(_collection.doc(openDoc.id), <String, dynamic>{
        "proposedAt": Timestamp.fromDate(proposedAt),
        "status": ScheduleProposalStatus.pending.value,
        "scheduleType": normalizedType,
        "jobId": jobId,
        "note": note?.trim().isEmpty == true ? openData["note"] : note?.trim(),
        "updatedAt": FieldValue.serverTimestamp(),
      });
    });

    await _createNotificationEvent(
      type: notificationType,
      conversationId: conversationId,
      matchId: matchId,
      actorUid: proposerUid,
      payload: <String, dynamic>{
        "proposalId": proposalId,
        "proposedAt": Timestamp.fromDate(proposedAt),
        "scheduleType": normalizedType,
        "jobId": jobId,
      },
    );
  }

  @override
  Future<void> respondToProposal({
    required String proposalId,
    required String responderUid,
    required ScheduleResponseAction action,
    DateTime? counterProposedAt,
    String? note,
  }) async {
    final proposalRef = _collection.doc(proposalId);
    String? notificationType;
    Map<String, dynamic>? notificationPayload;
    String conversationId = "";
    String matchId = "";
    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(proposalRef);
      if (!snapshot.exists) {
        throw FirebaseException(
          plugin: "cloud_firestore",
          code: "not-found",
          message: "Schedule proposal not found.",
        );
      }

      final data = snapshot.data() ?? <String, dynamic>{};
      conversationId = (data["conversationId"] as String? ?? "").trim();
      matchId = (data["matchId"] as String? ?? "").trim();
      final currentStatus = ScheduleProposalStatus.fromValue(
        data["status"] as String? ?? ScheduleProposalStatus.pending.value,
      );
      if (!ScheduleProposalRules.canRespondToProposal(currentStatus)) {
        throw FirebaseException(
          plugin: "cloud_firestore",
          code: "failed-precondition",
          message: "Schedule proposal has already been finalized.",
        );
      }

      final proposerUid = (data["proposerUid"] as String? ?? "").trim();
      if (proposerUid == responderUid.trim()) {
        throw FirebaseException(
          plugin: "cloud_firestore",
          code: "permission-denied",
          message: "Proposer cannot respond to their own active proposal.",
        );
      }

      final updates = <String, dynamic>{
        "lastResponderUid": responderUid.trim(),
        "lastRespondedAt": FieldValue.serverTimestamp(),
        "updatedAt": FieldValue.serverTimestamp(),
      };

      switch (action) {
        case ScheduleResponseAction.accept:
          updates["status"] = ScheduleProposalRules.statusAfterAction(
            action,
          ).value;
          notificationType = "schedule_proposal_accepted";
        case ScheduleResponseAction.decline:
          updates["status"] = ScheduleProposalRules.statusAfterAction(
            action,
          ).value;
          notificationType = "schedule_proposal_declined";
        case ScheduleResponseAction.counter:
          ScheduleProposalRules.assertCounterHasProposedAt(counterProposedAt);
          final proposed = counterProposedAt!;
          updates["status"] = ScheduleProposalRules.statusAfterAction(
            action,
          ).value;
          updates["proposedAt"] = Timestamp.fromDate(proposed);
          updates["proposerUid"] = responderUid.trim();
          updates["note"] = note?.trim().isEmpty == true
              ? data["note"]
              : note?.trim();
          notificationType = "schedule_proposal_countered";
      }

      transaction.update(proposalRef, updates);

      if (action == ScheduleResponseAction.accept) {
        final appointmentId = "appointment_$proposalId";
        final appointmentRef = _appointmentsCollection.doc(appointmentId);
        final proposedAtRaw = data["proposedAt"];
        final proposedAt = proposedAtRaw is Timestamp
            ? proposedAtRaw
            : Timestamp.fromDate(DateTime.now());
        transaction.set(appointmentRef, <String, dynamic>{
          "conversationId": data["conversationId"],
          "matchId": data["matchId"],
          "proposalId": proposalId,
          "scheduledAt": proposedAt,
          "status": ScheduleAppointmentStatus.confirmed.value,
          "scheduleType": data["scheduleType"] ?? "interview",
          "jobId": data["jobId"],
          "updatedBy": responderUid.trim(),
          "updatedAt": FieldValue.serverTimestamp(),
          "statusHistory": FieldValue.arrayUnion([
            <String, dynamic>{
              "status": ScheduleAppointmentStatus.confirmed.value,
              "updatedBy": responderUid.trim(),
              "updatedAt": FieldValue.serverTimestamp(),
            },
          ]),
        }, SetOptions(merge: true));
        transaction.set(
          _firestore
              .collection("conversations")
              .doc(data["conversationId"] as String? ?? ""),
          <String, dynamic>{
            "schedule": <String, dynamic>{
              "appointmentId": appointmentId,
              "status": ScheduleAppointmentStatus.confirmed.value,
              "updatedAt": FieldValue.serverTimestamp(),
            },
          },
          SetOptions(merge: true),
        );
        notificationPayload = <String, dynamic>{
          "proposalId": proposalId,
          "appointmentId": appointmentId,
          "scheduledAt": proposedAt,
          "scheduleType": data["scheduleType"] ?? "interview",
        };
      } else {
        notificationPayload = <String, dynamic>{"proposalId": proposalId};
      }
    });

    await _createNotificationEvent(
      type: notificationType ?? "schedule_proposal_updated",
      conversationId: conversationId,
      matchId: matchId,
      actorUid: responderUid,
      payload: notificationPayload ?? <String, dynamic>{},
    );
  }

  @override
  Future<void> rescheduleAppointment({
    required String appointmentId,
    required String updaterUid,
    required DateTime newScheduledAt,
    String? note,
  }) async {
    final ref = _appointmentsCollection.doc(appointmentId);
    String conversationId = "";
    String matchId = "";
    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(ref);
      if (!snapshot.exists) {
        throw FirebaseException(
          plugin: "cloud_firestore",
          code: "not-found",
          message: "Appointment not found.",
        );
      }
      final data = snapshot.data() ?? <String, dynamic>{};
      conversationId = (data["conversationId"] as String? ?? "").trim();
      matchId = (data["matchId"] as String? ?? "").trim();
      transaction.update(ref, <String, dynamic>{
        "scheduledAt": Timestamp.fromDate(newScheduledAt),
        "status": ScheduleAppointmentStatus.rescheduled.value,
        "updatedBy": updaterUid.trim(),
        "updatedAt": FieldValue.serverTimestamp(),
        "note": note?.trim(),
        "statusHistory": FieldValue.arrayUnion([
          <String, dynamic>{
            "status": ScheduleAppointmentStatus.rescheduled.value,
            "updatedBy": updaterUid.trim(),
            "updatedAt": FieldValue.serverTimestamp(),
          },
        ]),
      });
      transaction.set(
        _firestore.collection("conversations").doc(conversationId),
        <String, dynamic>{
          "schedule": <String, dynamic>{
            "appointmentId": appointmentId,
            "status": ScheduleAppointmentStatus.rescheduled.value,
            "updatedAt": FieldValue.serverTimestamp(),
            "updatedBy": updaterUid.trim(),
          },
        },
        SetOptions(merge: true),
      );
    });

    await _createNotificationEvent(
      type: "schedule_appointment_rescheduled",
      conversationId: conversationId,
      matchId: matchId,
      actorUid: updaterUid,
      payload: <String, dynamic>{
        "appointmentId": appointmentId,
        "scheduledAt": Timestamp.fromDate(newScheduledAt),
      },
    );
  }

  @override
  Future<void> cancelAppointment({
    required String appointmentId,
    required String updaterUid,
    String? note,
  }) async {
    final ref = _appointmentsCollection.doc(appointmentId);
    String conversationId = "";
    String matchId = "";
    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(ref);
      if (!snapshot.exists) {
        throw FirebaseException(
          plugin: "cloud_firestore",
          code: "not-found",
          message: "Appointment not found.",
        );
      }
      final data = snapshot.data() ?? <String, dynamic>{};
      conversationId = (data["conversationId"] as String? ?? "").trim();
      matchId = (data["matchId"] as String? ?? "").trim();
      transaction.update(ref, <String, dynamic>{
        "status": ScheduleAppointmentStatus.canceled.value,
        "updatedBy": updaterUid.trim(),
        "updatedAt": FieldValue.serverTimestamp(),
        "note": note?.trim(),
        "statusHistory": FieldValue.arrayUnion([
          <String, dynamic>{
            "status": ScheduleAppointmentStatus.canceled.value,
            "updatedBy": updaterUid.trim(),
            "updatedAt": FieldValue.serverTimestamp(),
          },
        ]),
      });
      transaction.set(
        _firestore.collection("conversations").doc(conversationId),
        <String, dynamic>{
          "schedule": <String, dynamic>{
            "appointmentId": appointmentId,
            "status": ScheduleAppointmentStatus.canceled.value,
            "updatedAt": FieldValue.serverTimestamp(),
            "updatedBy": updaterUid.trim(),
          },
        },
        SetOptions(merge: true),
      );
    });

    await _createNotificationEvent(
      type: "schedule_appointment_canceled",
      conversationId: conversationId,
      matchId: matchId,
      actorUid: updaterUid,
      payload: <String, dynamic>{"appointmentId": appointmentId},
    );
  }

  Future<void> _createNotificationEvent({
    required String type,
    required String conversationId,
    required String matchId,
    required String actorUid,
    required Map<String, dynamic> payload,
  }) async {
    final normalizedType = type.trim().toLowerCase();
    final entityId = ScheduleNotificationEventKey.entityIdFromPayload(
      payload,
      matchId,
    );
    final idempotencyKey = ScheduleNotificationEventKey.idempotencyKey(
      eventType: normalizedType,
      matchId: matchId,
      entityId: entityId,
      actorUid: actorUid,
    );
    final eventId = ScheduleNotificationEventKey.firestoreDocumentId(
      idempotencyKey,
    );
    await _notificationsCollection.doc(eventId).set(<String, dynamic>{
      "eventType": normalizedType,
      "source": "scheduling",
      "conversationId": conversationId,
      "matchId": matchId,
      "actorUid": actorUid,
      "targetUids": const <String>[],
      "entity": <String, dynamic>{
        "type": normalizedType.startsWith("schedule_appointment")
            ? "schedule_appointment"
            : "schedule_proposal",
        "proposalId": payload["proposalId"],
        "appointmentId": payload["appointmentId"],
      },
      "idempotencyKey": idempotencyKey,
      "deepLink": <String, dynamic>{
        "routePath": "/chat/$conversationId",
        "fallbackRoutePath": "/notifications",
        "context": <String, dynamic>{
          "conversationId": conversationId,
          "matchId": matchId,
          "proposalId": payload["proposalId"],
          "appointmentId": payload["appointmentId"],
        },
      },
      "payload": payload,
      "delivery": <String, dynamic>{
        "status": "pending",
        "retryCount": 0,
        "maxRetries": 5,
        "nextAttemptAt": FieldValue.serverTimestamp(),
      },
      "createdAt": FieldValue.serverTimestamp(),
      "occurredAt": FieldValue.serverTimestamp(),
    });

    if (type == "schedule_proposal_accepted") {
      final scheduledAtRaw = payload["scheduledAt"];
      final scheduledAt = scheduledAtRaw is Timestamp
          ? scheduledAtRaw.toDate()
          : DateTime.now().add(const Duration(hours: 24));
      final participants = <String>{actorUid.trim()};
      final appointmentId = (payload["appointmentId"] as String? ?? "").trim();
      if (appointmentId.isNotEmpty) {
        final appointmentSnap = await _appointmentsCollection
            .doc(appointmentId)
            .get();
        final data = appointmentSnap.data();
        if (data != null) {
          final proposalId = (data["proposalId"] as String? ?? "").trim();
          if (proposalId.isNotEmpty) {
            final proposalSnap = await _collection.doc(proposalId).get();
            final proposalData = proposalSnap.data();
            final proposalActor =
                (proposalData?["proposerUid"] as String? ?? "").trim();
            final proposalResponder =
                (proposalData?["lastResponderUid"] as String? ?? "").trim();
            if (proposalActor.isNotEmpty) {
              participants.add(proposalActor);
            }
            if (proposalResponder.isNotEmpty) {
              participants.add(proposalResponder);
            }
          }
        }
      }
      final targets = participants.where((uid) => uid.isNotEmpty).toList();
      await _remindersCollection.add(<String, dynamic>{
        "eventType": "schedule_reminder_24h",
        "actorUid": actorUid,
        "conversationId": conversationId,
        "matchId": matchId,
        "appointmentId": payload["appointmentId"],
        "targetUids": targets,
        "triggerAt": Timestamp.fromDate(
          scheduledAt.subtract(const Duration(hours: 24)),
        ),
        "status": "pending",
        "retryCount": 0,
        "maxRetries": 5,
        "nextAttemptAt": FieldValue.serverTimestamp(),
        "createdAt": FieldValue.serverTimestamp(),
      });
      await _remindersCollection.add(<String, dynamic>{
        "eventType": "schedule_reminder_1h",
        "actorUid": actorUid,
        "conversationId": conversationId,
        "matchId": matchId,
        "appointmentId": payload["appointmentId"],
        "targetUids": targets,
        "triggerAt": Timestamp.fromDate(
          scheduledAt.subtract(const Duration(hours: 1)),
        ),
        "status": "pending",
        "retryCount": 0,
        "maxRetries": 5,
        "nextAttemptAt": FieldValue.serverTimestamp(),
        "createdAt": FieldValue.serverTimestamp(),
      });
    }
  }

  String _normalizeScheduleType(String raw) {
    final value = raw.trim().toLowerCase();
    if (value == "trial_shift") return "trial_shift";
    return "interview";
  }
}
