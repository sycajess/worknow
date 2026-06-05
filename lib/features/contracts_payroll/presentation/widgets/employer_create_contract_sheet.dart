import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/errors/user_safe_error.dart';
import '../../../../core/media/media_upload_limits.dart';
import '../../../../core/theme/worknow_banani_palette.dart';
import '../../../../core/ui/worknow_snackbar.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../chat/presentation/providers/chat_providers.dart';
import '../../../swipe/domain/match_id_utils.dart';
import '../../../worker_profile/presentation/providers/worker_profile_providers.dart';
import '../providers/contracts_payroll_providers.dart';

Future<void> showEmployerSendShiftSheet({
  required BuildContext context,
  required WidgetRef ref,
  required String employerUid,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => _EmployerCreateContractSheet(
      parentRef: ref,
      employerUid: employerUid,
      onClose: () => Navigator.of(sheetContext).pop(),
    ),
  );
}

class _EmployerCreateContractSheet extends ConsumerStatefulWidget {
  const _EmployerCreateContractSheet({
    required this.parentRef,
    required this.employerUid,
    required this.onClose,
  });

  final WidgetRef parentRef;
  final String employerUid;
  final VoidCallback onClose;

  @override
  ConsumerState<_EmployerCreateContractSheet> createState() =>
      _EmployerCreateContractSheetState();
}

