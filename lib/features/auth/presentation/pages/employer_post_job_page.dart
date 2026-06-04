import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/employer_ui_theme.dart';
import '../../../../core/theme/worknow_banani_palette.dart';
import '../../../../core/ui/app_tab_labels.dart';
import '../../../../core/ui/plain_tab_title.dart';
import '../../../../core/errors/user_safe_error.dart';
import '../../../../core/ui/app_async_state.dart';
import '../../../../core/ui/worknow_snackbar.dart';
import '../../../../shared/presentation/widgets/banani_app_shell.dart';
import '../../../employer_profile/presentation/providers/employer_profile_providers.dart';
import '../../../job_posting/domain/models/job_posting.dart';
import '../../../job_posting/domain/models/job_posting_status.dart';
import '../../../job_posting/data/employer_job_postings_list_cache.dart';
import '../../../job_posting/presentation/pages/job_posting_form_page.dart';
import '../../../job_posting/data/watch_employer_job_postings.dart';
import '../../../job_posting/presentation/providers/job_posting_providers.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../swipe/presentation/utils/job_posting_swipe_preview_mapper.dart';
import '../../../swipe/presentation/widgets/banani_swipe_discovery_card.dart';
import '../../../swipe/presentation/widgets/swipe_profile_detail_sheet.dart';

/// Jobs tab styling — dark base, pink outlines, white/teal on posted cards.
abstract final class _EmployerJobsPageStyle {
  static const Color teal = Color(0xFF14B8A6);
  static const Color tealLight = Color(0xFF5EEAD4);
  static const Color tealBg = Color(0xFFECFEFF);
  static const Color tealDeep = Color(0xFF0F766E);
  static const Color pinkTint = Color(0xFFFFF1F4);

  static const Color heroSurface = WorkNowBananiPalette.carbonCard;

  static Color get heroBorder =>
      EmployerUiTheme.accent.withValues(alpha: 0.55);

  static Color get heroDivider =>
      Colors.white.withValues(alpha: 0.14);

  static const LinearGradient activeHeaderGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Colors.white,
      pinkTint,
      tealBg,
    ],
    stops: [0.0, 0.52, 1.0],
  );

  static Color get activeCardBorder =>
      EmployerUiTheme.accent.withValues(alpha: 0.38);

  static Color get activeCardTealBorder => teal.withValues(alpha: 0.28);

  static Color get activeCardShadow =>
      Colors.black.withValues(alpha: 0.06);

  static Color get activeCardGlow =>
      teal.withValues(alpha: 0.07);

  static const LinearGradient activeIconGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0x1AFF416C),
      Color(0x1A14B8A6),
    ],
  );
}

class EmployerPostJobPage extends ConsumerWidget {
  const EmployerPostJobPage({super.key});

  static const String routeName = 'employer-post-job';
  static const String routePath = '/employer/post-job';

  Future<void> _refreshJobs(WidgetRef ref) async {
    final uid = ref.read(authRepositoryProvider).getCurrentUser()?.uid;
    if (uid == null) return;
    await refreshEmployerJobPostings(
      repository: ref.read(jobPostingRepositoryProvider),
      employerUid: uid,
    );
    ref.invalidate(employerJobPostingsProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final jobsAsync = ref.watch(employerJobPostingsProvider);

    final jobs = jobsAsync.valueOrNull;
    final isInitialLoad = jobs == null && jobsAsync.isLoading;

    if (jobsAsync.hasError && jobs == null) {
      return Scaffold(
        backgroundColor: BananiTabPalette.background,
        body: AppErrorState(
          message: userSafeErrorMessage(
            fallbackMessage: 'Unable to load jobs right now.',
            context: 'employer_post_job_load',
            error: jobsAsync.error!,
            stackTrace: jobsAsync.stackTrace,
          ),
          onRetry: () => ref.invalidate(employerJobPostingsProvider),
        ),
      );
    }

    return Scaffold(
      backgroundColor: BananiTabPalette.background,
      body: isInitialLoad
          ? const Center(child: CircularProgressIndicator())
          : _JobsBody(
              jobs: jobs ?? const <JobPosting>[],
              isRefreshing: jobsAsync.isLoading,
              onRefresh: () => _refreshJobs(ref),
            ),
    );
  }
}

// ─── Main Body ────────────────────────────────────────────────────────────────

class _JobsBody extends StatelessWidget {
  const _JobsBody({
    required this.jobs,
    this.isRefreshing = false,
    required this.onRefresh,
  });

