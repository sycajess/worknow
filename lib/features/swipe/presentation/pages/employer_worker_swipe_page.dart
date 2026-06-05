import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../../core/ui/worknow_snackbar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/cache/precomputed_swipe_feed_cache.dart';
import '../../../../core/debug/firestore_debug_probe.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/ui/app_async_state.dart';
import '../../../../core/ui/banani_responsive.dart';
import '../../../../core/ui/responsive_content.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../auth/presentation/providers/employer_nav_badge_providers.dart';
import '../../../employer_profile/presentation/providers/employer_profile_providers.dart';
import '../models/mutual_match_celebration_hints.dart';
import '../models/swipe_discovery_mode.dart';
import '../models/swipe_feed_state.dart';
import '../models/swipe_profile_card_item.dart';
import '../controllers/swipe_decision_persistence.dart';
import '../providers/mutual_match_hint_provider.dart';
import '../utils/mutual_match_celebration_presenter.dart';
import '../providers/swipe_feed_providers.dart';
import '../../../../shared/presentation/widgets/banani_app_shell.dart';
import '../../../../shared/presentation/widgets/banani_tab_headers.dart';
import '../../../../shared/presentation/widgets/curved_notch_bottom_nav_bar.dart';
import '../widgets/swipe_card_stack.dart';
import '../widgets/swipe_feed_pull_refresh.dart';
import '../widgets/swipe_profile_detail_sheet.dart';

// ---------------------------------------------------------------------------
// Employer Worker Swipe Page â€“ employers swipe on WORKER cards
// ---------------------------------------------------------------------------
class EmployerWorkerSwipePage extends ConsumerStatefulWidget {
  const EmployerWorkerSwipePage({super.key});

  @override
  ConsumerState<EmployerWorkerSwipePage> createState() =>
      _EmployerWorkerSwipePageState();
}

