import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/errors/user_safe_error.dart';
import '../../../employer_profile/domain/models/employer_profile.dart';
import '../../../employer_profile/presentation/providers/employer_profile_providers.dart';
import '../../../job_posting/domain/models/job_posting.dart';
import '../../../job_posting/presentation/providers/job_posting_providers.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../ratings/presentation/widgets/shift_rating_action.dart';
import '../../domain/models/shift_log.dart';
import '../providers/contracts_payroll_providers.dart';

import '../../../../core/theme/worknow_banani_palette.dart';
import '../../../../core/ui/app_tab_labels.dart';
import '../../../../core/ui/plain_tab_title.dart';
import '../../../../shared/presentation/widgets/banani_app_shell.dart';

class _WorkPalette {
  static const Color bg = BananiTabPalette.background;
  static const Color surface = BananiTabPalette.surface;
  static const Color gold = BananiTabPalette.primary;
  static const Color emerald = WorkNowBananiPalette.success;
  static const Color textPrimary = BananiTabPalette.textPrimary;
  static const Color textMuted = BananiTabPalette.textMuted;
}

/// Worker **Work** tab — upcoming and completed shifts (Banani SwipeHire flow).
class WorkerContractsPayrollPage extends ConsumerWidget {
  const WorkerContractsPayrollPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(workerContractsProvider);
    final shiftsAsync = ref.watch(workerShiftLogsProvider);
    final top = MediaQuery.paddingOf(context).top;

    return Scaffold(
      backgroundColor: _WorkPalette.bg,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: EdgeInsets.fromLTRB(20, top + 16, 20, 16),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: BananiTabPalette.border)),
            ),
            child: Text(
              PlainTabTitle.display(AppTabLabels.workerWorkTitle),
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: _WorkPalette.textPrimary,
                letterSpacing: -0.4,
              ),
            ),
          ),
          Expanded(
            child: shiftsAsync.when(
              loading: () => const Center(
                child: CircularProgressIndicator(color: _WorkPalette.gold),
              ),
              error: (error, stack) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    userSafeErrorMessage(
                      fallbackMessage:
                          'Could not load your shifts right now.',
                      context: 'worker_shift_logs_load',
                      error: error,
                      stackTrace: stack,
                    ),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: _WorkPalette.textMuted),
                  ),
                ),
              ),
              data: (shifts) {
                final upcoming = shifts
                    .where((s) => s.shiftStatus == ShiftWorkStatus.started)
                    .toList()
                  ..sort((a, b) => b.startedAt.compareTo(a.startedAt));
                final completed = shifts
                    .where((s) => s.shiftStatus == ShiftWorkStatus.completed)
                    .toList()
                  ..sort((a, b) {
                    final aAt = a.completedAt ?? a.updatedAt;
                    final bAt = b.completedAt ?? b.updatedAt;
                    return bAt.compareTo(aAt);
                  });

                return ListView(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
                  children: [
                    _ShiftGroup(
                      title: 'Upcoming shifts & jobs',
                      shifts: upcoming,
                      emptyMessage:
                          'No upcoming shifts or jobs. Active work appears here.',
                      showLiveIndicator: true,
                    ),
                    const SizedBox(height: 24),
                    _ShiftGroup(
                      title: 'Completed history',
                      shifts: completed,
                      emptyMessage: 'No completed jobs yet.',
                      completedStyle: true,
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ShiftGroup extends StatelessWidget {
  const _ShiftGroup({
    required this.title,
    required this.shifts,
    required this.emptyMessage,
    this.showLiveIndicator = false,
    this.completedStyle = false,
  });

  final String title;
  final List<ShiftLog> shifts;
  final String emptyMessage;
  final bool showLiveIndicator;
  final bool completedStyle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title.toUpperCase(),
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: _WorkPalette.textMuted,
                  letterSpacing: 1.2,
                ),
              ),
            ),
            if (showLiveIndicator && shifts.isNotEmpty)
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: _WorkPalette.emerald,
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        if (shifts.isEmpty)
          _EmptyCard(message: emptyMessage)
        else
          ...shifts.map(
            (s) => _ShiftTile(
              shift: s,
              completedStyle: completedStyle,
            ),
          ),
      ],
    );
  }
}

class _ShiftTile extends ConsumerWidget {
  const _ShiftTile({
    required this.shift,
    required this.completedStyle,
  });

