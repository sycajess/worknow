import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../../core/ui/worknow_snackbar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/debug/firestore_debug_probe.dart';
import '../../../../core/ui/app_async_state.dart';
import '../../../../core/ui/banani_responsive.dart';
import '../../../../core/ui/responsive_content.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../controllers/swipe_decision_persistence.dart';
import '../../../worker_profile/presentation/providers/worker_profile_providers.dart';
import '../models/mutual_match_celebration_hints.dart';
import '../models/swipe_discovery_mode.dart';
import '../models/swipe_feed_state.dart';
import '../models/swipe_profile_card_item.dart';
import '../providers/mutual_match_hint_provider.dart';
import '../providers/swipe_feed_providers.dart';
import '../utils/mutual_match_celebration_presenter.dart';
import '../../../../shared/presentation/widgets/banani_app_shell.dart';
import '../../../../shared/presentation/widgets/banani_tab_headers.dart';
import '../widgets/swipe_card_stack.dart';
import '../widgets/swipe_feed_pull_refresh.dart';
import '../widgets/swipe_profile_detail_sheet.dart';

class WorkerJobSwipePage extends ConsumerStatefulWidget {
  const WorkerJobSwipePage({super.key});

  @override
  ConsumerState<WorkerJobSwipePage> createState() => _WorkerJobSwipePageState();
}

class _WorkerJobSwipePageState extends ConsumerState<WorkerJobSwipePage> {
  static const _mode = SwipeDiscoveryMode.workerJobs;
  static const _loadingJobsMessage = 'Loading jobs…';
  static const _noJobsMessage =
      'No jobs found right now. New listings appear here automatically.';
  static const _noJobsWithFiltersMessage =
      'No jobs match your filters right now. Clear filters to see more.';

  static const _pullToRefreshHint = 'Pull down to refresh';

  void _showSnack(String message) {
    if (!mounted) return;
    context.showWorkNowSnackBar(message);
  }

  SwipeFeedController get _feedController =>
      ref.read(swipeFeedControllerProvider(_mode).notifier);

  SwipeFeedState get _feedState =>
      ref.read(swipeFeedControllerProvider(_mode));