class _EmployerWorkerSwipePageState
    extends ConsumerState<EmployerWorkerSwipePage> {
  /// When false, likes are blocked until the employer's active jobs load.
  bool _employerJobsReady = false;
  List<({String id, String title, DateTime? updatedAt})> _employerActiveJobs =
      const [];
  String? _likeJobId;

  SwipeFeedController get _feedController => ref.read(
        swipeFeedControllerProvider(SwipeDiscoveryMode.employerWorkers)
            .notifier,
      );

  void _selectLikeJob(String jobId) {
    final trimmed = jobId.trim();
    if (trimmed.isEmpty || _likeJobId == trimmed) return;
    setState(() => _likeJobId = trimmed);
    unawaited(_feedController.setEmployerLikeJob(trimmed));
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      markEmployerTalentLikesSeen(ref);
      final uid = ref.read(authRepositoryProvider).getCurrentUser()?.uid;
      if (uid != null) {
        PrecomputedSwipeFeedCache.instance.clearForUser(uid);
      }
      ref
          .read(
            swipeFeedControllerProvider(SwipeDiscoveryMode.employerWorkers)
                .notifier,
          )
          .loadInitial(forceNetwork: true);
      _loadEmployerActiveJobsForSwipes();
    });
  }

  void _showSnack(String message) {
    if (!mounted) return;
    context.showWorkNowSnackBar(message);
  }

  Future<void> _loadEmployerActiveJobsForSwipes() async {
    final user = ref.read(authRepositoryProvider).getCurrentUser();
    if (user == null) {
      if (mounted) setState(() => _employerJobsReady = true);
      return;
    }
    try {
      final snap = await ref
          .read(firebaseFirestoreProvider)
          .collection('job_postings')
          .where('employerUid', isEqualTo: user.uid)
          .limit(60)
          .get();
      if (!mounted) return;
      final list = <({String id, String title, DateTime? updatedAt})>[];
      for (final d in snap.docs) {
        final data = d.data();
        if ((data['status'] as String? ?? '').trim() != 'active') continue;
        final raw = data['updatedAt'];
        DateTime? updatedAt;
        if (raw is Timestamp) {
          updatedAt = raw.toDate();
        }
        final title = (data['title'] as String? ?? 'Job').trim();
        list.add((id: d.id, title: title.isEmpty ? 'Job' : title, updatedAt: updatedAt));
      }
      list.sort((a, b) {
        final at = a.updatedAt;
        final bt = b.updatedAt;
        if (at == null && bt == null) return 0;
        if (at == null) return 1;
        if (bt == null) return -1;
        return bt.compareTo(at);
      });
      setState(() {
        _employerActiveJobs = list;
        if (list.isEmpty) {
          _likeJobId = null;
        } else if (_likeJobId == null || !list.any((j) => j.id == _likeJobId)) {
          _likeJobId = list.first.id;
        }
        _employerJobsReady = true;
      });
      if (list.isNotEmpty) {
        final activeJobId = _likeJobId ?? list.first.id;
        unawaited(_feedController.setEmployerLikeJob(activeJobId));
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _employerActiveJobs = const [];
        _likeJobId = null;
        _employerJobsReady = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final feedState = ref.watch(
      swipeFeedControllerProvider(SwipeDiscoveryMode.employerWorkers),
    );
    final feedController = ref.read(
      swipeFeedControllerProvider(SwipeDiscoveryMode.employerWorkers).notifier,
    );
    final bottomNavReserve = CurvedNotchBottomNavBar.reserveHeight(
      context,
      style: CurvedNotchNavStyle.bananiEmployer(),
    );

    return Scaffold(
      backgroundColor: BananiTabPalette.background,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BananiEmployerTalentHeader(
            showJobPicker:
                _employerJobsReady && _employerActiveJobs.length > 1,
            selectedJobTitle: _selectedJobTitle(),
            onJobPickerTap: _employerActiveJobs.length > 1
                ? () => _showJobPickerSheet(context)
                : null,
          ),
          Expanded(
            child: ResponsiveContent(
              maxWidth: 1080,
              padding: EdgeInsets.fromLTRB(
                BananiBreakpoints.isCompact(context) ? 8 : 12,
                16,
                BananiBreakpoints.isCompact(context) ? 8 : 12,
                0,
              ),
              expandChild: true,
              safeAreaBottom: false,
              child: Padding(
                padding: EdgeInsets.only(bottom: bottomNavReserve - 12),
                child: _EmployerTalentDeck(
                  showJobPicker: false,
                  jobs: _employerActiveJobs,
                  selectedJobId: _likeJobId,
                  onJobSelected: _selectLikeJob,
                  feedState: feedState,
                  onRefresh: () => feedController.retryDiscovery(),
                  onLoadMore: feedController.loadMore,
                  onLike: (card, method) =>
                      _onDecision(card, SwipeDecision.like, method),
                  onPass: (card, method) =>
                      _onDecision(card, SwipeDecision.pass, method),
                  onCardChanged: (card) {
                    if (card != null) {
                      feedController.prefetchIfNeeded(currentCardId: card.id);
                    }
                  },
                  onViewReviews: _openWorkerReviewsSheet,
                  onInfoPress: _openWorkerDetailSheet,
                  onUndoLast: feedState.canUndo ? _onUndoLast : null,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _maybeShowMutualMatchHint(String actorUid) async {
    final hintStore = ref.read(mutualMatchHintStoreProvider);
    if (await hintStore.hasSeen(uid: actorUid)) return;
    await hintStore.markSeen(uid: actorUid);
    if (!mounted) return;
    _showSnack(
      'Chat opens when you and the worker both like this worker for the same job.',
    );
  }

  Future<void> _onDecision(
    SwipeProfileCardItem card,
    SwipeDecision decision,
    SwipeInputMethod method,
  ) async {
    final authUser = ref.read(authRepositoryProvider).getCurrentUser();
    if (authUser == null) {
      _showSnack('Sign in to save swipes.');
      return;
    }

    unawaited(_maybeShowMutualMatchHint(authUser.uid));

    if (decision == SwipeDecision.like) {
      if (!_employerJobsReady) {
        _showSnack('Loading your job listingsâ€¦');
        return;
      }
      if (_employerActiveJobs.isEmpty) {
        _showSnack('Post an active job before liking workers.');
        return;
      }
      final jobId = _likeJobId?.trim();
      if (jobId == null || jobId.isEmpty) {
        _showSnack('Select which job this like is for.');
        return;
      }
    }

    final feedController = ref.read(
      swipeFeedControllerProvider(SwipeDiscoveryMode.employerWorkers).notifier,
    );

    final String? resolvedJobId = _likeJobId?.trim();

    final isNew = feedController.commitDeckDecision(
      card: card,
      decision: decision,
      targetUid: card.id,
      jobId: resolvedJobId,
    );
    if (!isNew) return;

    try {
      await SwipeDecisionPersistence.save(
        ref: ref,
        mode: SwipeDiscoveryMode.employerWorkers,
        card: card,
        decision: decision,
        method: method,
        jobId: resolvedJobId,
      );
      if (decision == SwipeDecision.like && resolvedJobId != null) {
        final employerProfile =
            ref.read(employerProfileByCurrentUserProvider).valueOrNull;
        final jobTitle = _selectedJobTitle();
        await handleMutualMatchAfterLike(
          ref: ref,
          isWorker: false,
          workerUid: card.id,
          employerUid: authUser.uid,
          jobId: resolvedJobId,
          hints: MutualMatchCelebrationHints(
            workerName: card.title,
            workerPhotoUrl: card.imageUrl,
            companyName: employerProfile?.companyName,
            companyLogoUrl: employerProfile?.logoUrl,
            jobTitle: jobTitle,
          ),
        );
      }
    } catch (error) {
      feedController.undoLastDeckDecision();
      if (decision == SwipeDecision.like && resolvedJobId != null) {
        unawaited(
          FirestoreDebugProbe.diagnoseMutualMatch(
            auth: FirebaseAuth.instance,
            firestore: ref.read(firebaseFirestoreProvider),
            actorUid: authUser.uid,
            otherUid: card.id,
            jobId: resolvedJobId,
            actorRole: 'employer',
            swipeSaveError: error,
          ),
        );
        if (mounted) {
          _showSnack(
            'Could not save your like. Check your connection and try again.',
          );
        }
      }
    }
  }

  Future<void> _onUndoLast() async {
    const mode = SwipeDiscoveryMode.employerWorkers;
    final feedController =
        ref.read(swipeFeedControllerProvider(mode).notifier);
    final prior = ref.read(swipeFeedControllerProvider(mode)).lastUndo;
    if (prior == null) return;
    if (!feedController.undoLastDeckDecision()) return;

    try {
      await SwipeDecisionPersistence.revert(
        ref: ref,
        mode: mode,
        undo: prior,
      );
    } catch (_) {}
    if (!mounted) return;
    _showSnack('Last swipe undone');
  }

  String? _selectedJobTitle() {
    final id = _likeJobId;
    if (id == null) return null;
    for (final job in _employerActiveJobs) {
      if (job.id == id) return job.title;
    }
    return null;
  }

  Future<void> _showJobPickerSheet(BuildContext context) async {
    if (_employerActiveJobs.length <= 1) return;
    final picked = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: BananiTabPalette.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Likes for job',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                    color: BananiTabPalette.textPrimary,
                  ),
                ),
              ),
              ..._employerActiveJobs.map(
                (job) => ListTile(
                  title: Text(
                    job.title,
                    style: const TextStyle(color: BananiTabPalette.textPrimary),
                  ),
                  trailing: _likeJobId == job.id
                      ? const Icon(
                          Icons.check_rounded,
                          color: BananiTabPalette.accent,
                        )
                      : null,
                  onTap: () => Navigator.pop(ctx, job.id),
                ),
              ),
            ],
          ),
        );
      },
    );
    if (picked != null && mounted) {
      _selectLikeJob(picked);
    }
  }

  void _openWorkerReviewsSheet(SwipeProfileCardItem card) {
    final subjectUid = card.subjectUid?.trim() ?? '';
    if (subjectUid.isEmpty) return;
    final firestore = ref.read(firebaseFirestoreProvider);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _WorkerReviewsSheet(
        firestore: firestore,
        workerName: card.title,
        workerUid: subjectUid,
        ratingLabel: card.ratingLabel,
        ratingCount: card.ratingCount,
      ),
    );
  }

  void _openWorkerDetailSheet(SwipeProfileCardItem card) {
    SwipeProfileDetailSheet.show(
      context,
      item: card,
      isEmployerFlow: true,
      onViewReviews: card.ratingCount > 0
          ? () {
              Navigator.of(context).maybePop();
              _openWorkerReviewsSheet(card);
            }
          : null,
    );
  }

}