  final List<JobPosting> jobs;
  final bool isRefreshing;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final sortedJobs = List<JobPosting>.from(jobs)
      ..sort((a, b) {
        final statusOrder = a.status.isLive == b.status.isLive
            ? 0
            : (a.status.isLive ? -1 : 1);
        if (statusOrder != 0) return statusOrder;
        return b.updatedAt.compareTo(a.updatedAt);
      });
    final activeCount = jobs.where((j) => j.status.isLive).length;
    final archivedCount = jobs.length - activeCount;

    return RefreshIndicator(
      onRefresh: onRefresh,
      color: EmployerUiTheme.accent,
      child: CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      slivers: [
        _HeaderSliver(
          totalJobs: jobs.length,
          activeCount: activeCount,
          archivedCount: archivedCount,
        ),
        if (isRefreshing)
          const SliverToBoxAdapter(
            child: LinearProgressIndicator(minHeight: 2),
          ),
        if (jobs.isEmpty)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: _EmptyJobsState(),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, i) => Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: _JobCard(job: sortedJobs[i]),
                ),
                childCount: sortedJobs.length,
              ),
            ),
          ),
      ],
    ),
    );
  }
}

// ─── Header Sliver ────────────────────────────────────────────────────────────

class _HeaderSliver extends StatelessWidget {
  const _HeaderSliver({
    required this.totalJobs,
    required this.activeCount,
    required this.archivedCount,
  });

  final int totalJobs;
  final int activeCount;
  final int archivedCount;

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                PlainTabTitle.display(AppTabLabels.employerMyJobs),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
                decoration: BoxDecoration(
                  color: _EmployerJobsPageStyle.heroSurface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _EmployerJobsPageStyle.heroBorder,
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.35),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                      spreadRadius: -6,
                    ),
                  ],
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final stackPostButton = constraints.maxWidth < 520;
                    final postJobButton = _PostJobHeaderButton(
                      onTap: () => context.go(JobPostingFormPage.routePath),
                    );
                    final statsRow = Row(
                      children: [
                        Expanded(
                          child: _StatChip(
                            icon: Icons.work_rounded,
                            label: 'Total',
                            value: '$totalJobs',
                            color: Colors.white,
                          ),
                        ),
                        _VerticalDivider(),
                        Expanded(
                          child: _StatChip(
                            icon: Icons.check_circle_rounded,
                            label: 'Active',
                            value: '$activeCount',
                            color: _EmployerJobsPageStyle.tealLight,
                          ),
                        ),
                        _VerticalDivider(),
                        Expanded(
                          child: _StatChip(
                            icon: Icons.archive_rounded,
                            label: 'Closed',
                            value: '$archivedCount',
                            color: WorkNowBananiPalette.mutedForeground,
                          ),
                        ),
                        if (!stackPostButton) ...[
                          const SizedBox(width: 12),
                          postJobButton,
                        ],
                      ],
                    );

                    if (stackPostButton) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          statsRow,
                          const SizedBox(height: 12),
                          Align(
                            alignment: Alignment.center,
                            child: postJobButton,
                          ),
                        ],
                      );
                    }

                    return statsRow;
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 16),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: color,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: WorkNowBananiPalette.mutedForeground.withValues(alpha: 0.95),
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _PostJobHeaderButton extends StatelessWidget {
  const _PostJobHeaderButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: EmployerUiTheme.accent,
            width: 1.5,
          ),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.add_rounded, color: EmployerUiTheme.accent, size: 18),
            SizedBox(width: 5),
            Text(
              'Post a Job',
              style: TextStyle(
                color: EmployerUiTheme.accent,
                fontWeight: FontWeight.w800,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VerticalDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 36,
      color: _EmployerJobsPageStyle.heroDivider,
    );
  }
}