class _EmployerCreateContractSheetState
    extends ConsumerState<_EmployerCreateContractSheet> {
  String? _selectedMatchId;
  bool _sending = false;
  bool _defaultsApplied = false;

  final _roleCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _payCtrl = TextEditingController();
  DateTime _shiftDate = DateTime.now();
  TimeOfDay _startTime = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 17, minute: 0);
  Uint8List? _attachmentBytes;
  String? _attachmentName;
  bool _uploadingAttachment = false;
  late final Future<_ContractCreationSourceData> _creationDataFuture;

  @override
  void initState() {
    super.initState();
    _creationDataFuture = _loadCreationSourceData(widget.employerUid);
  }

  @override
  void dispose() {
    _roleCtrl.dispose();
    _locationCtrl.dispose();
    _payCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    final viewInsets = MediaQuery.viewInsetsOf(context).bottom;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.92;

    return Padding(
      padding: EdgeInsets.only(bottom: viewInsets),
      child: Container(
        margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        constraints: BoxConstraints(maxHeight: maxHeight),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: const [
            BoxShadow(
              color: Color(0x22000000),
              blurRadius: 24,
              offset: Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE2E8F0),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5F3FF),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.schedule_rounded,
                        color: WorkNowBananiPalette.primary,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Send shift',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Log a shift for a matched worker',
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFF64748B),
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: widget.onClose,
                      icon: const Icon(Icons.close_rounded),
                      color: const Color(0xFF94A3B8),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, color: Color(0xFFF1F5F9)),
              Flexible(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(20, 16, 20, 16 + bottom),
                  child: FutureBuilder<_ContractCreationSourceData>(
                    future: _creationDataFuture,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState != ConnectionState.done) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 48),
                          child: Center(
                            child: SizedBox(
                              width: 28,
                              height: 28,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: WorkNowBananiPalette.primary,
                              ),
                            ),
                          ),
                        );
                      }
                      if (snapshot.hasError || !snapshot.hasData) {
                        return _SheetErrorBanner(
                          message: userSafeErrorMessage(
                            fallbackMessage:
                                'Could not load shift options right now.',
                            context: 'employer_shift_creation_options_load',
                            error: snapshot.error,
                            stackTrace: snapshot.stackTrace,
                          ),
                        );
                      }
                      final data = snapshot.data!;
                      if (!_defaultsApplied && data.matches.isNotEmpty) {
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          if (!mounted || _defaultsApplied) return;
                          setState(() => _applyCreationDefaultsOnce(data));
                        });
                      }
                      return _buildForm(context, data);
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildForm(BuildContext context, _ContractCreationSourceData data) {
    if (data.matches.isEmpty) {
      return const _SheetErrorBanner(
        message:
            'No matches yet. Hire a worker from Jobs before sending a shift.',
      );
    }

    final selectedMatch = _selectedById(
      data.matches,
      _selectedMatchId,
      (item) => item.id,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _SheetStepLabel(
          step: 1,
          title: 'Select worker',
          subtitle: 'Choose who this shift is for',
        ),
        const SizedBox(height: 12),
        _WorkerSelectField(
          matches: data.matches,
          data: data,
          selectedMatch: selectedMatch,
          onSelected: (match) {
            setState(() => _selectedMatchId = match.id);
            final matchedJob = _firstWhereOrNull(
              data.jobs,
              (job) => job.id == match.jobId,
            );
            if (matchedJob != null) {
              _applyJobPreset(job: matchedJob);
            }
          },
        ),
        const SizedBox(height: 20),
        const _SheetStepLabel(
          step: 2,
          title: 'Shift details',
        ),
        const SizedBox(height: 12),
        _sheetField(_roleCtrl, 'Job role'),
        _dateField(context),
        Row(
          children: [
            Expanded(child: _timeField(context, label: 'Start time', isStart: true)),
            const SizedBox(width: 10),
            Expanded(child: _timeField(context, label: 'End time', isStart: false)),
          ],
        ),
        _sheetField(_payCtrl, 'Pay', hint: 'e.g. \$18/hr or \$150 shift'),
        _sheetField(_locationCtrl, 'Location'),
        const SizedBox(height: 16),
        Text(
          'Attachment (optional)',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade600,
          ),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: _sending || _uploadingAttachment ? null : _pickAttachment,
          icon: Icon(
            _attachmentBytes == null
                ? Icons.attach_file_rounded
                : Icons.description_outlined,
            size: 18,
          ),
          label: Text(
            _attachmentName ?? 'Attach document (PDF, DOC, image)',
            overflow: TextOverflow.ellipsis,
          ),
          style: OutlinedButton.styleFrom(
            foregroundColor: WorkNowBananiPalette.primary,
            side: const BorderSide(color: Color(0xFFE2E8F0)),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        if (_attachmentBytes != null) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  _attachmentName ?? 'Attachment selected',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF64748B),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              TextButton(
                onPressed: _sending || _uploadingAttachment
                    ? null
                    : () => setState(() {
                          _attachmentBytes = null;
                          _attachmentName = null;
                        }),
                child: const Text('Remove'),
              ),
            ],
          ),
        ],
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: _sending || _uploadingAttachment
              ? null
              : () => _sendShift(
                    context,
                    data: data,
                    selectedMatch: selectedMatch,
                  ),
          icon: _sending || _uploadingAttachment
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Icon(Icons.send_rounded, size: 18),
          label: Text(
            _uploadingAttachment
                ? 'Uploading…'
                : _sending
                    ? 'Sending…'
                    : 'Send shift',
          ),
          style: FilledButton.styleFrom(
            backgroundColor: WorkNowBananiPalette.primary,
            foregroundColor: Colors.white,
            disabledBackgroundColor:
                WorkNowBananiPalette.primary.withValues(alpha: 0.5),
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _sendShift(
    BuildContext context, {
    required _ContractCreationSourceData data,
    required _MatchChoice? selectedMatch,
  }) async {
    final match =
        selectedMatch ??
        (data.matches.isNotEmpty ? data.matches.first : null);
    final job = _jobForMatch(data, match);

    if (match == null || job == null || match.workerUid.trim().isEmpty) {
      context.showWorkNowSnackBar(
        'Select a worker before sending shift.',
        variant: WorkNowSnackBarVariant.warning,
      );
      return;
    }

    final role = _roleCtrl.text.trim();
    final location = _locationCtrl.text.trim();
    final payLabel = _payCtrl.text.trim();
    if (role.isEmpty || location.isEmpty || payLabel.isEmpty) {
      context.showWorkNowSnackBar(
        'Fill in job role, pay, and location.',
        variant: WorkNowSnackBarVariant.warning,
      );
      return;
    }

    final shiftStart = _combineDateAndTime(_shiftDate, _startTime);
    final shiftEnd = _combineDateAndTime(_shiftDate, _endTime);
    final scheduleLabel = _formatShiftSchedule(shiftStart, shiftEnd);

    setState(() => _sending = true);
    try {
      final conversationId =
          MatchIdUtils.conversationDocumentIdFromMatchId(match.id);
      try {
        await widget.parentRef
            .read(chatRepositoryProvider)
            .createConversationForMatch(
              matchId: match.id,
              requesterUid: widget.employerUid,
            );
      } catch (_) {
        // Conversation may already exist.
      }

      String? attachmentUrl;
      String? attachmentName;
      if (_attachmentBytes != null) {
        setState(() => _uploadingAttachment = true);
        final uploaded = await _uploadShiftAttachment(
          employerUid: widget.employerUid,
          bytes: _attachmentBytes!,
          fileName: _attachmentName ?? 'shift_document.pdf',
        );
        attachmentUrl = uploaded.url;
        attachmentName = uploaded.name;
        if (mounted) setState(() => _uploadingAttachment = false);
      }

      final repo = widget.parentRef.read(contractsPayrollRepositoryProvider);
      await repo.sendShiftToWorker(
        matchId: match.id,
        jobId: job.id,
        conversationId: conversationId,
        employerUid: widget.employerUid,
        workerUid: match.workerUid,
        jobTitle: role,
        companyName: data.companyName,
        payRateLabel: payLabel,
        scheduleLabel: scheduleLabel,
        jobLocation: location,
        hourlyRate: _hourlyRateFromPayLabel(payLabel),
        shiftStartAt: shiftStart,
        shiftEndAt: shiftEnd,
        attachmentUrl: attachmentUrl,
        attachmentName: attachmentName,
      );
      if (!context.mounted) return;
      widget.onClose();
      context.showWorkNowSnackBar(
        'Shift sent to ${match.workerName.trim().isNotEmpty ? match.workerName.trim() : 'worker'}.',
        variant: WorkNowSnackBarVariant.success,
      );
    } finally {
      if (mounted) {
        setState(() {
          _sending = false;
          _uploadingAttachment = false;
        });
      }
    }
  }

  Future<void> _pickAttachment() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf', 'doc', 'docx', 'txt', 'png', 'jpg', 'jpeg'],
      withData: true,
    );
    if (result == null || result.files.isEmpty) return;
    final file = result.files.first;
    final bytes = file.bytes;
    if (bytes == null || bytes.isEmpty) {
      if (!mounted) return;
      context.showWorkNowSnackBar(
        'Selected file is empty or unreadable.',
        variant: WorkNowSnackBarVariant.warning,
      );
      return;
    }
    if (bytes.length > MediaUploadLimits.maxChatDocumentBytes) {
      if (!mounted) return;
      context.showWorkNowSnackBar(
        'File too large (max ${MediaUploadLimits.formatMegabytes(MediaUploadLimits.maxChatDocumentBytes)} MB).',
        variant: WorkNowSnackBarVariant.warning,
      );
      return;
    }
    setState(() {
      _attachmentBytes = Uint8List.fromList(bytes);
      _attachmentName = file.name.trim().isEmpty ? 'attachment' : file.name.trim();
    });
  }

  Future<({String url, String name})> _uploadShiftAttachment({
    required String employerUid,
    required Uint8List bytes,
    required String fileName,
  }) async {
    final storage = widget.parentRef.read(firebaseStorageProvider);
    final safeName = fileName.replaceAll(RegExp(r'[^a-zA-Z0-9._-]+'), '_');
    final ext = _extension(safeName);
    final path =
        'employer_profiles/${employerUid.trim()}/documents/shift_${DateTime.now().millisecondsSinceEpoch}.$ext';
    final refStorage = storage.ref().child(path);
    await refStorage.putData(
      bytes,
      SettableMetadata(contentType: _contentTypeForExtension(ext)),
    );
    final url = await refStorage.getDownloadURL();
    return (url: url, name: safeName);
  }

  String _extension(String fileName) {
    final idx = fileName.lastIndexOf('.');
    if (idx == -1 || idx == fileName.length - 1) return 'pdf';
    final ext = fileName.substring(idx + 1).toLowerCase();
    const allowed = {'pdf', 'doc', 'docx', 'txt', 'png', 'jpg', 'jpeg'};
    return allowed.contains(ext) ? ext : 'pdf';
  }

  String _contentTypeForExtension(String extension) {
    switch (extension) {
      case 'pdf':
        return 'application/pdf';
      case 'doc':
        return 'application/msword';
      case 'docx':
        return 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
      case 'txt':
        return 'text/plain';
      case 'png':
        return 'image/png';
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      default:
        return 'application/octet-stream';
    }
  }

  Widget _sheetField(
    TextEditingController controller,
    String label, {
    int maxLines = 1,
    String? hint,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        style: const TextStyle(color: Color(0xFF1E293B)),
        decoration: _sheetInputDecoration(label, hint: hint),
      ),
    );
  }

  static InputDecoration _sheetInputDecoration(
    String label, {
    String? hint,
  }) =>
      InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: const TextStyle(color: Color(0xFF64748B)),
        hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: WorkNowBananiPalette.primary,
            width: 1.5,
          ),
        ),
      );

  Future<_ContractCreationSourceData> _loadCreationSourceData(
    String employerUid,
  ) async {
    final firestore = widget.parentRef.read(firebaseFirestoreProvider);
    final uid = employerUid.trim();

    final matchDocs = await _safeQueryDocs(
      () => firestore
          .collection('matches')
          .where('participantUids', arrayContains: uid)
          .orderBy('updatedAt', descending: true)
          .limit(120)
          .get(),
    );
    final jobDocs = await _safeQueryDocs(
      () => firestore
          .collection('job_postings')
          .where('employerUid', isEqualTo: uid)
          .orderBy('updatedAt', descending: true)
          .limit(120)
          .get(),
    );

    Map<String, dynamic>? companyData;
    try {
      companyData = (await firestore.collection('employer_profiles').doc(uid).get())
          .data();
    } on FirebaseException catch (e) {
      if (e.code != 'permission-denied') rethrow;
      companyData = null;
    }

    final workerUids = matchDocs
        .map((doc) => (doc.data()['workerUid'] as String? ?? '').trim())
        .where((id) => id.isNotEmpty)
        .toSet();
    final workerProfiles = await _loadWorkerProfiles(firestore, workerUids);

    final matches = matchDocs
        .map((doc) {
          final d = doc.data();
          final workerUid = (d['workerUid'] as String? ?? '').trim();
          final profile = workerProfiles[workerUid];
          return _MatchChoice(
            id: doc.id,
            workerUid: workerUid,
            workerName: profile?.name ?? '',
            workerPhotoUrl: profile?.photoUrl,
            jobId: (d['jobId'] as String? ?? '').trim(),
            status: (d['status'] as String? ?? '').trim(),
          );
        })
        .toList(growable: false);

    final jobs = jobDocs
        .map((doc) {
          final d = doc.data();
          return _JobChoice(
            id: doc.id,
            title: (d['title'] as String? ?? '').trim(),
            pay: (d['pay'] as String? ?? '').trim(),
            schedule: (d['schedule'] as String? ?? '').trim(),
            location: (d['location'] as String? ?? '').trim(),
          );
        })
        .toList(growable: false);

    final companyName = (companyData?['companyName'] as String? ?? '').trim();

    return _ContractCreationSourceData(
      matches: matches,
      jobs: jobs,
      companyName: companyName,
    );
  }

  Future<Map<String, _WorkerProfilePreview>> _loadWorkerProfiles(
    FirebaseFirestore firestore,
    Set<String> workerUids,
  ) async {
    final profiles = <String, _WorkerProfilePreview>{};
    await Future.wait(
      workerUids.map((workerUid) async {
        try {
          final snap =
              await firestore.collection('worker_profiles').doc(workerUid).get();
          final data = snap.data();
          if (data == null) return;
          profiles[workerUid] = _WorkerProfilePreview(
            name: _workerDisplayName(data),
            photoUrl: _workerPhotoUrl(data),
          );
        } on FirebaseException catch (e) {
          if (e.code != 'permission-denied') rethrow;
        }
      }),
    );
    return profiles;
  }

  String? _workerPhotoUrl(Map<String, dynamic> data) {
    final photo = (data['photoUrl'] as String? ?? '').trim();
    if (photo.isNotEmpty) return photo;
    final photos = data['photoUrls'];
    if (photos is List && photos.isNotEmpty) {
      final first = (photos.first as String? ?? '').trim();
      if (first.isNotEmpty) return first;
    }
    return null;
  }

  String _workerDisplayName(Map<String, dynamic> data) {
    final name = (data['name'] as String? ?? '').trim();
    if (name.isNotEmpty) return name;
    final first = (data['firstName'] as String? ?? '').trim();
    final last = (data['lastName'] as String? ?? '').trim();
    final full = '$first $last'.trim();
    if (full.isNotEmpty) return full;
    return 'Worker';
  }

  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> _safeQueryDocs(
    Future<QuerySnapshot<Map<String, dynamic>>> Function() run,
  ) async {
    try {
      return (await run()).docs;
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        return const <QueryDocumentSnapshot<Map<String, dynamic>>>[];
      }
      rethrow;
    }
  }

  void _applyCreationDefaultsOnce(_ContractCreationSourceData data) {
    if (_defaultsApplied || data.matches.isEmpty) return;
    _defaultsApplied = true;
    final firstMatch = data.matches.first;
    final matchedJob = _firstWhereOrNull(
      data.jobs,
      (job) => job.id == firstMatch.jobId,
    );
    _selectedMatchId = firstMatch.id;
    if (matchedJob != null) {
      _applyJobPreset(job: matchedJob);
    }
  }

  _JobChoice? _jobForMatch(
    _ContractCreationSourceData data,
    _MatchChoice? match,
  ) {
    if (match == null) return null;
    return _firstWhereOrNull(data.jobs, (job) => job.id == match.jobId) ??
        (data.jobs.isNotEmpty ? data.jobs.first : null);
  }

  DateTime _combineDateAndTime(DateTime date, TimeOfDay time) {
    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }

  String _formatShiftSchedule(DateTime start, DateTime end) {
    final endAt = end.isAfter(start) ? end : end.add(const Duration(days: 1));
    final timeFormat = DateFormat.jm();
    return '${timeFormat.format(start)} – ${timeFormat.format(endAt)}';
  }

  Widget _dateField(BuildContext context) {
    final label = DateFormat('EEE, MMM d, yyyy').format(_shiftDate);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: _sending ? null : () => _pickShiftDate(context),
        borderRadius: BorderRadius.circular(12),
        child: InputDecorator(
          decoration: _sheetInputDecoration('Date'),
          child: Text(
            label,
            style: const TextStyle(color: Color(0xFF1E293B)),
          ),
        ),
      ),
    );
  }

  Widget _timeField(
    BuildContext context, {
    required String label,
    required bool isStart,
  }) {
    final time = isStart ? _startTime : _endTime;
    final formatted = MaterialLocalizations.of(context).formatTimeOfDay(time);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: _sending ? null : () => _pickShiftTime(context, isStart: isStart),
        borderRadius: BorderRadius.circular(12),
        child: InputDecorator(
          decoration: _sheetInputDecoration(label),
          child: Text(
            formatted,
            style: const TextStyle(color: Color(0xFF1E293B)),
          ),
        ),
      ),
    );
  }

  Future<void> _pickShiftDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _shiftDate,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _shiftDate = picked);
    }
  }

  Future<void> _pickShiftTime(
    BuildContext context, {
    required bool isStart,
  }) async {
    final initial = isStart ? _startTime : _endTime;
    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startTime = picked;
        } else {
          _endTime = picked;
        }
      });
    }
  }

  void _applyJobPreset({required _JobChoice job}) {
    _roleCtrl.text = job.title;
    _payCtrl.text = job.pay;
    _locationCtrl.text = job.location;
  }

  double _hourlyRateFromPayLabel(String pay) {
    final match = RegExp(r'(\d+(?:\.\d+)?)').firstMatch(pay.trim());
    if (match == null) return 0;
    return double.tryParse(match.group(1)!) ?? 0;
  }

  T? _selectedById<T>(
    List<T> source,
    String? id,
    String Function(T item) idOf,
  ) {
    if (id == null || id.trim().isEmpty) return null;
    return _firstWhereOrNull(source, (item) => idOf(item) == id);
  }

  T? _firstWhereOrNull<T>(Iterable<T> source, bool Function(T item) predicate) {
    for (final item in source) {
      if (predicate(item)) return item;
    }
    return null;
  }
}

