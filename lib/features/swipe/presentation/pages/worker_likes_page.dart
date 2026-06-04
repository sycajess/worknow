import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/user_safe_error.dart';
import '../../../employer_profile/presentation/providers/employer_profile_providers.dart';
import '../../../job_posting/domain/models/job_posting.dart';
import '../../../job_posting/presentation/providers/job_posting_providers.dart';
import '../../../auth/presentation/providers/worker_nav_badge_providers.dart';
import '../../domain/models/worker_swipe_like_entry.dart';
import '../providers/worker_likes_providers.dart';

import '../../../../shared/presentation/widgets/banani_app_shell.dart';
import '../../../../shared/presentation/widgets/banani_swipe_hire_theme.dart';
import '../../../../core/ui/app_tab_labels.dart';
import '../../../../shared/presentation/widgets/banani_tab_headers.dart';

/// Worker **Likes** tab — jobs they liked and employers who liked them.
class WorkerLikesPage extends ConsumerStatefulWidget {
  const WorkerLikesPage({super.key});

  @override
  ConsumerState<WorkerLikesPage> createState() => _WorkerLikesPageState();
}

class _WorkerLikesPageState extends ConsumerState<WorkerLikesPage> {
  int _segmentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _markIncomingSeenIfNeeded());
  }

  void _markIncomingSeenIfNeeded() {
    if (!mounted || _segmentIndex != 0) return;
    markWorkerIncomingLikesSeen(ref);
  }

  String? _incomingSectionLabel(AsyncValue<List<WorkerSwipeLikeEntry>> async) {
    final entries = async.valueOrNull;
    if (entries == null || entries.isEmpty) return null;
    return 'Liked you (${entries.length})';
  }

  @override
  Widget build(BuildContext context) {
    final outgoingAsync = ref.watch(workerOutgoingLikesProvider);
    final incomingAsync = ref.watch(workerIncomingLikesProvider);

    return Scaffold(
      backgroundColor: BananiTabPalette.background,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const BananiSimpleTabHeader(title: AppTabLabels.workerMatchesTitle),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: _LikesSegmentBar(
              selectedIndex: _segmentIndex,
              onSelected: (index) {
                setState(() => _segmentIndex = index);
                if (index == 0) {
                  WidgetsBinding.instance.addPostFrameCallback(
                    (_) => _markIncomingSeenIfNeeded(),
                  );
                }
              },
            ),
          ),
          Expanded(
            child: _segmentIndex == 0
                ? _LikesListBody(
                    asyncEntries: incomingAsync,
                    sectionLabel: _incomingSectionLabel(incomingAsync),
                    emptyTitle: 'No one has liked you yet',
                    emptyBody:
                        'When an employer swipes right on you for a job, they appear here.',
                    showEmployerLead: true,
                    employerUidFor: (e) => e.employerUid,
                  )
                : _LikesListBody(
                    asyncEntries: outgoingAsync,
                    emptyTitle: 'No likes yet',
                    emptyBody:
                        'Jobs you swipe right on in Discover will show up here.',
                    showEmployerLead: false,
                    employerUidFor: (e) => e.employerUid,
                  ),
          ),
        ],
      ),
    );
  }
}