// ─── Job Card ─────────────────────────────────────────────────────────────────

class _JobCard extends ConsumerStatefulWidget {
  const _JobCard({required this.job});
  final JobPosting job;

  @override
  ConsumerState<_JobCard> createState() => _JobCardState();
}

class _JobCardState extends ConsumerState<_JobCard>
    with SingleTickerProviderStateMixin {
  bool _isTogglingStatus = false;
  bool _isDeleting = false;
  late AnimationController _pressController;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _pressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
    );
    _scaleAnim = Tween<double>(
      begin: 1.0,
      end: 0.97,
    ).animate(CurvedAnimation(parent: _pressController, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _pressController.dispose();
    super.dispose();
  }

  Future<void> _toggleStatus() async {
    setState(() => _isTogglingStatus = true);
    try {
      final newStatus = widget.job.status.isLive
          ? JobPostingStatus.archived
          : JobPostingStatus.active;
      await ref
          .read(jobPostingRepositoryProvider)
          .updateStatus(jobId: widget.job.id, status: newStatus);
      final uid = ref.read(authRepositoryProvider).getCurrentUser()?.uid;
      if (uid != null) {
        EmployerJobPostingsListCache.instance.patchJobStatus(
          uid,
          widget.job.id,
          newStatus,
        );
        ref.invalidate(employerJobPostingsProvider);
      }
      if (!mounted) return;
      context.showWorkNowSnackBar(
        newStatus.isLive
            ? 'Job is now active and visible to workers'
            : 'Job closed — still listed here; open again anytime',
        variant: newStatus.isLive
            ? WorkNowSnackBarVariant.success
            : WorkNowSnackBarVariant.info,
      );
    } catch (e, stackTrace) {
      if (!mounted) return;
      userSafeErrorMessage(
        fallbackMessage: 'Could not update status right now.',
        context: 'employer_job_toggle_status',
        error: e,
        stackTrace: stackTrace,
      );
      context.showWorkNowSnackBar(
        'Could not update status right now.',
        variant: WorkNowSnackBarVariant.error,
      );
    } finally {
      if (mounted) setState(() => _isTogglingStatus = false);
    }
  }

  Future<void> _deleteJob() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Delete Job?',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        content: Text(
          'Are you sure you want to delete "${widget.job.title}"? This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFFEF4444),
            ),
            child: const Text(
              'Delete',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;
    setState(() => _isDeleting = true);
    try {
      await ref.read(jobPostingRepositoryProvider).delete(widget.job.id);
      final uid = ref.read(authRepositoryProvider).getCurrentUser()?.uid;
      if (uid != null) {
        EmployerJobPostingsListCache.instance.clearForEmployer(uid);
        ref.invalidate(employerJobPostingsProvider);
      }
      if (!mounted) return;
      context.showWorkNowSnackBar(
        'Job deleted',
        variant: WorkNowSnackBarVariant.success,
      );
    } catch (e, stackTrace) {
      if (!mounted) return;
      userSafeErrorMessage(
        fallbackMessage: 'Could not delete job right now.',
        context: 'employer_job_delete',
        error: e,
        stackTrace: stackTrace,
      );
      context.showWorkNowSnackBar(
        'Could not delete right now.',
        variant: WorkNowSnackBarVariant.error,
      );
    } finally {
      if (mounted) setState(() => _isDeleting = false);
    }
  }

  void _showPreview() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _JobPreviewSheet(job: widget.job),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isActive = widget.job.status.isLive;
    final engagementAsync = ref.watch(jobEngagementInfoProvider(widget.job.id));

    return ScaleTransition(
      scale: _scaleAnim,
      child: GestureDetector(
        onTapDown: (_) => _pressController.forward(),
        onTapUp: (_) => _pressController.reverse(),
        onTapCancel: () => _pressController.reverse(),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: isActive
                    ? _EmployerJobsPageStyle.activeCardGlow
                    : Colors.black.withValues(alpha: 0.04),
                blurRadius: 18,
                offset: const Offset(0, 4),
              ),
              if (isActive)
                BoxShadow(
                  color: _EmployerJobsPageStyle.activeCardShadow,
                  blurRadius: 12,
                  offset: const Offset(0, 2),
                ),
            ],
            border: Border.all(
              color: isActive
                  ? _EmployerJobsPageStyle.activeCardBorder
                  : EmployerUiTheme.accent.withValues(alpha: 0.16),
              width: isActive ? 1.5 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Card Header ──────────────────────────────────────────
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: isActive
                      ? _EmployerJobsPageStyle.activeHeaderGradient
                      : null,
                  color: isActive ? null : const Color(0xFFF8FAFC),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(20),
                  ),
                  border: isActive
                      ? Border(
                          bottom: BorderSide(
                            color: _EmployerJobsPageStyle.activeCardTealBorder,
                          ),
                        )
                      : null,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Icon
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        gradient: isActive
                            ? _EmployerJobsPageStyle.activeIconGradient
                            : null,
                        color: isActive
                            ? null
                            : const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(13),
                        border: Border.all(
                          color: isActive
                              ? EmployerUiTheme.accent.withValues(alpha: 0.28)
                              : const Color(0xFFE2E8F0),
                        ),
                      ),
                      child: Icon(
                        Icons.work_rounded,
                        color: isActive
                            ? _EmployerJobsPageStyle.teal
                            : EmployerUiTheme.accent,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Title + role
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.job.title,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF1E293B),
                              letterSpacing: -0.3,
                            ),
                            softWrap: true,
                          ),
                          if (widget.job.role.isNotEmpty)
                            Text(
                              widget.job.role,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF94A3B8),
                              ),
                            ),
                        ],
                      ),
                    ),
                    // Status badge
                    Flexible(
                      child: Align(
                        alignment: Alignment.topRight,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: isActive
                                ? _EmployerJobsPageStyle.tealBg
                                : const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isActive
                                  ? _EmployerJobsPageStyle.teal.withValues(
                                      alpha: 0.35,
                                    )
                                  : const Color(0xFFE2E8F0),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: isActive
                                      ? _EmployerJobsPageStyle.teal
                                      : const Color(0xFF94A3B8),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 5),
                              Text(
                                widget.job.status.employerLabel,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: isActive
                                      ? _EmployerJobsPageStyle.tealDeep
                                      : const Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // ── Pay, Schedule, Location ──────────────────────────────
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _DetailRow(
                      icon: Icons.attach_money_rounded,
                      iconColor: _EmployerJobsPageStyle.teal,
                      iconBg: _EmployerJobsPageStyle.tealBg,
                      label: 'Pay',
                      value: widget.job.pay,
                      isHighlight: true,
                      highlightColor: _EmployerJobsPageStyle.tealDeep,
                    ),
                    const SizedBox(height: 10),
                    _DetailRow(
                      icon: Icons.schedule_rounded,
                      iconColor: EmployerUiTheme.accent,
                      iconBg: _EmployerJobsPageStyle.pinkTint,
                      label: 'Schedule',
                      value: widget.job.schedule,
                    ),
                    const SizedBox(height: 10),
                    _DetailRow(
                      icon: Icons.location_on_rounded,
                      iconColor: _EmployerJobsPageStyle.teal,
                      iconBg: _EmployerJobsPageStyle.tealBg,
                      label: 'Location',
                      value: widget.job.location,
                    ),
                    const SizedBox(height: 10),
                    _DetailRow(
                      icon: Icons.psychology_alt_rounded,
                      iconColor: EmployerUiTheme.accentMuted,
                      iconBg: _EmployerJobsPageStyle.pinkTint,
                      label: 'Skills',
                      value: widget.job.requiredSkills,
                    ),
                    if (widget.job.description.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      const Divider(height: 1, color: Color(0xFFF1F5F9)),
                      const SizedBox(height: 12),
                      Text(
                        widget.job.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF64748B),
                          height: 1.4,
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              // ── Action Row ───────────────────────────────────────────
              Container(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 14),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    _ActionButton(
                      icon: Icons.visibility_rounded,
                      label: 'Preview',
                      color: _EmployerJobsPageStyle.tealDeep,
                      bg: _EmployerJobsPageStyle.tealBg,
                      onTap: _showPreview,
                    ),
                    _ActionButton(
                      icon: Icons.edit_rounded,
                      label: 'Edit',
                      color: EmployerUiTheme.accent,
                      bg: _EmployerJobsPageStyle.pinkTint,
                      onTap: () =>
                          context.go('/employer/jobs/form/${widget.job.id}'),
                    ),
                    _ActionButton(
                      icon: isActive
                          ? Icons.pause_circle_rounded
                          : Icons.play_circle_rounded,
                      label: isActive ? 'Close' : 'Open',
                      color: isActive
                          ? const Color(0xFFF59E0B)
                          : _EmployerJobsPageStyle.tealDeep,
                      bg: isActive
                          ? const Color(0xFFFEF3C7)
                          : _EmployerJobsPageStyle.tealBg,
                      isLoading: _isTogglingStatus,
                      onTap: _isTogglingStatus ? null : _toggleStatus,
                    ),
                    GestureDetector(
                      onTap: _isDeleting ? null : _deleteJob,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF2F2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: _isDeleting
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Color(0xFFEF4444),
                                ),
                              )
                            : const Icon(
                                Icons.delete_rounded,
                                color: Color(0xFFEF4444),
                                size: 18,
                              ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
                child: engagementAsync.when(
                  loading: () => const SizedBox.shrink(),
                  error: (_, _) => const SizedBox.shrink(),
                  data: (engagement) => Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _EngagementChip(
                        icon: Icons.favorite_rounded,
                        color: EmployerUiTheme.accent,
                        label: '${engagement.likesCount} likes',
                      ),
                      _EngagementChip(
                        icon: Icons.handshake_rounded,
                        color: _EmployerJobsPageStyle.teal,
                        label: '${engagement.matchesCount} matches',
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Detail Row ───────────────────────────────────────────────────────────────

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.label,
    required this.value,
    this.isHighlight = false,
    this.highlightColor,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String label;
  final String value;
  final bool isHighlight;
  final Color? highlightColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: iconBg,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: iconColor, size: 14),
        ),
        const SizedBox(width: 10),
        Text(
          '$label: ',
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color(0xFF64748B),
          ),
        ),
        Expanded(
          child: Text(
            value.isEmpty ? '—' : value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: isHighlight ? FontWeight.w800 : FontWeight.w500,
              color: isHighlight
                  ? (highlightColor ?? _EmployerJobsPageStyle.tealDeep)
                  : const Color(0xFF1E293B),
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

// ─── Action Button ────────────────────────────────────────────────────────────

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.bg,
    this.onTap,
    this.isLoading = false,
  });

  final IconData icon;
  final String label;
  final Color color;
  final Color bg;
  final VoidCallback? onTap;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(10),
        ),
        child: isLoading
            ? SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(strokeWidth: 2, color: color),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, color: color, size: 14),
                  const SizedBox(width: 4),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: color,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _EngagementChip extends StatelessWidget {
  const _EngagementChip({
    required this.icon,
    required this.color,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.24)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 13),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Empty State ──────────────────────────────────────────────────────────────

class _EmptyJobsState extends StatelessWidget {
  const _EmptyJobsState();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: _EmployerJobsPageStyle.heroSurface,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: _EmployerJobsPageStyle.heroBorder,
                width: 1.5,
              ),
            ),
            child: Icon(
              Icons.work_outline_rounded,
              color: EmployerUiTheme.accent.withValues(alpha: 0.9),
              size: 48,
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'No jobs posted yet',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: -0.3,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Job Preview Sheet ────────────────────────────────────────────────────────

class _JobPreviewSheet extends StatelessWidget {
  const _JobPreviewSheet({required this.job});
  final JobPosting job;

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (_, controller) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: ListView(
          controller: controller,
          padding: EdgeInsets.zero,
          children: [
            // Handle
            Center(
              child: Padding(
                padding: const EdgeInsets.only(top: 12, bottom: 8),
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE2E8F0),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ),
            // Header label
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 12, 16),
              child: Row(
                children: [
                  const Icon(
                    Icons.visibility_rounded,
                    color: EmployerUiTheme.accent,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Worker Preview',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                        Text(
                          'How workers see this job',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF94A3B8),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    tooltip: 'Close',
                    icon: const Icon(Icons.close_rounded),
                    style: IconButton.styleFrom(
                      backgroundColor: const Color(0xFFF1F5F9),
                      foregroundColor: const Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),
            // Same Banani swipe card workers see in discover
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _WorkerJobSwipePreviewCard(job: job),
            ),
            const SizedBox(height: 16),
            // Note
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F3FF),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: EmployerUiTheme.accent.withValues(alpha: 0.2),
                  ),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      color: EmployerUiTheme.accent,
                      size: 16,
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Workers swipe right to express interest. A match happens when both sides swipe right.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF5B21B6),
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

/// Live worker-discover card preview (same widget + action dock as swipe feed).
class _WorkerJobSwipePreviewCard extends ConsumerStatefulWidget {
  const _WorkerJobSwipePreviewCard({required this.job});

  final JobPosting job;

  @override
  ConsumerState<_WorkerJobSwipePreviewCard> createState() =>
      _WorkerJobSwipePreviewCardState();
}

class _WorkerJobSwipePreviewCardState
    extends ConsumerState<_WorkerJobSwipePreviewCard> {
  bool _saved = false;

  void _openDetail() {
    final profile =
        ref.read(employerProfileByCurrentUserProvider).valueOrNull;
    final item = JobPostingSwipePreviewMapper.toCardItem(
      job: widget.job,
      companyName: profile?.companyName,
      companyLogoUrl: profile?.logoUrl,
    );
    SwipeProfileDetailSheet.show(
      context,
      item: item,
      isEmployerFlow: false,
    );
  }

  void _previewOnly(String message) {
    context.showWorkNowSnackBar(
      message,
      variant: WorkNowSnackBarVariant.info,
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile =
        ref.watch(employerProfileByCurrentUserProvider).valueOrNull;
    final item = JobPostingSwipePreviewMapper.toCardItem(
      job: widget.job,
      companyName: profile?.companyName,
      companyLogoUrl: profile?.logoUrl,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = (width * 1.28).clamp(400.0, 540.0);

        return SizedBox(
          height: height,
          child: BananiSwipeDiscoveryCard(
            item: item,
            isEmployerFlow: false,
            enabled: true,
            isSaved: _saved,
            onPass: () => _previewOnly(
              'Preview only — workers pass with the red X or a left swipe.',
            ),
            onLike: () => _previewOnly(
              'Preview only — workers like with the gold heart or a right swipe.',
            ),
            onRewind: () => _previewOnly(
              'Preview only — workers can undo their last swipe from the deck.',
            ),
            onBoost: _openDetail,
            onInfoPress: _openDetail,
            onSave: () {
              setState(() => _saved = !_saved);
              _previewOnly(
                _saved
                    ? 'Preview — saved jobs appear in the worker’s saved list.'
                    : 'Preview — removed from saved (worker view).',
              );
            },
          ),
        );
      },
    );
  }
}
