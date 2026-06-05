import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/firestore/firestore_snapshot_watch.dart';
import '../../../core/firestore/firestore_stream_helpers.dart';
import '../domain/models/shift_log.dart';
import '../domain/models/work_contract.dart';

class ContractsPayrollRepository {
  ContractsPayrollRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _contracts =>
      _firestore.collection('work_contracts');
  CollectionReference<Map<String, dynamic>> get _shiftLogs =>
      _firestore.collection('shift_logs');

  Stream<List<WorkContract>> watchWorkerContracts(String workerUid) {
    return firestoreStreamOrEmptyOnPermissionDenied(
      firestoreMapQuery<List<WorkContract>>(
        query: _contracts
            .where('workerUid', isEqualTo: workerUid.trim())
            .orderBy('updatedAt', descending: true),
        webImmediateValue: const <WorkContract>[],
        mapper: (s) => s.docs.map(_contractFromDoc).toList(growable: false),
      ),
      const <WorkContract>[],
    );
  }

  Stream<List<WorkContract>> watchEmployerContracts(String employerUid) {
    return firestoreStreamOrEmptyOnPermissionDenied(
      firestoreMapQuery<List<WorkContract>>(
        query: _contracts
            .where('employerUid', isEqualTo: employerUid.trim())
            .orderBy('updatedAt', descending: true),
        webImmediateValue: const <WorkContract>[],
        mapper: (s) => s.docs.map(_contractFromDoc).toList(growable: false),
      ),
      const <WorkContract>[],
    );
  }

  Stream<List<ShiftLog>> watchWorkerShiftLogs(String workerUid) {
    return firestoreStreamOrEmptyOnPermissionDenied(
      firestoreMapQuery<List<ShiftLog>>(
        query: _shiftLogs
            .where('workerUid', isEqualTo: workerUid.trim())
            .orderBy('updatedAt', descending: true),
        webImmediateValue: const <ShiftLog>[],
        mapper: (s) => s.docs.map(_shiftFromDoc).toList(growable: false),
      ),
      const <ShiftLog>[],
    );
  }

  Stream<List<ShiftLog>> watchEmployerShiftLogs(String employerUid) {
    return firestoreStreamOrEmptyOnPermissionDenied(
      firestoreMapQuery<List<ShiftLog>>(
        query: _shiftLogs
            .where('employerUid', isEqualTo: employerUid.trim())
            .orderBy('updatedAt', descending: true),
        webImmediateValue: const <ShiftLog>[],
        mapper: (s) => s.docs.map(_shiftFromDoc).toList(growable: false),
      ),
      const <ShiftLog>[],
    );
  }

  Stream<List<WorkContract>> watchContractsByConversation(
    String conversationId,
  ) {
    return firestoreStreamOrEmptyOnPermissionDenied(
      firestoreMapQuery<List<WorkContract>>(
        query: _contracts
            .where('conversationId', isEqualTo: conversationId.trim())
            .orderBy('updatedAt', descending: true),
        mapper: (s) => s.docs.map(_contractFromDoc).toList(growable: false),
      ),
      const <WorkContract>[],
    );
  }