  final ShiftLog shift;
  final bool completedStyle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final jobId = shift.jobId.trim();
    final jobAsync = jobId.isNotEmpty
        ? ref.watch(jobPostingByIdProvider(jobId))
        : const AsyncValue<JobPosting?>.data(null);
    final employerAsync =
        ref.watch(employerProfileByUidProvider(shift.employerUid));

    return jobAsync.when(
      loading: () => const _ShiftTileSkeleton(),
      error: (_, _) => _ShiftTileCard(
        shift: shift,
        job: null,
        employer: employerAsync.valueOrNull,
        completedStyle: completedStyle,
        raterUid: ref.watch(authRepositoryProvider).getCurrentUser()?.uid,
      ),
      data: (job) => _ShiftTileCard(
        shift: shift,
        job: job,
        employer: employerAsync.valueOrNull,
        completedStyle: completedStyle,
        raterUid: ref.watch(authRepositoryProvider).getCurrentUser()?.uid,
      ),
    );
  }
}

class _ShiftTileCard extends StatelessWidget {
  const _ShiftTileCard({
    required this.shift,
    required this.job,
    required this.employer,
    required this.completedStyle,
    this.raterUid,
  });

  final ShiftLog shift;
  final JobPosting? job;
  final EmployerProfile? employer;
  final bool completedStyle;
  final String? raterUid;

