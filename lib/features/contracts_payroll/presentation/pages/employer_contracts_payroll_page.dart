import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/ui/banani_responsive.dart';
import '../../../../core/errors/user_safe_error.dart';
import '../../../../core/theme/worknow_banani_palette.dart';
import '../../../../core/ui/app_tab_labels.dart';
import '../../../../core/ui/plain_tab_title.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../chat/presentation/providers/chat_providers.dart';
import '../../../job_posting/domain/models/job_posting.dart';
import '../../../job_posting/presentation/providers/job_posting_providers.dart';
import '../../../ratings/presentation/widgets/shift_rating_action.dart';
import '../../domain/models/shift_log.dart';
import '../providers/contracts_payroll_providers.dart';
import '../../../../shared/presentation/widgets/banani_app_shell.dart';
import '../widgets/employer_create_contract_sheet.dart';

class _ShiftsPalette {
  static const Color bg = BananiTabPalette.background;
  static const Color surface = BananiTabPalette.surface;
  static const Color gold = BananiTabPalette.primary;
  static const Color emerald = WorkNowBananiPalette.success;
  static const Color textPrimary = BananiTabPalette.textPrimary;
  static const Color textMuted = BananiTabPalette.textMuted;
}

class EmployerContractsPayrollPage extends ConsumerWidget {
  const EmployerContractsPayrollPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(employerContractsProvider);
    final shiftsAsync = ref.watch(employerShiftLogsProvider);
    final auth = ref.watch(authRepositoryProvider).getCurrentUser();
    final top = MediaQuery.paddingOf(context).top;

    if (auth == null) {
      return const Scaffold(
        backgroundColor: _ShiftsPalette.bg,
        body: Center(
          child: Text(
            'Sign in to manage shifts.',
            style: TextStyle(color: _ShiftsPalette.textMuted),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: _ShiftsPalette.bg,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: EdgeInsets.fromLTRB(20, top + 16, 20, 16),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: BananiTabPalette.border)),
            ),
            child: Text(
              PlainTabTitle.display(AppTabLabels.employerShiftsTitle),
              style: TextStyle(
                fontSize: BananiBreakpoints.tabTitleFontSize(context),
                fontWeight: FontWeight.w800,
                color: _ShiftsPalette.textPrimary,
                letterSpacing: -0.4,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: _SendShiftActionCard(
              onPressed: () => showEmployerSendShiftSheet(
                context: context,
                ref: ref,
                employerUid: auth.uid,
              ),
            ),
          ),
          Expanded(
            child: shiftsAsync.when(
              loading: () => const Center(
                child: CircularProgressIndicator(color: _ShiftsPalette.gold),
              ),
              error: (e, stackTrace) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    userSafeErrorMessage(
                      fallbackMessage: 'Could not load shifts right now.',
                      context: 'employer_shift_logs_load',
                      error: e,
                      stackTrace: stackTrace,
                    ),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: _ShiftsPalette.textMuted),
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
                      title: 'Upcoming shifts',
                      shifts: upcoming,
                      emptyMessage:
                          'No upcoming shifts. Send a shift to a matched worker above.',
                      showLiveIndicator: true,
                    ),
                    const SizedBox(height: 24),
                    _ShiftGroup(
                      title: 'Completed history',
                      shifts: completed,
                      emptyMessage: 'No completed shifts yet.',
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

class _SendShiftActionCard extends StatelessWidget {
  const _SendShiftActionCard({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: _ShiftsPalette.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: BananiTabPalette.border),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: _ShiftsPalette.gold.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.add_rounded,
                  color: _ShiftsPalette.gold,
                  size: 26,
                ),
              ),
              const SizedBox(width: 14),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Send shift to worker',
                      style: TextStyle(
                        color: _ShiftsPalette.textPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Log a shift for a matched worker',
                      style: TextStyle(
                        color: _ShiftsPalette.textMuted,
                        fontSize: 12,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: _ShiftsPalette.textMuted.withValues(alpha: 0.7),
              ),
            ],
          ),
        ),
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
                  color: _ShiftsPalette.textMuted,
                  letterSpacing: 1.2,
                ),
              ),
            ),
            if (showLiveIndicator && shifts.isNotEmpty)
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: _ShiftsPalette.emerald,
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
            (s) => _EmployerShiftTile(
              shift: s,
              completedStyle: completedStyle,
            ),
          ),
      ],
    );
  }
}

