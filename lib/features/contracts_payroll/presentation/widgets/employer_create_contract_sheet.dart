import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/user_safe_error.dart';
import '../../../../core/theme/worknow_banani_palette.dart';
import '../../../../core/ui/worknow_snackbar.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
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
  String? _selectedJobId;
  String? _selectedConversationId;
  bool _sending = false;

  final _titleCtrl = TextEditingController();
  final _companyCtrl = TextEditingController();
  final _scheduleCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  String _payRateLabel = '';
  late final Future<_ContractCreationSourceData> _creationDataFuture;

  @override
  void initState() {
    super.initState();
    _creationDataFuture = _loadCreationSourceData(widget.employerUid);
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _companyCtrl.dispose();
    _scheduleCtrl.dispose();
    _locationCtrl.dispose();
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
                      return _buildForm(context, snapshot.data!);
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
    final selectedJob = _selectedById(
      data.jobs,
      _selectedJobId,
      (item) => item.id,
    );
    final selectedConversation = _selectedById(
      data.conversations,
      _selectedConversationId,
      (item) => item.id,
    );
    _ensureCreationDefaults(data);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _SheetStepLabel(
          step: 1,
          title: 'Select hire',
          subtitle: 'Match, job, and chat thread',
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          initialValue: selectedMatch?.id,
          decoration: _sheetInputDecoration('Match'),
          items: data.matches
              .map(
                (match) => DropdownMenuItem(
                  value: match.id,
                  child: Text(
                    'Worker ${match.workerUid} • ${match.status}',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              )
              .toList(growable: false),
          onChanged: (value) {
            setState(() => _selectedMatchId = value);
            final match = _selectedById(
              data.matches,
              value,
              (item) => item.id,
            );
            if (match == null) return;
            final matchedJob = _firstWhereOrNull(
              data.jobs,
              (job) => job.id == match.jobId,
            );
            final matchedConversation = _firstWhereOrNull(
              data.conversations,
              (conversation) => conversation.matchId == match.id,
            );
            setState(() {
              _selectedJobId = matchedJob?.id ?? _selectedJobId;
              _selectedConversationId = matchedConversation?.id;
            });
            if (matchedJob != null) {
              _applyJobPreset(
                job: matchedJob,
                companyName: data.companyName,
              );
            }
          },
        ),
        const SizedBox(height: 10),
        DropdownButtonFormField<String>(
          initialValue: selectedJob?.id,
          decoration: _sheetInputDecoration('Job'),
          items: data.jobs
              .map(
                (job) => DropdownMenuItem(
                  value: job.id,
                  child: Text(
                    job.title,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              )
              .toList(growable: false),
          onChanged: (value) {
            setState(() => _selectedJobId = value);
            final job = _selectedById(data.jobs, value, (item) => item.id);
            if (job != null) {
              _applyJobPreset(job: job, companyName: data.companyName);
            }
          },
        ),
        const SizedBox(height: 10),
        DropdownButtonFormField<String>(
          initialValue: selectedConversation?.id,
          decoration: _sheetInputDecoration('Chat thread'),
          items: data.conversations
              .map(
                (conversation) => DropdownMenuItem(
                  value: conversation.id,
                  child: Text(
                    'Match ${conversation.matchId}',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              )
              .toList(growable: false),
          onChanged: (value) =>
              setState(() => _selectedConversationId = value),
        ),
        const SizedBox(height: 20),
        const _SheetStepLabel(
          step: 2,
          title: 'Shift details',
          subtitle: 'Prefilled from the job — edit as needed',
        ),
        const SizedBox(height: 12),
        _sheetField(_titleCtrl, 'Job title'),
        _sheetField(_companyCtrl, 'Company name'),
        _sheetField(_scheduleCtrl, 'Schedule'),
        _sheetField(_locationCtrl, 'Job location'),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: _sending
              ? null
              : () => _sendShift(
                  context,
                  data: data,
                  selectedMatch: selectedMatch,
                  selectedJob: selectedJob,
                  selectedConversation: selectedConversation,
                ),
          icon: _sending
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Icon(Icons.send_rounded, size: 18),
          label: Text(_sending ? 'Sending…' : 'Send shift'),
          style: FilledButton.styleFrom(
            backgroundColor: WorkNowBananiPalette.primary,
            foregroundColor: Colors.white,
            disabledBackgroundColor: WorkNowBananiPalette.primary.withValues(alpha: 0.5),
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
    required _JobChoice? selectedJob,
    required _ConversationChoice? selectedConversation,
  }) async {
    final match =
        selectedMatch ??
        (data.matches.isNotEmpty ? data.matches.first : null);
    final job = selectedJob ?? (data.jobs.isNotEmpty ? data.jobs.first : null);
    final conversation =
        selectedConversation ??
        (data.conversations.isNotEmpty ? data.conversations.first : null);

    if (match == null ||
        job == null ||
        conversation == null ||
        match.workerUid.trim().isEmpty) {
      context.showWorkNowSnackBar(
        'Select match, job, and chat before sending shift.',
        variant: WorkNowSnackBarVariant.warning,
      );
      return;
    }

    setState(() => _sending = true);
    try {
      final repo = widget.parentRef.read(contractsPayrollRepositoryProvider);
      await repo.sendShiftToWorker(
        matchId: match.id,
        jobId: job.id,
        conversationId: conversation.id,
        employerUid: widget.employerUid,
        workerUid: match.workerUid,
        jobTitle: _titleCtrl.text.trim(),
        companyName: _companyCtrl.text.trim(),
        payRateLabel: _payRateLabel,
        scheduleLabel: _scheduleCtrl.text.trim(),
        jobLocation: _locationCtrl.text.trim(),
        hourlyRate: _hourlyRateFromPayLabel(_payRateLabel),
      );
      if (!context.mounted) return;
      widget.onClose();
      context.showWorkNowSnackBar(
        'Shift sent.',
        variant: WorkNowSnackBarVariant.success,
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Widget _sheetField(
    TextEditingController controller,
    String label, {
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        style: const TextStyle(color: Color(0xFF1E293B)),
        decoration: _sheetInputDecoration(label),
      ),
    );
  }

  static InputDecoration _sheetInputDecoration(String label) => InputDecoration(
    labelText: label,
    labelStyle: const TextStyle(color: Color(0xFF64748B)),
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
      borderSide: const BorderSide(color: WorkNowBananiPalette.primary, width: 1.5),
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
    final conversationDocs = await _safeQueryDocs(
      () => firestore
          .collection('conversations')
          .where('participantUids', arrayContains: uid)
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

    final matches = matchDocs
        .map((doc) {
          final d = doc.data();
          return _MatchChoice(
            id: doc.id,
            workerUid: (d['workerUid'] as String? ?? '').trim(),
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

    final conversations = conversationDocs
        .map((doc) {
          final d = doc.data();
          return _ConversationChoice(
            id: doc.id,
            matchId: (d['matchId'] as String? ?? '').trim(),
          );
        })
        .where((item) => item.matchId.isNotEmpty)
        .toList(growable: false);

    final companyName = (companyData?['companyName'] as String? ?? '').trim();

    return _ContractCreationSourceData(
      matches: matches,
      jobs: jobs,
      conversations: conversations,
      companyName: companyName,
    );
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

  void _ensureCreationDefaults(_ContractCreationSourceData data) {
    if (_selectedMatchId != null || data.matches.isEmpty) return;
    final firstMatch = data.matches.first;
    final matchedJob = _firstWhereOrNull(
      data.jobs,
      (job) => job.id == firstMatch.jobId,
    );
    final matchedConversation = _firstWhereOrNull(
      data.conversations,
      (conversation) => conversation.matchId == firstMatch.id,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() {
        _selectedMatchId = firstMatch.id;
        _selectedJobId =
            matchedJob?.id ??
            (data.jobs.isNotEmpty ? data.jobs.first.id : null);
        _selectedConversationId =
            matchedConversation?.id ??
            (data.conversations.isNotEmpty
                ? data.conversations.first.id
                : null);
      });
      if (matchedJob != null) {
        _applyJobPreset(job: matchedJob, companyName: data.companyName);
      }
    });
  }

  void _applyJobPreset({required _JobChoice job, required String companyName}) {
    _titleCtrl.text = job.title;
    _companyCtrl.text = companyName;
    _payRateLabel = job.pay;
    _scheduleCtrl.text = job.schedule;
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
    required this.subtitle,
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
    required this.conversations,
    required this.companyName,
  });

  final List<_MatchChoice> matches;
  final List<_JobChoice> jobs;
  final List<_ConversationChoice> conversations;
  final String companyName;
}

class _MatchChoice {
  const _MatchChoice({
    required this.id,
    required this.workerUid,
    required this.jobId,
    required this.status,
  });

  final String id;
  final String workerUid;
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

class _ConversationChoice {
  const _ConversationChoice({required this.id, required this.matchId});

  final String id;
  final String matchId;
}