// ---------------------------------------------------------------------------
// Talent deck: job picker (optional) + worker cards
// ---------------------------------------------------------------------------
class _EmployerTalentDeck extends StatelessWidget {
  const _EmployerTalentDeck({
    required this.showJobPicker,
    required this.jobs,
    required this.selectedJobId,
    required this.onJobSelected,
    required this.feedState,
    required this.onRefresh,
    required this.onLoadMore,
    required this.onLike,
    required this.onPass,
    required this.onCardChanged,
    required this.onViewReviews,
    required this.onInfoPress,
    this.onUndoLast,
  });

  final bool showJobPicker;
  final List<({String id, String title, DateTime? updatedAt})> jobs;
  final String? selectedJobId;
  final ValueChanged<String> onJobSelected;
  final SwipeFeedState feedState;
  final Future<void> Function() onRefresh;
  final VoidCallback onLoadMore;
  final void Function(SwipeProfileCardItem card, SwipeInputMethod method)
      onLike;
  final void Function(SwipeProfileCardItem card, SwipeInputMethod method)
      onPass;
  final ValueChanged<SwipeProfileCardItem?> onCardChanged;
  final ValueChanged<SwipeProfileCardItem> onViewReviews;
  final ValueChanged<SwipeProfileCardItem> onInfoPress;
  final VoidCallback? onUndoLast;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Stack(
          clipBehavior: Clip.none,
          fit: StackFit.expand,
          children: [
            Positioned.fill(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (showJobPicker)
                    _EmployerLikeJobBar(
                      jobs: jobs,
                      selectedJobId: selectedJobId,
                      onJobSelected: onJobSelected,
                    ),
                  Expanded(
                    child: _EmployerTalentDeckBody(
                        feedState: feedState,
                        onRefresh: onRefresh,
                        onLoadMore: onLoadMore,
                        onLike: onLike,
                        onPass: onPass,
                        onCardChanged: onCardChanged,
                        onViewReviews: onViewReviews,
                        onInfoPress: onInfoPress,
                        onUndoLast: onUndoLast,
                    ),
                  ),
                ],
              ),
            ),
            if (feedState.isLoadingMore)
              const Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: LinearProgressIndicator(minHeight: 3),
              ),
            if (feedState.errorMessage != null && feedState.cards.isNotEmpty)
              Positioned(
                top: 0,
                left: 12,
                right: 12,
                child: _InlineError(
                  message: feedState.errorMessage!,
                  onRefresh: onRefresh,
                ),
              ),
          ],
        );
      },
    );
  }
}