  @override
  Widget build(BuildContext context) {
    final feedState = ref.watch(swipeFeedControllerProvider(_mode));
    return Scaffold(
      backgroundColor: BananiTabPalette.background,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const BananiDiscoverHeader(),
          Expanded(
            child: ResponsiveContent(
              maxWidth: 1080,
              padding: EdgeInsets.fromLTRB(
                BananiBreakpoints.isCompact(context) ? 8 : 12,
                8,
                BananiBreakpoints.isCompact(context) ? 8 : 12,
                0,
              ),
              expandChild: true,
              child: _buildFeedBody(feedState),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _retryFeed() => _feedController.retryDiscovery();

  Widget _buildFeedBody(SwipeFeedState feedState) {
    if (feedState.isLoadingInitial && feedState.cards.isEmpty) {
      return const AppLoadingState(message: _loadingJobsMessage);
    }
    if (feedState.errorMessage != null && feedState.cards.isEmpty) {
      return SwipeFeedPullRefresh(
        enabled: true,
        onRefresh: _retryFeed,
        child: AppErrorState(
          message: feedState.errorMessage!,
          iconOnlyRetry: true,
          actionIcon: Icons.refresh_rounded,
          retryLabel: 'Try again',
          onRetry: () => unawaited(_retryFeed()),
        ),
      );
    }
    if (feedState.cards.isEmpty) {
      return SwipeFeedPullRefresh(
        enabled: true,
        expandChild: true,
        onRefresh: _retryFeed,
        child: AppEmptyState(
          message: _workerFeedEmptyMessage(),
          secondaryMessage: _pullToRefreshHint,
        ),
      );
    }
    return SwipeFeedPullRefresh(
      onRefresh: _retryFeed,
      expandChild: true,
      child: SwipeCardStack(
        cards: feedState.cards,
        dockBelowCard: true,
        actionBarBottomGap: 4,
        onLike: (card, method) => _onDecision(card, SwipeDecision.like, method),
        onPass: (card, method) => _onDecision(card, SwipeDecision.pass, method),
        onCardChanged: (card) {
          if (card != null) {
            _feedController.prefetchIfNeeded(currentCardId: card.id);
          }
        },
        onInfoPress: _openJobDetailSheet,
        onSave: _onSave,
        isCardSaved: (card) => feedState.isSaved(card.id),
        onUndoLast: feedState.canUndo ? _onUndoLast : null,
      ),
    );
  }

  void _openJobDetailSheet(SwipeProfileCardItem card) {
    SwipeProfileDetailSheet.show(
      context,
      item: card,
      isEmployerFlow: false,
    );
  }

  void _onSave(SwipeProfileCardItem card) {
    final wasSaved = _feedState.isSaved(card.id);
    _feedController.toggleSavedCard(card);
    if (!mounted) return;
    _showSnack(
      wasSaved ? 'Removed from saved jobs' : 'Saved "${card.title}"',
    );
  }

  Future<void> _onUndoLast() async {
    final prior = _feedState.lastUndo;
    if (prior == null) return;
    if (!_feedController.undoLastDeckDecision()) return;

    try {
      await SwipeDecisionPersistence.revert(
        ref: ref,
        mode: _mode,
        undo: prior,
      );
    } catch (_) {
      // Deck restored locally even if Firestore delete fails.
    }
    if (!mounted) return;
    _showSnack('Last swipe undone');
  }

  String _workerFeedEmptyMessage() {
    if (_feedState.filters.hasActiveFilters) {
      return _noJobsWithFiltersMessage;
    }
    return _noJobsMessage;
  }

  Future<void> _maybeShowMutualMatchHint(String actorUid) async {
    final hintStore = ref.read(mutualMatchHintStoreProvider);
    if (await hintStore.hasSeen(uid: actorUid)) return;
    await hintStore.markSeen(uid: actorUid);
    if (!mounted) return;
    _showSnack(
      'Chat opens when you and the employer both like this same job.',
    );
  }

  Future<void> _onDecision(
    SwipeProfileCardItem card,
    SwipeDecision decision,
    SwipeInputMethod method,
  ) async {
    final authUser = ref.read(authRepositoryProvider).getCurrentUser();
    final firestore = ref.read(firebaseFirestoreProvider);
    if (authUser != null) {
      unawaited(_maybeShowMutualMatchHint(authUser.uid));
    }

    final employerUid = card.subjectUid?.trim() ?? '';
    if (authUser == null) return;

    if (employerUid.isEmpty) {
      _showSnack('This job is missing employer details. Try refreshing the feed.');
      return;
    }

    final isNew = _feedController.commitDeckDecision(
      card: card,
      decision: decision,
      targetUid: employerUid.isEmpty ? null : employerUid,
      jobId: card.id,
    );
    if (!isNew) return;

    try {
      await SwipeDecisionPersistence.save(
        ref: ref,
        mode: _mode,
        card: card,
        decision: decision,
        method: method,
        targetUid: employerUid,
        jobId: card.id,
      );
      if (decision == SwipeDecision.like) {
        final workerProfile =
            ref.read(workerProfileByCurrentUserProvider).valueOrNull;
        await handleMutualMatchAfterLike(
          ref: ref,
          isWorker: true,
          workerUid: authUser.uid,
          employerUid: employerUid,
          jobId: card.id,
          hints: MutualMatchCelebrationHints(
            workerName: workerProfile?.displayName,
            workerPhotoUrl: workerProfile?.photoUrl,
            companyName: card.companyName ?? card.title,
            companyLogoUrl: card.companyLogoUrl ?? card.imageUrl,
            jobTitle: card.title,
          ),
        );
      }
    } catch (error) {
      _feedController.undoLastDeckDecision();
      if (decision == SwipeDecision.like) {
        unawaited(
          FirestoreDebugProbe.diagnoseMutualMatch(
            auth: FirebaseAuth.instance,
            firestore: firestore,
            actorUid: authUser.uid,
            otherUid: employerUid,
            jobId: card.id,
            actorRole: 'worker',
            swipeSaveError: error,
          ),
        );
        if (mounted) {
          _showSnack(
            'Could not save your like. Complete employer setup may be missing for this job.',
          );
        }
      } else if (mounted) {
        _showSnack('Could not save your pass. Pull down to refresh and try again.');
      }
    }
  }
}