class _EmployerShiftTile extends ConsumerWidget {
  const _EmployerShiftTile({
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

    return jobAsync.when(
      loading: () => const _ShiftTileSkeleton(),
      error: (_, _) => _EmployerShiftTileCard(
        shift: shift,
        job: null,
        completedStyle: completedStyle,
        employerUid: ref.watch(authRepositoryProvider).getCurrentUser()?.uid,
      ),
      data: (job) => _EmployerShiftTileCard(
        shift: shift,
        job: job,
        completedStyle: completedStyle,
        employerUid: ref.watch(authRepositoryProvider).getCurrentUser()?.uid,
      ),
    );
  }
}

class _EmployerShiftTileCard extends ConsumerWidget {
  const _EmployerShiftTileCard({
    required this.shift,
    required this.job,
    required this.completedStyle,
    required this.employerUid,
  });

  final ShiftLog shift;
  final JobPosting? job;
  final bool completedStyle;
  final String? employerUid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isCompleted = completedStyle;
    final when = shift.shiftStartAt ??
        (isCompleted ? (shift.completedAt ?? shift.updatedAt) : shift.startedAt);
    final dateLabel = DateFormat('EEEE, MMM d').format(when);
    final shortDateLabel = DateFormat('MMM d, yyyy').format(when);
    final title = _resolveTitle();
    final subtitle = _resolveSubtitle(ref);
    final payLabel = _payLabel();
    final payCaption = _payCaption();
    final timeLabel = _timeRangeLabel();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isCompleted ? const Color(0xFF12161F) : _ShiftsPalette.surface,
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
                          color: _ShiftsPalette.textPrimary,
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
                          color: _ShiftsPalette.textMuted,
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
                            ? _ShiftsPalette.textPrimary
                            : _ShiftsPalette.gold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      payCaption,
                      style: const TextStyle(
                        fontSize: 10,
                        color: _ShiftsPalette.textMuted,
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
                            ? _ShiftsPalette.emerald
                            : _ShiftsPalette.textMuted,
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
                              ? _ShiftsPalette.emerald
                              : _ShiftsPalette.textMuted,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
            if (isCompleted &&
                employerUid?.trim().isNotEmpty == true &&
                shift.workerUid.trim().isNotEmpty) ...[
              const SizedBox(height: 10),
              ShiftRatingAction(
                shift: shift,
                raterUid: employerUid!.trim(),
                rateeUid: shift.workerUid.trim(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _payLabel() {
    final rateLabel = shift.payRateLabel.trim();
    if (rateLabel.isNotEmpty) return rateLabel;
    final amount = shift.totalPay > 0
        ? shift.totalPay
        : (shift.hourlyRate > 0 && shift.hoursWorked > 0
            ? shift.hourlyRate * shift.hoursWorked
            : shift.hourlyRate);
    if (amount <= 0) {
      return shift.hoursWorked > 0
          ? '${shift.hoursWorked.toStringAsFixed(1)} hrs'
          : '—';
    }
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
    if (shift.hoursWorked > 0 && shift.payRateLabel.trim().isEmpty) {
      return '${shift.hoursWorked.toStringAsFixed(1)} hrs';
    }
    if (completedStyle) {
      return shift.paymentStatus == ShiftPaymentStatus.paid ? 'Paid' : 'Total';
    }
    return 'Estimated Pay';
  }

  String _resolveTitle() {
    final title = job?.title.trim() ?? '';
    if (title.isNotEmpty) return title;
    if (shift.jobId.isNotEmpty) return 'Job ${shift.jobId}';
    return 'Shift';
  }

  String _resolveSubtitle(WidgetRef ref) {
    final workerUid = shift.workerUid.trim();
    if (workerUid.isEmpty) return 'Matched worker';
    final name = ref
            .watch(
              chatParticipantDisplayNameProvider((
                participantUid: workerUid,
                workerUid: workerUid,
                employerUid: employerUid,
              )),
            )
            .valueOrNull ??
        '';
    if (name.trim().isNotEmpty) {
      return name.trim();
    }
    return 'Matched worker';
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
            ? _ShiftsPalette.textMuted.withValues(alpha: 0.2)
            : _ShiftsPalette.emerald.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        completed ? 'COMPLETED' : 'IN PROGRESS',
        style: TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.6,
          color: completed ? _ShiftsPalette.textMuted : _ShiftsPalette.emerald,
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
      mainAxisAlignment:
          alignEnd ? MainAxisAlignment.end : MainAxisAlignment.start,
      children: [
        Icon(icon, size: 14, color: _ShiftsPalette.textMuted),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            label,
            textAlign: alignEnd ? TextAlign.end : TextAlign.start,
            style: const TextStyle(
              fontSize: 12,
              color: _ShiftsPalette.textMuted,
              fontWeight: FontWeight.w500,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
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
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      decoration: BoxDecoration(
        color: _ShiftsPalette.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: BananiTabPalette.border),
      ),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: _ShiftsPalette.textMuted,
          fontSize: 13,
          height: 1.4,
        ),
      ),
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
        color: _ShiftsPalette.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: BananiTabPalette.border),
      ),
    );
  }
}