class _EmployerTalentDeckBody extends StatelessWidget {
  const _EmployerTalentDeckBody({
    required this.feedState,
    required this.onRefresh,
    required this.onLoadMore,
    required this.onLike,
    required this.onPass,
    required this.onCardChanged,
    required this.onViewReviews,
    required this.onInfoPress,
    this.onUndoLast,
  });

  final SwipeFeedState feedState;
  final Future<void> Function() onRefresh;
  final VoidCallback onLoadMore;
  final void Function(SwipeProfileCardItem card, SwipeInputMethod method)
      onLike;
  final void Function(SwipeProfileCardItem card, SwipeInputMethod method)
      onPass;
  final ValueChanged<SwipeProfileCardItem?> onCardChanged;
  final ValueChanged<SwipeProfileCardItem> onViewReviews;
  final ValueChanged<SwipeProfileCardItem> onInfoPress;
  final VoidCallback? onUndoLast;

  @override
  Widget build(BuildContext context) {
    if (feedState.isLoadingInitial && feedState.cards.isEmpty) {
      return const AppLoadingState();
    }
    if (feedState.errorMessage != null && feedState.cards.isEmpty) {
      return SwipeFeedPullRefresh(
        enabled: true,
        onRefresh: onRefresh,
        child: AppErrorState(
          message: feedState.errorMessage!,
          iconOnlyRetry: true,
          actionIcon: Icons.refresh_rounded,
          retryLabel: 'Try again',
          onRetry: () => unawaited(onRefresh()),
        ),
      );
    }
    if (feedState.cards.isEmpty) {
      return SwipeFeedPullRefresh(
        enabled: true,
        expandChild: true,
        onRefresh: onRefresh,
        child: const AppEmptyState(
          message:
              'No workers to show yet. Profiles appear here automatically.',
          secondaryMessage: 'Pull down to refresh',
        ),
      );
    }
    return SwipeFeedPullRefresh(
      onRefresh: onRefresh,
      expandChild: true,
      child: SwipeCardStack(
        cards: feedState.cards,
        onLike: onLike,
        onPass: onPass,
        onCardChanged: onCardChanged,
        onViewReviews: onViewReviews,
        onInfoPress: onInfoPress,
        onUndoLast: onUndoLast,
        readyNowBadge: SwipeReadyNowBadge.workerAvailable,
        onlyShowAvailableFields: true,
        heroImageAlignment: const Alignment(0, -0.45),
        dockBelowCard: true,
        actionBarBottomGap: 4,
        useBananiFullBleed: true,
        isEmployerFlow: true,
      ),
    );
  }
}

/// Compact job picker shown directly above worker cards.
class _EmployerLikeJobBar extends StatelessWidget {
  const _EmployerLikeJobBar({
    required this.jobs,
    required this.selectedJobId,
    required this.onJobSelected,
  });