  /// Creates an accepted contract record (required by rules) and starts a shift log.
  Future<void> sendShiftToWorker({
    required String matchId,
    required String jobId,
    required String conversationId,
    required String employerUid,
    required String workerUid,
    required String jobTitle,
    required String companyName,
    required String payRateLabel,
    required String scheduleLabel,
    required String jobLocation,
    required double hourlyRate,
    DateTime? shiftStartAt,
    DateTime? shiftEndAt,
    String shiftNotes = '',
    String? attachmentUrl,
    String? attachmentName,
  }) async {
    final contractRef = _contracts.doc(
      'contract_${DateTime.now().microsecondsSinceEpoch}',
    );
    final contractId = contractRef.id;
    await contractRef.set({
      'matchId': matchId.trim(),
      'jobId': jobId.trim(),
      'conversationId': conversationId.trim(),
      'employerUid': employerUid.trim(),
      'workerUid': workerUid.trim(),
      'jobTitle': jobTitle.trim(),
      'companyName': companyName.trim(),
      'payRateLabel': payRateLabel.trim(),
      'scheduleLabel': scheduleLabel.trim(),
      'jobLocation': jobLocation.trim(),
      'termsOfWork': shiftNotes.trim(),
      'status': WorkContractStatus.pending.value,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    await contractRef.set({
      'status': WorkContractStatus.accepted.value,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    final shiftRef = _shiftLogs.doc(
      'shift_${DateTime.now().microsecondsSinceEpoch}',
    );
    final estimatedHours = _estimatedHours(shiftStartAt, shiftEndAt);
    final estimatedPay =
        estimatedHours != null ? estimatedHours * hourlyRate : 0.0;
    await shiftRef.set({
      'contractId': contractId,
      'matchId': matchId.trim(),
      'jobId': jobId.trim(),
      'conversationId': conversationId.trim(),
      'employerUid': employerUid.trim(),
      'workerUid': workerUid.trim(),
      'shiftStatus': ShiftWorkStatus.started.value,
      'paymentStatus': ShiftPaymentStatus.notPaid.value,
      'hourlyRate': hourlyRate,
      'hoursWorked': estimatedHours ?? 0,
      'totalPay': estimatedPay,
      'jobTitle': jobTitle.trim(),
      'companyName': companyName.trim(),
      'scheduleLabel': scheduleLabel.trim(),
      'jobLocation': jobLocation.trim(),
      'payRateLabel': payRateLabel.trim(),
      'shiftNotes': shiftNotes.trim(),
      if (shiftStartAt != null) 'shiftStartAt': Timestamp.fromDate(shiftStartAt),
      if (shiftEndAt != null) 'shiftEndAt': Timestamp.fromDate(shiftEndAt),
      if (attachmentUrl != null && attachmentUrl.trim().isNotEmpty)
        'attachmentUrl': attachmentUrl.trim(),
      if (attachmentName != null && attachmentName.trim().isNotEmpty)
        'attachmentName': attachmentName.trim(),
      'startedAt': shiftStartAt != null
          ? Timestamp.fromDate(shiftStartAt)
          : FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  double? _estimatedHours(DateTime? start, DateTime? end) {
    if (start == null || end == null) return null;
    var endAt = end;
    if (!endAt.isAfter(start)) {
      endAt = endAt.add(const Duration(days: 1));
    }
    return endAt.difference(start).inMinutes / 60.0;
  }

  Future<void> createContract({
    required String matchId,
    required String jobId,
    required String conversationId,
    required String employerUid,
    required String workerUid,
    required String jobTitle,
    required String companyName,
    required String payRateLabel,
    required String scheduleLabel,
    required String jobLocation,
    required String termsOfWork,
  }) async {
    final ref = _contracts.doc(
      'contract_${DateTime.now().microsecondsSinceEpoch}',
    );
    await ref.set({
      'matchId': matchId.trim(),
      'jobId': jobId.trim(),
      'conversationId': conversationId.trim(),
      'employerUid': employerUid.trim(),
      'workerUid': workerUid.trim(),
      'jobTitle': jobTitle.trim(),
      'companyName': companyName.trim(),
      'payRateLabel': payRateLabel.trim(),
      'scheduleLabel': scheduleLabel.trim(),
      'jobLocation': jobLocation.trim(),
      'termsOfWork': termsOfWork.trim(),
      'status': WorkContractStatus.pending.value,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> respondToContract({
    required String contractId,
    required String workerUid,
    required WorkContractStatus status,
  }) async {
    await _contracts.doc(contractId).set({
      'status': status.value,
      'workerUid': workerUid.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> startShift({
    required WorkContract contract,
    required String employerUid,
    required double hourlyRate,
  }) async {
    final ref = _shiftLogs.doc(
      'shift_${DateTime.now().microsecondsSinceEpoch}',
    );
    await ref.set({
      'contractId': contract.id,
      'matchId': contract.matchId,
      'jobId': contract.jobId,
      'conversationId': contract.conversationId,
      'employerUid': employerUid.trim(),
      'workerUid': contract.workerUid,
      'shiftStatus': ShiftWorkStatus.started.value,
      'paymentStatus': ShiftPaymentStatus.notPaid.value,
      'hourlyRate': hourlyRate,
      'hoursWorked': 0,
      'totalPay': 0,
      'startedAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updatePaymentStatus({
    required String shiftId,
    required String employerUid,
    required ShiftPaymentStatus paymentStatus,
  }) async {
    await _shiftLogs.doc(shiftId).set({
      'employerUid': employerUid.trim(),
      'paymentStatus': paymentStatus.value,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  WorkContract _contractFromDoc(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data();
    return WorkContract(
      id: doc.id,
      matchId: (data['matchId'] as String? ?? '').trim(),
      jobId: (data['jobId'] as String? ?? '').trim(),
      conversationId: (data['conversationId'] as String? ?? '').trim(),
      employerUid: (data['employerUid'] as String? ?? '').trim(),
      workerUid: (data['workerUid'] as String? ?? '').trim(),
      jobTitle: (data['jobTitle'] as String? ?? '').trim(),
      companyName: (data['companyName'] as String? ?? '').trim(),
      payRateLabel: (data['payRateLabel'] as String? ?? '').trim(),
      scheduleLabel: (data['scheduleLabel'] as String? ?? '').trim(),
      jobLocation: (data['jobLocation'] as String? ?? '').trim(),
      termsOfWork: (data['termsOfWork'] as String? ?? '').trim(),
      status: WorkContractStatus.fromValue(
        (data['status'] as String? ?? WorkContractStatus.pending.value),
      ),
      createdAt: _toDateTime(data['createdAt']) ?? DateTime.now(),
      updatedAt: _toDateTime(data['updatedAt']) ?? DateTime.now(),
    );
  }

  ShiftLog _shiftFromDoc(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    return ShiftLog(
      id: doc.id,
      contractId: (data['contractId'] as String? ?? '').trim(),
      matchId: (data['matchId'] as String? ?? '').trim(),
      jobId: (data['jobId'] as String? ?? '').trim(),
      conversationId: (data['conversationId'] as String? ?? '').trim(),
      employerUid: (data['employerUid'] as String? ?? '').trim(),
      workerUid: (data['workerUid'] as String? ?? '').trim(),
      shiftStatus: ShiftWorkStatus.fromValue(
        data['shiftStatus'] as String? ?? ShiftWorkStatus.started.value,
      ),
      paymentStatus: ShiftPaymentStatus.fromValue(
        data['paymentStatus'] as String? ?? ShiftPaymentStatus.notPaid.value,
      ),
      hourlyRate: (data['hourlyRate'] as num?)?.toDouble() ?? 0,
      hoursWorked: (data['hoursWorked'] as num?)?.toDouble() ?? 0,
      totalPay: (data['totalPay'] as num?)?.toDouble() ?? 0,
      startedAt: _toDateTime(data['startedAt']) ?? DateTime.now(),
      completedAt: _toDateTime(data['completedAt']),
      updatedAt: _toDateTime(data['updatedAt']) ?? DateTime.now(),
      jobTitle: (data['jobTitle'] as String? ?? '').trim(),
      companyName: (data['companyName'] as String? ?? '').trim(),
      scheduleLabel: (data['scheduleLabel'] as String? ?? '').trim(),
      jobLocation: (data['jobLocation'] as String? ?? '').trim(),
      shiftNotes: (data['shiftNotes'] as String? ?? '').trim(),
      attachmentUrl: _nullableString(data['attachmentUrl']),
      attachmentName: _nullableString(data['attachmentName']),
      shiftStartAt: _toDateTime(data['shiftStartAt']),
      shiftEndAt: _toDateTime(data['shiftEndAt']),
      payRateLabel: (data['payRateLabel'] as String? ?? '').trim(),
    );
  }

  String? _nullableString(Object? raw) {
    final value = (raw as String?)?.trim() ?? '';
    return value.isEmpty ? null : value;
  }

  DateTime? _toDateTime(Object? raw) {
    if (raw == null) return null;
    if (raw is Timestamp) return raw.toDate();
    if (raw is DateTime) return raw;
    return null;
  }
}