  @override
  Widget build(BuildContext context) {
    final isCompleted = completedStyle;
    final when = shift.shiftStartAt ??
        (isCompleted ? (shift.completedAt ?? shift.updatedAt) : shift.startedAt);
    final dateLabel = DateFormat('EEEE, MMM d').format(when);
    final shortDateLabel = DateFormat('MMM d, yyyy').format(when);

    final title = _resolveTitle();
    final subtitle = _resolveSubtitle();
    final payLabel = _payLabel();
    final payCaption = _payCaption();
    final timeLabel = _timeRangeLabel();
    final shiftNotes = shift.shiftNotes.trim();
    final hasAttachment = shift.attachmentUrl?.trim().isNotEmpty == true;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isCompleted ? const Color(0xFF12161F) : _WorkPalette.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isCompleted
              ? BananiTabPalette.border.withValues(alpha: 0.6)
              : BananiTabPalette.border,
        ),
        boxShadow: isCompleted
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.25),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Opacity(
        opacity: isCompleted ? 0.9 : 1,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _StatusBadge(completed: isCompleted),
                      const SizedBox(height: 6),
                      Text(
                        title,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: isCompleted ? 14 : 16,
                          color: _WorkPalette.textPrimary,
                          height: 1.25,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 12,
                          color: _WorkPalette.textMuted,
                          height: 1.35,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      payLabel,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: isCompleted
                            ? _WorkPalette.textPrimary
                            : _WorkPalette.gold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      payCaption,
                      style: const TextStyle(
                        fontSize: 10,
                        color: _WorkPalette.textMuted,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Divider(
              height: 1,
              color: BananiTabPalette.border.withValues(
                alpha: isCompleted ? 0.35 : 0.5,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _MetaRow(
                    icon: Icons.calendar_today_rounded,
                    label: isCompleted ? shortDateLabel : dateLabel,
                  ),
                ),
                if (!isCompleted && timeLabel != null)
                  Expanded(
                    child: _MetaRow(
                      icon: Icons.schedule_rounded,
                      label: timeLabel,
                      alignEnd: true,
                    ),
                  )
                else if (isCompleted)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        shift.paymentStatus == ShiftPaymentStatus.paid
                            ? Icons.check_circle_rounded
                            : Icons.hourglass_bottom_rounded,
                        size: 14,
                        color: shift.paymentStatus == ShiftPaymentStatus.paid
                            ? _WorkPalette.emerald
                            : _WorkPalette.textMuted,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        shift.paymentStatus == ShiftPaymentStatus.paid
                            ? 'Funds Released'
                            : shift.paymentStatus == ShiftPaymentStatus.processing
                                ? 'Processing'
                                : 'Awaiting payment',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: shift.paymentStatus == ShiftPaymentStatus.paid
                              ? _WorkPalette.emerald
                              : _WorkPalette.textMuted,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
            if (shiftNotes.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                shiftNotes,
                style: const TextStyle(
                  fontSize: 13,
                  color: _WorkPalette.textPrimary,
                  height: 1.4,
                ),
              ),
            ],
            if (hasAttachment) ...[
              const SizedBox(height: 10),
              InkWell(
                onTap: () => _openAttachment(context),
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: _WorkPalette.gold.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: _WorkPalette.gold.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.attach_file_rounded,
                        size: 18,
                        color: _WorkPalette.gold,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          shift.attachmentName?.trim().isNotEmpty == true
                              ? shift.attachmentName!.trim()
                              : 'View shift document',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: _WorkPalette.textPrimary,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const Icon(
                        Icons.open_in_new_rounded,
                        size: 16,
                        color: _WorkPalette.textMuted,
                      ),
                    ],
                  ),
                ),
              ),
            ],
            if (isCompleted &&
                raterUid?.trim().isNotEmpty == true &&
                shift.employerUid.trim().isNotEmpty) ...[
              const SizedBox(height: 10),
              ShiftRatingAction(
                shift: shift,
                raterUid: raterUid!.trim(),
                rateeUid: shift.employerUid.trim(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _openAttachment(BuildContext context) async {
    final url = shift.attachmentUrl?.trim() ?? '';
    if (url.isEmpty) return;
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open attachment.')),
      );
    }
  }

  String _resolveTitle() {
    final denormalized = shift.jobTitle.trim();
    if (denormalized.isNotEmpty) return denormalized;
    final title = job?.title.trim() ?? '';
    if (title.isNotEmpty) return title;
    if (shift.jobId.isNotEmpty) return 'Job ${shift.jobId}';
    return 'Shift';
  }

  String _resolveSubtitle() {
    final company = shift.companyName.trim().isNotEmpty
        ? shift.companyName.trim()
        : (employer?.companyName.trim() ?? '');
    if (completedStyle) {
      return company.isNotEmpty ? company : 'Employer';
    }
    final location = shift.jobLocation.trim().isNotEmpty
        ? shift.jobLocation.trim()
        : (job?.location.trim().isNotEmpty == true
            ? job!.location.trim()
            : (employer?.location.trim() ?? ''));
    if (company.isNotEmpty && location.isNotEmpty) {
      return '$company • $location';
    }
    if (company.isNotEmpty) return company;
    return location.isNotEmpty ? location : 'Employer';
  }

  String _payLabel() {
    final rateLabel = shift.payRateLabel.trim();
    if (rateLabel.isNotEmpty) return rateLabel;
    final amount = shift.totalPay > 0
        ? shift.totalPay
        : (shift.hourlyRate > 0 && shift.hoursWorked > 0
            ? shift.hourlyRate * shift.hoursWorked
            : shift.hourlyRate);
    if (amount <= 0) return '—';
    return '\$${amount.toStringAsFixed(2)}';
  }

  String? _timeRangeLabel() {
    final start = shift.shiftStartAt;
    final end = shift.shiftEndAt;
    if (start != null && end != null) {
      final endAt = end.isAfter(start) ? end : end.add(const Duration(days: 1));
      return '${DateFormat.jm().format(start)} – ${DateFormat.jm().format(endAt)}';
    }
    final schedule = shift.scheduleLabel.trim();
    if (schedule.isNotEmpty) return schedule;
    final jobSchedule = job?.schedule.trim() ?? '';
    return jobSchedule.isNotEmpty ? jobSchedule : null;
  }

  String _payCaption() {
    if (shift.payRateLabel.trim().isNotEmpty) {
      return completedStyle ? 'Pay' : 'Shift pay';
    }
    if (completedStyle) {
      return shift.paymentStatus == ShiftPaymentStatus.paid ? 'Paid' : 'Total';
    }
    return 'Estimated Pay';
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.completed});

  final bool completed;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: completed
            ? _WorkPalette.textMuted.withValues(alpha: 0.2)
            : _WorkPalette.gold.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        completed ? 'COMPLETED' : 'IN PROGRESS',
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.6,
          color: completed ? _WorkPalette.textMuted : _WorkPalette.gold,
        ),
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({
    required this.icon,
    required this.label,
    this.alignEnd = false,
  });

  final IconData icon;
  final String label;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment:
          alignEnd ? MainAxisAlignment.end : MainAxisAlignment.start,
      children: [
        Icon(icon, size: 12, color: _WorkPalette.gold),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              color: _WorkPalette.textMuted,
            ),
          ),
        ),
      ],
    );
  }
}

class _ShiftTileSkeleton extends StatelessWidget {
  const _ShiftTileSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      height: 120,
      decoration: BoxDecoration(
        color: _WorkPalette.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: BananiTabPalette.border),
      ),
      child: const Center(
        child: SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: _WorkPalette.gold,
          ),
        ),
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _WorkPalette.surface.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: BananiTabPalette.border,
          style: BorderStyle.solid,
        ),
      ),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: _WorkPalette.textPrimary,
          height: 1.45,
        ),
      ),
    );
  }
}