  final List<({String id, String title, DateTime? updatedAt})> jobs;
  final String? selectedJobId;
  final ValueChanged<String> onJobSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
      child: Material(
        color: AppTheme.elevated,
        elevation: 0,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            children: [
              const Icon(
                Icons.work_outline_rounded,
                size: 18,
                color: AppTheme.primaryTeal,
              ),
              const SizedBox(width: 8),
              Text(
                'Likes for',
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    isExpanded: true,
                    isDense: true,
                    value: selectedJobId,
                    icon: const Icon(
                      Icons.expand_more_rounded,
                      color: AppTheme.textSecondary,
                      size: 22,
                    ),
                    dropdownColor: AppTheme.surface,
                    borderRadius: BorderRadius.circular(12),
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                    items: jobs
                        .map(
                          (j) => DropdownMenuItem<String>(
                            value: j.id,
                            child: Text(
                              j.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(growable: false),
                    onChanged: (id) {
                      if (id != null) onJobSelected(id);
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
}

class _InlineError extends StatelessWidget {
  const _InlineError({required this.message, required this.onRefresh});

  final String message;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.surface,
      elevation: 2,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            const Icon(Icons.error_outline, color: AppTheme.error, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(color: AppTheme.error, fontSize: 13),
              ),
            ),
            IconButton(
              onPressed: () => unawaited(onRefresh()),
              icon: const Icon(Icons.refresh_rounded, size: 20),
              color: AppTheme.error,
              tooltip: 'Try again',
            ),
          ],
        ),
      ),
    );
  }
}

// Worker reviews bottom sheet (employer view, before match)
// ---------------------------------------------------------------------------
class _WorkerReviewsSheet extends StatelessWidget {
  const _WorkerReviewsSheet({
    required this.firestore,
    required this.workerUid,
    required this.workerName,
    required this.ratingLabel,
    required this.ratingCount,
  });

  final FirebaseFirestore firestore;
  final String workerUid;
  final String workerName;
  final String? ratingLabel;
  final int ratingCount;

  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> _fetchReviews() {
    return firestore
        .collection('ratings')
        .where('rateeUid', isEqualTo: workerUid)
        .orderBy('createdAt', descending: true)
        .limit(20)
        .get()
        .then((snapshot) => snapshot.docs);
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.45,
      maxChildSize: 0.92,
      builder: (_, controller) => Container(
        decoration: const BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppTheme.elevated,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Reviews of $workerName',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          ratingCount > 0
                              ? '${ratingLabel ?? 'â€”'} Â· $ratingCount ${ratingCount == 1 ? 'review' : 'reviews'} from past employers'
                              : 'No reviews yet',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            const Divider(height: 24),
            Expanded(
              child: FutureBuilder<
                List<QueryDocumentSnapshot<Map<String, dynamic>>>
              >(
                future: _fetchReviews(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Padding(
                      padding: const EdgeInsets.all(20),
                      child: const AppErrorState(
                        message: 'Could not load reviews right now.',
                      ),
                    );
                  }
                  final docs = snapshot.data ?? const [];
                  if (docs.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.all(20),
                      child: AppEmptyState(
                        message: 'No reviews from past employers yet.',
                      ),
                    );
                  }
                  return ListView.separated(
                    controller: controller,
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                    itemCount: docs.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (_, i) =>
                        _WorkerReviewTile(data: docs[i].data()),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WorkerReviewTile extends StatelessWidget {
  const _WorkerReviewTile({required this.data});

  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final score = ((data['score'] as num?) ?? 0).toInt();
    final review = (data['reviewText'] as String?) ?? '';
    final raterUid = (data['raterUid'] as String?) ?? '';
    final shortRater = raterUid.length >= 6
        ? raterUid.substring(0, 6).toUpperCase()
        : raterUid.toUpperCase();
    final created = data['createdAt'];
    String? when;
    if (created is Timestamp) {
      final dt = created.toDate();
      when =
          '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.elevated,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Row(
                children: List.generate(5, (i) {
                  final filled = i < score;
                  return Icon(
                    filled ? Icons.star_rounded : Icons.star_outline_rounded,
                    size: 16,
                    color: AppTheme.warning,
                  );
                }),
              ),
              const SizedBox(width: 8),
              Text(
                '$score / 5',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
              const Spacer(),
              if (when != null)
                Text(
                  when,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppTheme.textSecondary,
                  ),
                ),
            ],
          ),
          if (review.trim().isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              review,
              style: const TextStyle(
                fontSize: 13,
                color: AppTheme.textPrimary,
                height: 1.4,
              ),
            ),
          ],
          if (shortRater.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              'From employer $shortRater',
              style: const TextStyle(
                fontSize: 11,
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