class _LikesSegmentBar extends StatelessWidget {
  const _LikesSegmentBar({
    required this.selectedIndex,
    required this.onSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  static const _labels = ['Liked You', 'You Liked'];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: BananiTabPalette.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: BananiSwipeHireTheme.border.withValues(alpha: 0.5),
        ),
      ),
      child: Row(
        children: List.generate(_labels.length, (index) {
          final selected = index == selectedIndex;
          return Expanded(
            child: GestureDetector(
              onTap: () => onSelected(index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: selected
                      ? BananiSwipeHireTheme.gold
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: Text(
                  _labels[index],
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                    color: selected
                        ? BananiSwipeHireTheme.goldForeground
                        : BananiSwipeHireTheme.mutedForeground,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _LikesListBody extends StatelessWidget {
  const _LikesListBody({
    required this.asyncEntries,
    required this.emptyTitle,
    required this.emptyBody,
    required this.showEmployerLead,
    required this.employerUidFor,
    this.sectionLabel,
  });

  final AsyncValue<List<WorkerSwipeLikeEntry>> asyncEntries;
  final String emptyTitle;
  final String emptyBody;
  final bool showEmployerLead;
  final String Function(WorkerSwipeLikeEntry) employerUidFor;
  final String? sectionLabel;

  @override
  Widget build(BuildContext context) {
    return asyncEntries.when(
      loading: () => const Center(
        child: CircularProgressIndicator(color: BananiSwipeHireTheme.gold),
      ),
      error: (error, stack) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            userSafeErrorMessage(
              fallbackMessage: 'Could not load likes right now.',
              context: 'worker_likes_load',
              error: error,
              stackTrace: stack,
            ),
            textAlign: TextAlign.center,
            style: const TextStyle(color: BananiTabPalette.textMuted),
          ),
        ),
      ),
      data: (entries) {
        if (entries.isEmpty) {
          return _LikesEmptyState(title: emptyTitle, body: emptyBody);
        }
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          itemCount: entries.length + (sectionLabel != null ? 1 : 0),
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            if (sectionLabel != null && index == 0) {
              return Row(
                children: [
                  Expanded(
                    child: Text(
                      sectionLabel!.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: BananiTabPalette.textMuted,
                        letterSpacing: 1.1,
                      ),
                    ),
                  ),
                ],
              );
            }
            final entryIndex = sectionLabel != null ? index - 1 : index;
            final entry = entries[entryIndex];
            return _LikeJobTile(
              key: ValueKey('${entry.jobId}_${entry.employerUid}'),
              entry: entry,
              employerUid: employerUidFor(entry),
              showEmployerLead: showEmployerLead,
            );
          },
        );
      },
    );
  }
}

class _LikesEmptyState extends StatelessWidget {
  const _LikesEmptyState({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: BananiTabPalette.textMuted.withValues(alpha: 0.25),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.favorite_border_rounded,
                size: 20,
                color: BananiTabPalette.textMuted.withValues(alpha: 0.8),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: BananiTabPalette.textPrimary,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              body,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: BananiTabPalette.textMuted,
                fontSize: 11,
                height: 1.45,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LikeJobTile extends ConsumerWidget {
  const _LikeJobTile({
    super.key,
    required this.entry,
    required this.employerUid,
    required this.showEmployerLead,
  });

  final WorkerSwipeLikeEntry entry;
  final String employerUid;
  final bool showEmployerLead;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final jobAsync = ref.watch(jobPostingByIdProvider(entry.jobId));
    final employerAsync = ref.watch(employerProfileByUidProvider(employerUid));

    final companyName = employerAsync.valueOrNull?.companyName.trim() ?? '';
    final logoUrl = employerAsync.valueOrNull?.logoUrl;

    return jobAsync.when(
      loading: () => const _LikeJobTileSkeleton(),
      error: (_, _) => _LikeJobTileCard(
        companyName: companyName.isNotEmpty ? companyName : 'Employer',
        roleTitle: 'Job unavailable',
        metaLine: '',
        payLine: '',
        imageUrl: logoUrl,
      ),
      data: (job) {
        final roleTitle = job?.title.trim().isNotEmpty == true
            ? job!.title
            : 'Job posting';
        final company =
            companyName.isNotEmpty ? companyName : 'Employer';
        final pay = job?.pay.trim() ?? '';
        return _LikeJobTileCard(
          companyName: showEmployerLead ? company : roleTitle,
          roleTitle: showEmployerLead ? roleTitle : _jobSubtitle(job),
          metaLine: showEmployerLead ? _metaLine(job) : company,
          payLine: pay.isNotEmpty ? pay : '',
          imageUrl: job?.imageUrl ?? logoUrl,
        );
      },
    );
  }

  String _jobSubtitle(JobPosting? job) {
    if (job == null) return '';
    final parts = <String>[
      if (job.role.trim().isNotEmpty) job.role,
      if (job.location.trim().isNotEmpty) job.location,
    ];
    return parts.join(' · ');
  }

  String _metaLine(JobPosting? job) {
    if (job == null) return '';
    final parts = <String>[];
    if (job.location.trim().isNotEmpty) parts.add(job.location);
    return parts.join(' · ');
  }
}

class _LikeJobTileCard extends StatelessWidget {
  const _LikeJobTileCard({
    required this.companyName,
    required this.roleTitle,
    required this.metaLine,
    required this.payLine,
    this.imageUrl,
  });

  final String companyName;
  final String roleTitle;
  final String metaLine;
  final String payLine;
  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: BananiTabPalette.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: BananiSwipeHireTheme.border.withValues(alpha: 0.6),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          _LikeAvatar(imageUrl: imageUrl),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  companyName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: BananiTabPalette.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  roleTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: BananiSwipeHireTheme.gold,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
                if (metaLine.isNotEmpty || payLine.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      if (metaLine.isNotEmpty) ...[
                        const Icon(
                          Icons.place_outlined,
                          size: 10,
                          color: BananiTabPalette.textMuted,
                        ),
                        const SizedBox(width: 2),
                        Flexible(
                          child: Text(
                            metaLine,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              color: BananiTabPalette.textMuted,
                            ),
                          ),
                        ),
                      ],
                      if (metaLine.isNotEmpty && payLine.isNotEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 6),
                          child: Text(
                            '•',
                            style: TextStyle(
                              fontSize: 11,
                              color: BananiTabPalette.textMuted,
                            ),
                          ),
                        ),
                      if (payLine.isNotEmpty)
                        Flexible(
                          child: Text(
                            payLine,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: BananiTabPalette.textPrimary,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          Container(
            width: 36,
            height: 36,
            decoration: const BoxDecoration(
              color: BananiSwipeHireTheme.gold,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.favorite_rounded,
              color: BananiSwipeHireTheme.goldForeground,
              size: 18,
            ),
          ),
        ],
      ),
    );
  }
}

class _LikeAvatar extends StatelessWidget {
  const _LikeAvatar({this.imageUrl});

  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    final url = imageUrl?.trim();
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 56,
        height: 56,
        color: BananiSwipeHireTheme.background,
        child: url != null && url.isNotEmpty
            ? Image.network(
                url,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const _AvatarPlaceholder(),
              )
            : const _AvatarPlaceholder(),
      ),
    );
  }
}

class _AvatarPlaceholder extends StatelessWidget {
  const _AvatarPlaceholder();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Icon(
        Icons.work_outline_rounded,
        color: BananiTabPalette.textMuted,
        size: 26,
      ),
    );
  }
}

class _LikeJobTileSkeleton extends StatelessWidget {
  const _LikeJobTileSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 88,
      decoration: BoxDecoration(
        color: BananiTabPalette.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: BananiTabPalette.border),
      ),
    );
  }
}