class _SheetStepLabel extends StatelessWidget {
  const _SheetStepLabel({
    required this.step,
    required this.title,
    this.subtitle = '',
  });

  final int step;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: WorkNowBananiPalette.primary.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            '$step',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: WorkNowBananiPalette.primary,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1E293B),
                ),
              ),
              if (subtitle.trim().isNotEmpty)
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF64748B),
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SheetErrorBanner extends StatelessWidget {
  const _SheetErrorBanner({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF1F2),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFFECDD3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline_rounded, color: Color(0xFFE11D48)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: Color(0xFF9F1239), fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

class _ContractCreationSourceData {
  const _ContractCreationSourceData({
    required this.matches,
    required this.jobs,
    required this.companyName,
  });

  final List<_MatchChoice> matches;
  final List<_JobChoice> jobs;
  final String companyName;
}

class _MatchChoice {
  const _MatchChoice({
    required this.id,
    required this.workerUid,
    required this.workerName,
    this.workerPhotoUrl,
    required this.jobId,
    required this.status,
  });

  final String id;
  final String workerUid;
  final String workerName;
  final String? workerPhotoUrl;
  final String jobId;
  final String status;
}

class _JobChoice {
  const _JobChoice({
    required this.id,
    required this.title,
    required this.pay,
    required this.schedule,
    required this.location,
  });

  final String id;
  final String title;
  final String pay;
  final String schedule;
  final String location;
}

class _WorkerProfilePreview {
  const _WorkerProfilePreview({required this.name, this.photoUrl});

  final String name;
  final String? photoUrl;
}

class _WorkerSelectField extends StatelessWidget {
  const _WorkerSelectField({
    required this.matches,
    required this.data,
    required this.selectedMatch,
    required this.onSelected,
  });

  final List<_MatchChoice> matches;
  final _ContractCreationSourceData data;
  final _MatchChoice? selectedMatch;
  final ValueChanged<_MatchChoice> onSelected;

  @override
  Widget build(BuildContext context) {
    final match = selectedMatch ?? (matches.isNotEmpty ? matches.first : null);
    final jobTitle = match == null
        ? null
        : _firstWhereOrNull(data.jobs, (job) => job.id == match.jobId)?.title;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Worker',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color(0xFF64748B),
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: match == null
              ? null
              : () => _openPicker(context),
          borderRadius: BorderRadius.circular(14),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              children: [
                _WorkerAvatar(
                  name: match?.workerName ?? 'Worker',
                  photoUrl: match?.workerPhotoUrl,
                  radius: 22,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        match?.workerName.trim().isNotEmpty == true
                            ? match!.workerName.trim()
                            : 'Select a worker',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1E293B),
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (jobTitle != null && jobTitle.trim().isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          jobTitle.trim(),
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF64748B),
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
                const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: Color(0xFF94A3B8),
                  size: 24,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _openPicker(BuildContext context) async {
    final picked = await showModalBottomSheet<_MatchChoice>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => _WorkerPickerSheet(
        matches: matches,
        data: data,
        selectedMatchId: selectedMatch?.id,
      ),
    );
    if (picked != null) onSelected(picked);
  }

  T? _firstWhereOrNull<T>(Iterable<T> source, bool Function(T item) predicate) {
    for (final item in source) {
      if (predicate(item)) return item;
    }
    return null;
  }
}

class _WorkerPickerSheet extends StatelessWidget {
  const _WorkerPickerSheet({
    required this.matches,
    required this.data,
    required this.selectedMatchId,
  });

  final List<_MatchChoice> matches;
  final _ContractCreationSourceData data;
  final String? selectedMatchId;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.62,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 10),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: const Color(0xFFE2E8F0),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Choose worker',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1E293B),
                ),
              ),
            ),
          ),
          Flexible(
            child: ListView.separated(
              shrinkWrap: true,
              padding: EdgeInsets.fromLTRB(12, 0, 12, 12 + bottom),
              itemCount: matches.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final match = matches[index];
                final jobTitle = data.jobs
                    .where((job) => job.id == match.jobId)
                    .map((job) => job.title)
                    .firstWhere(
                      (title) => title.trim().isNotEmpty,
                      orElse: () => '',
                    );
                final selected = match.id == selectedMatchId;

                return Material(
                  color: selected
                      ? WorkNowBananiPalette.primary.withValues(alpha: 0.08)
                      : const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    onTap: () => Navigator.of(context).pop(match),
                    borderRadius: BorderRadius.circular(14),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          _WorkerAvatar(
                            name: match.workerName,
                            photoUrl: match.workerPhotoUrl,
                            radius: 24,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  match.workerName.trim().isNotEmpty
                                      ? match.workerName.trim()
                                      : 'Worker',
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF1E293B),
                                  ),
                                ),
                                if (jobTitle.isNotEmpty) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    jobTitle,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF64748B),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          if (selected)
                            const Icon(
                              Icons.check_circle_rounded,
                              color: WorkNowBananiPalette.primary,
                              size: 22,
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _WorkerAvatar extends StatelessWidget {
  const _WorkerAvatar({
    required this.name,
    this.photoUrl,
    required this.radius,
  });

  final String name;
  final String? photoUrl;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final trimmedPhoto = photoUrl?.trim() ?? '';
    final initial = name.trim().isNotEmpty ? name.trim()[0].toUpperCase() : 'W';

    return CircleAvatar(
      radius: radius,
      backgroundColor: WorkNowBananiPalette.primary.withValues(alpha: 0.12),
      backgroundImage:
          trimmedPhoto.isNotEmpty ? NetworkImage(trimmedPhoto) : null,
      child: trimmedPhoto.isEmpty
          ? Text(
              initial,
              style: TextStyle(
                fontSize: radius * 0.72,
                fontWeight: FontWeight.w800,
                color: WorkNowBananiPalette.primary,
              ),
            )
          : null,
    );
  }
}
