import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/cache/precomputed_swipe_feed_cache.dart';
import '../../../../core/firestore/firestore_stream_helpers.dart';
import '../../../../core/logging/app_logger.dart';
import '../../../../core/perf/query_latency_tracker.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/swipe_filter_preferences_repository.dart';
import '../../data/swipe_geo_feed_repository.dart' as live_geo;
import '../models/swipe_discovery_filters.dart';
import '../models/swipe_discovery_mode.dart';
import '../models/swipe_deck_undo_entry.dart';
import '../models/swipe_feed_page.dart';
import '../models/swipe_feed_state.dart';
import '../models/swipe_profile_card_item.dart';
import '../widgets/swipe_card_stack.dart';

final liveSwipeFeedRepositoryProvider = Provider<live_geo.SwipeFeedRepository>(
  (ref) => live_geo.SwipeFeedRepository(ref.watch(firebaseFirestoreProvider)),
);

final swipeFilterPreferencesRepositoryProvider =
    Provider<SwipeFilterPreferencesRepository>(
      (ref) => SwipeFilterPreferencesRepository(
        ref.watch(firebaseFirestoreProvider),
      ),
    );

final swipeFeedControllerProvider =
    NotifierProviderFamily<SwipeFeedController, SwipeFeedState, SwipeDiscoveryMode>(
  SwipeFeedController.new,
);

List<SwipeProfileCardItem> _swipeCardsExcludingSubmitted(
  Iterable<SwipeProfileCardItem> items,
  Set<String> submittedCardIds,
) {
  if (submittedCardIds.isEmpty) {
    return items.toList(growable: false);
  }
  return items
      .where((c) => !submittedCardIds.contains(c.id.trim()))
      .toList(growable: false);
}

/// Prepends cards from a live snapshot that are not already in the deck.
List<SwipeProfileCardItem> _prependNewLiveCards({
  required List<SwipeProfileCardItem> live,
  required List<SwipeProfileCardItem> existing,
}) {
  if (live.isEmpty) return existing;
  final seen = existing.map((c) => c.id.trim()).where((id) => id.isNotEmpty).toSet();
  final prepended = <SwipeProfileCardItem>[];
  for (final card in live) {
    final id = card.id.trim();
    if (id.isEmpty || seen.contains(id)) continue;
    seen.add(id);
    prepended.add(card);
  }
  if (prepended.isEmpty) return existing;
  return [...prepended, ...existing];
}

/// Applies swipe + filter rules on top of the live list (prune, refresh, prepend).
List<SwipeProfileCardItem> _reconcileDeckWithLive({
  required List<SwipeProfileCardItem> livePageCards,
  required Set<String> allowedIds,
  required List<SwipeProfileCardItem> currentDeck,
  required Set<String> submittedCardIds,
}) {
  final liveById = <String, SwipeProfileCardItem>{
    for (final card in livePageCards)
      if (card.id.trim().isNotEmpty) card.id.trim(): card,
  };

  final kept = <SwipeProfileCardItem>[];
  for (final card in currentDeck) {
    final id = card.id.trim();
    if (id.isEmpty || submittedCardIds.contains(id)) continue;
    if (!allowedIds.contains(id)) continue;
    kept.add(liveById[id] ?? card);
  }

  return _prependNewLiveCards(live: livePageCards, existing: kept);
}

bool _sameDeckOrder(List<SwipeProfileCardItem> a, List<SwipeProfileCardItem> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i].id.trim() != b[i].id.trim()) return false;
  }
  return true;
}

/// Swipe deck controller — live `job_postings` / `worker_profiles` only (v1 real-time).
class SwipeFeedController
    extends FamilyNotifier<SwipeFeedState, SwipeDiscoveryMode> {
  static const int _initialBatchSize = 10;
  static const int _initialLiveBatchSize = 50;
  static const int _prefetchBatchSize = 10;
  static const int _prefetchThreshold = 3;
  static const int _targetBufferCards = 20;
  static const String _workerDiscoveryContextKey = 'worker_discovery_v1';
  static const String _employerDiscoveryContextKey = 'employer_discovery_v1';
  static const Duration _filtersDebounceDuration = Duration(milliseconds: 220);
  static const Duration _liveSourceDebounceDuration = Duration(milliseconds: 280);

  Timer? _filtersDebounceTimer;
  Timer? _liveSourceDebounce;
  StreamSubscription<void>? _liveSourceSubscription;
  StreamSubscription<void>? _swipeActionsSubscription;
  int _filterDebounceSeq = 0;
  int _loadGeneration = 0;
  bool _prefetchInFlight = false;
  bool _initialLoadInFlight = false;

  @override
  SwipeFeedState build(SwipeDiscoveryMode mode) {
    ref.keepAlive();
    ref.onDispose(() {
      _filtersDebounceTimer?.cancel();
      _liveSourceDebounce?.cancel();
      _liveSourceSubscription?.cancel();
      _swipeActionsSubscription?.cancel();
    });

    final defaults = SwipeFeedState.initial();
    final uid = ref.read(authRepositoryProvider).getCurrentUser()?.uid;
    if (uid != null) {
      _startLiveDiscoveryListener();
      final cacheKey = PrecomputedSwipeFeedCache.instance.keyFor(uid, arg.name);
      final cached = PrecomputedSwipeFeedCache.instance.get(cacheKey);
      if (cached != null && cached.isNotEmpty) {
        Future(() => unawaited(_onFastPathReady()));
        return defaults.copyWith(
          isLoadingInitial: false,
          isLoadingMore: false,
          clearErrorMessage: true,
          cards: _swipeCardsExcludingSubmitted(cached, defaults.submittedCardIds),
          hasMore: true,
          nextCursor: cached.length,
        );
      }
    }

    Future(() async {
      if (arg != SwipeDiscoveryMode.employerWorkers) {
        await _restoreFiltersInBackground();
      }
      await _loadInitialFast();
    });
    return defaults.copyWith(isLoadingInitial: true);
  }

  void _startLiveDiscoveryListener() {
    final uid = _requesterUid();
    if (uid == null) return;

    if (_liveSourceSubscription == null) {
      _liveSourceSubscription = _liveRepo
          .watchDiscoverySource(mode: arg)
          .listen(
            (_) => _scheduleLiveDeckSync(),
            onError: (Object error) {
              appLogger.d('swipe_feed_live_stream_error $error');
            },
          );
    }

    if (_swipeActionsSubscription == null) {
      _swipeActionsSubscription = _liveRepo
          .watchActorSwipeActions(actorUid: uid)
          .listen(
            (_) => _scheduleLiveDeckSync(),
            onError: (Object error) {
              appLogger.d('swipe_feed_swipe_actions_stream_error $error');
            },
          );
    }
  }

  void _scheduleLiveDeckSync() {
    _liveSourceDebounce?.cancel();
    _liveSourceDebounce = Timer(_liveSourceDebounceDuration, () {
      unawaited(_reconcileDeckFromLive());
    });
  }

  int get _initialLivePageSize => arg == SwipeDiscoveryMode.workerJobs
      ? _initialLiveBatchSize
      : _initialBatchSize;

  live_geo.SwipeFeedRepository get _liveRepo =>
      ref.read(liveSwipeFeedRepositoryProvider);

  Future<SwipeFeedPage?> _fetchLivePage({
    required String uid,
    required int cursor,
    required int pageSize,
    bool forceServer = false,
  }) async {
    try {
      return await _liveRepo.fetchPage(
        cursor: cursor,
        pageSize: pageSize,
        filters: state.filters,
        mode: arg,
        requesterUid: uid,
        forceServer: forceServer,
      );
    } catch (error) {
      appLogger.w('[swipe_feed][live] fetch_failed $error');
      return null;
    }
  }

  void _cacheLiveDeck(List<SwipeProfileCardItem> cards) {
    final cacheKey = _cacheKey();
    if (cacheKey != null && cards.isNotEmpty) {
      PrecomputedSwipeFeedCache.instance.put(cacheKey, cards);
    }
  }

  /// Re-applies swipe history + filters on the current deck as live data changes.
  Future<void> _reconcileDeckFromLive({bool forceServer = false}) async {
    final uid = _requesterUid();
    if (uid == null) return;

    _liveRepo.clearCandidateCache();

    final allowedIds = await _liveRepo.visibleCandidateIds(
      mode: arg,
      requesterUid: uid,
      filters: state.filters,
      forceServer: forceServer,
    );

    final livePage = await _fetchLivePage(
      uid: uid,
      cursor: 0,
      pageSize: _initialLivePageSize,
      forceServer: forceServer,
    );
    if (livePage == null) {
      if (state.isLoadingInitial) {
        state = state.copyWith(isLoadingInitial: false);
      }
      return;
    }

    final liveCards = _swipeCardsExcludingSubmitted(
      livePage.items,
      state.submittedCardIds,
    );
    final nextCards = state.cards.isEmpty
        ? liveCards
        : _reconcileDeckWithLive(
            livePageCards: liveCards,
            allowedIds: allowedIds,
            currentDeck: state.cards,
            submittedCardIds: state.submittedCardIds,
          );

    final deckChanged = !_sameDeckOrder(nextCards, state.cards);

    if (deckChanged || (state.isLoadingInitial && nextCards.isNotEmpty)) {
      _cacheLiveDeck(nextCards);
      state = state.copyWith(
        cards: nextCards,
        nextCursor: livePage.nextCursor,
        isLoadingInitial: false,
        isLoadingMore: false,
        clearErrorMessage: true,
        hasMore: livePage.hasMore,
      );
      unawaited(_topUpBufferIfNeeded());
    } else if (state.isLoadingInitial) {
      state = state.copyWith(
        isLoadingInitial: false,
        hasMore: livePage.hasMore,
        nextCursor: livePage.nextCursor,
      );
    }
  }

  Future<void> _onFastPathReady() async {
    if (arg != SwipeDiscoveryMode.employerWorkers) {
      await _restoreFiltersInBackground();
    }
    await _reconcileDeckFromLive();
    await _topUpBufferIfNeeded();
  }

  String? _requesterUid() =>
      ref.read(authRepositoryProvider).getCurrentUser()?.uid;

  String? _cacheKey() {
    final uid = _requesterUid();
    if (uid == null) return null;
    return PrecomputedSwipeFeedCache.instance.keyFor(uid, arg.name);
  }

  Future<void> _loadInitialFast({bool preferCache = true}) async {
    if (_initialLoadInFlight) return;
    final uid = _requesterUid();
    if (uid == null) {
      state = state.copyWith(
        isLoadingInitial: false,
        errorMessage: 'Sign in to browse discovery.',
      );
      return;
    }

    _initialLoadInFlight = true;
    final generation = ++_loadGeneration;

    final blocking = state.cards.isEmpty;
    if (blocking) {
      state = state.copyWith(
        isLoadingInitial: true,
        isLoadingMore: false,
        clearErrorMessage: true,
        nextCursor: 0,
      );
    }

    try {
      final livePage = await _fetchLivePage(
        uid: uid,
        cursor: 0,
        pageSize: _initialLivePageSize,
        forceServer: !preferCache,
      );
      if (generation != _loadGeneration) return;
      if (livePage == null) {
        state = state.copyWith(isLoadingInitial: false);
        return;
      }

      var cards = _swipeCardsExcludingSubmitted(
        livePage.items,
        state.submittedCardIds,
      );
      if (generation != _loadGeneration) return;

      if (state.cards.isNotEmpty) {
        final allowedIds = await _liveRepo.visibleCandidateIds(
          mode: arg,
          requesterUid: uid,
          filters: state.filters,
          forceServer: !preferCache,
        );
        if (generation != _loadGeneration) return;
        cards = _reconcileDeckWithLive(
          livePageCards: cards,
          allowedIds: allowedIds,
          currentDeck: state.cards,
          submittedCardIds: state.submittedCardIds,
        );
      }

      _cacheLiveDeck(cards);
      QueryLatencyTracker.instance.recordSwipeFetchMs(livePage.queryDurationMs);
      _logLiveTelemetry(page: livePage, context: 'initial');
      appLogger.d('[swipe_feed][initial] live_cards=${cards.length}');

      if (cards.isEmpty && arg == SwipeDiscoveryMode.workerJobs) {
        if (livePage.scannedCount == 0) {
          appLogger.w(
            '[swipe_feed][live] no_active_jobs_in_db ms=${livePage.queryDurationMs} '
            'activeFilters=${state.filters.hasActiveFilters}',
          );
        } else {
          appLogger.w(
            '[swipe_feed][live] jobs_filtered_out scanned=${livePage.scannedCount} '
            'activeFilters=${state.filters.hasActiveFilters}',
          );
        }
      }

      if (cards.isEmpty) {
        state = state.copyWith(
          cards: cards,
          hasMore: livePage.hasMore,
          isLoadingInitial: false,
          isLoadingMore: false,
          nextCursor: livePage.nextCursor,
          clearErrorMessage: true,
        );
        return;
      }

      state = state.copyWith(
        cards: cards,
        hasMore: livePage.hasMore,
        isLoadingInitial: false,
        isLoadingMore: false,
        nextCursor: livePage.nextCursor,
        clearErrorMessage: true,
      );

      unawaited(_topUpBufferIfNeeded());
    } catch (error) {
      if (generation != _loadGeneration) return;
      state = state.copyWith(
        isLoadingInitial: false,
        errorMessage: _initialLoadErrorMessage(error) ??
            (arg == SwipeDiscoveryMode.workerJobs
                ? 'Unable to load jobs right now. Tap Try again.'
                : 'Unable to load workers right now. Tap Try again.'),
      );
    } finally {
      _initialLoadInFlight = false;
    }
  }

  Future<void> _restoreFiltersInBackground() async {
    if (arg == SwipeDiscoveryMode.employerWorkers) return;
    final user = ref.read(authRepositoryProvider).getCurrentUser();
    if (user == null) return;
    try {
      final restored = await ref
          .read(swipeFilterPreferencesRepositoryProvider)
          .loadFilters(uid: user.uid, contextKey: _contextKey);
      if (restored != state.filters) {
        state = state.copyWith(filters: restored, clearErrorMessage: true);
        _liveRepo.clearCandidateCache();
      }
    } catch (_) {
      // Filters optional; live stream still drives the deck.
    }
  }

  /// Manual reconnect / try again — not used for normal live listener updates.
  Future<void> retryDiscovery() async {
    final uid = _requesterUid();
    if (uid != null) {
      PrecomputedSwipeFeedCache.instance.clearForUser(uid);
    }
    _liveRepo.clearCandidateCache();
    _initialLoadInFlight = false;
    _prefetchInFlight = false;
    _loadGeneration++;

    final blockUi = state.cards.isEmpty;
    if (blockUi) {
      state = state.copyWith(
        isLoadingInitial: true,
        isLoadingMore: false,
        clearSubmittedCardIds: true,
        clearLastUndo: true,
        clearErrorMessage: true,
        nextCursor: 0,
      );
    } else {
      state = state.copyWith(clearErrorMessage: true, isLoadingMore: false);
    }

    await _reconcileDeckFromLive(forceServer: true);
    if (state.cards.isEmpty) {
      await _loadInitialFast(preferCache: false);
    }
  }

  Future<void> userRefreshDiscovery() => retryDiscovery();

  Future<void> loadInitial({bool forceNetwork = false}) async {
    await _loadInitialFast(preferCache: !forceNetwork);
  }

  /// Rebuilds the talent deck when the employer picks a different job to like for.
  Future<void> setEmployerLikeJob(String jobId) async {
    if (arg != SwipeDiscoveryMode.employerWorkers) return;
    final trimmed = jobId.trim();
    if (trimmed.isEmpty) return;
    if (state.filters.employerLikeJobId == trimmed) return;

    final uid = _requesterUid();
    if (uid != null) {
      PrecomputedSwipeFeedCache.instance.clearForUser(uid);
    }
    _liveRepo.clearCandidateCache();
    _liveRepo.clearSwipeHistoryCache();
    _loadGeneration++;

    state = state.copyWith(
      filters: state.filters.copyWith(employerLikeJobId: trimmed),
      cards: const [],
      clearSubmittedCardIds: true,
      clearLastUndo: true,
      isLoadingInitial: true,
      isLoadingMore: false,
      clearErrorMessage: true,
      nextCursor: 0,
      hasMore: true,
    );

    await _reconcileDeckFromLive(forceServer: true);
    if (state.cards.isEmpty) {
      await _loadInitialFast(preferCache: false);
    }
  }

  Future<void> prefetchIfNeeded({required String currentCardId}) async {
    final index = state.cards.indexWhere((c) => c.id == currentCardId);
    if (index == -1) return;
    final remaining = state.cards.length - index - 1;
    if (remaining > _prefetchThreshold) return;
    unawaited(_fetchNextBatch());
  }

  Future<void> _fetchNextBatch() async {
    if (_prefetchInFlight || !state.hasMore) {
      if (state.hasMore && state.cards.isEmpty) {
        unawaited(_loadInitialFast());
      }
      return;
    }

    final uid = _requesterUid();
    if (uid == null) return;

    final cursor = state.nextCursor ?? state.cards.length;

    _prefetchInFlight = true;
    final generation = _loadGeneration;
    state = state.copyWith(isLoadingMore: true, clearErrorMessage: true);

    try {
      final livePage = await _fetchLivePage(
        uid: uid,
        cursor: cursor,
        pageSize: _prefetchBatchSize,
      );
      if (generation != _loadGeneration || livePage == null) return;

      QueryLatencyTracker.instance.recordSwipeFetchMs(livePage.queryDurationMs);
      _logLiveTelemetry(page: livePage, context: 'prefetch');

      final existingIds = state.cards.map((c) => c.id.trim()).toSet();
      final added = <SwipeProfileCardItem>[];
      for (final card in livePage.items) {
        final id = card.id.trim();
        if (id.isEmpty) continue;
        if (existingIds.contains(id)) continue;
        if (state.submittedCardIds.contains(id)) continue;
        existingIds.add(id);
        added.add(card);
      }

      final nextCards = [...state.cards, ...added];
      _cacheLiveDeck(nextCards);

      state = state.copyWith(
        cards: nextCards,
        hasMore: livePage.hasMore,
        nextCursor: livePage.nextCursor,
        isLoadingMore: false,
      );
    } catch (_) {
      if (generation == _loadGeneration) {
        state = state.copyWith(
          isLoadingMore: false,
          errorMessage: arg == SwipeDiscoveryMode.workerJobs
              ? 'Unable to load more jobs. Tap Try again.'
              : 'Unable to load more profiles. Tap Try again.',
        );
      }
    } finally {
      _prefetchInFlight = false;
    }
  }

  Future<void> _topUpBufferIfNeeded() async {
    if (!state.hasMore) return;
    while (state.cards.length < _targetBufferCards &&
        state.hasMore &&
        !_prefetchInFlight) {
      await _fetchNextBatch();
      if (state.cards.length >= _targetBufferCards) break;
      if (!_prefetchInFlight && state.hasMore) break;
    }
  }

  Future<void> loadMore() async {
    await _fetchNextBatch();
  }

  bool commitDeckDecision({
    required SwipeProfileCardItem card,
    required SwipeDecision decision,
    String? targetUid,
    String? jobId,
  }) {
    final id = card.id.trim();
    if (id.isEmpty) return false;

    final alreadySubmitted = state.submittedCardIds.contains(id);
    if (!alreadySubmitted) {
      state = state.copyWith(
        submittedCardIds: {...state.submittedCardIds, id},
        lastUndo: SwipeDeckUndoEntry(
          card: card,
          decision: decision,
          targetUid: targetUid,
          jobId: jobId,
        ),
      );
    }

    removeCardFromDeck(id);
    if (!alreadySubmitted) {
      _liveRepo.clearSwipeHistoryCache();
      _scheduleLiveDeckSync();
    }
    return !alreadySubmitted;
  }

  bool undoLastDeckDecision() {
    final undo = state.lastUndo;
    if (undo == null) return false;

    final id = undo.card.id.trim();
    final submitted = Set<String>.from(state.submittedCardIds)..remove(id);
    final without = state.cards.where((c) => c.id.trim() != id);
    final restored = [undo.card, ...without];

    state = state.copyWith(
      cards: restored,
      submittedCardIds: submitted,
      clearLastUndo: true,
    );
    return true;
  }

  void toggleSavedCard(SwipeProfileCardItem card) {
    final id = card.id.trim();
    if (id.isEmpty) return;
    final next = Set<String>.from(state.savedCardIds);
    if (next.contains(id)) {
      next.remove(id);
    } else {
      next.add(id);
    }
    state = state.copyWith(savedCardIds: next);
  }

  void invalidateAfterSwipe(String cardId) {
    if (cardId.trim().isEmpty) return;
    final uid = _requesterUid();
    if (uid != null) {
      PrecomputedSwipeFeedCache.instance.clearForUser(uid);
    }
    _liveRepo.clearSwipeHistoryCache();
    _scheduleLiveDeckSync();
  }

  void removeCardFromDeck(String cardId) {
    final id = cardId.trim();
    if (id.isEmpty) return;
    final nextCards =
        state.cards.where((card) => card.id != id).toList(growable: false);
    if (nextCards.length == state.cards.length) return;
    state = state.copyWith(cards: nextCards);
    if (nextCards.isEmpty && state.hasMore) {
      unawaited(_fetchNextBatch());
    } else {
      unawaited(prefetchIfNeeded(
        currentCardId: nextCards.isEmpty ? '' : nextCards.last.id,
      ));
    }
  }

  Future<void> applyFilters(SwipeDiscoveryFilters filters) async {
    final uid = _requesterUid();
    if (uid != null) {
      PrecomputedSwipeFeedCache.instance.clearForUser(uid);
    }
    ref.read(liveSwipeFeedRepositoryProvider).clearCandidateCache();
    _loadGeneration++;
    state = state.copyWith(filters: filters, clearErrorMessage: true);
    await _persistFilters(filters);
    await _loadInitialFast(preferCache: false);
  }

  Future<void> applyFiltersDebounced(SwipeDiscoveryFilters filters) async {
    final seq = ++_filterDebounceSeq;
    _filtersDebounceTimer?.cancel();
    final completer = Completer<void>();
    _filtersDebounceTimer = Timer(_filtersDebounceDuration, () async {
      if (seq != _filterDebounceSeq) {
        if (!completer.isCompleted) completer.complete();
        return;
      }
      try {
        await applyFilters(filters);
      } finally {
        if (!completer.isCompleted) completer.complete();
      }
    });
    await completer.future;
  }

  Future<void> resetFilters() async {
    await applyFilters(SwipeDiscoveryFilters.defaults());
  }

  Future<void> clearRoleFilter() async {
    await applyFilters(state.filters.copyWith(clearRoleCategory: true));
  }

  Future<void> clearDistanceFilter() async {
    await applyFilters(
      state.filters.copyWith(
        maxDistanceKm: SwipeDiscoveryFilters.defaults().maxDistanceKm,
      ),
    );
  }

  Future<void> clearPayFilter() async {
    await applyFilters(state.filters.copyWith(minPay: 0, maxPay: 300));
  }

  Future<void> clearSkillsFilter() async {
    await applyFilters(state.filters.copyWith(clearSkills: true));
  }

  Future<void> clearAvailabilityFilter() async {
    await applyFilters(state.filters.copyWith(clearAvailabilityWindows: true));
  }

  Future<void> clearVisaStatusFilter() async {
    await applyFilters(state.filters.copyWith(clearVisaStatus: true));
  }

  Future<void> clearExperienceFilter() async {
    await applyFilters(state.filters.copyWith(clearExperienceLevel: true));
  }

  String? _initialLoadErrorMessage(Object error) {
    if (isFirestoreUnavailable(error)) {
      return null;
    }
    if (isFirestorePermissionDenied(error)) {
      return arg == SwipeDiscoveryMode.employerWorkers
          ? 'We couldn\'t load your worker feed. Tap Try again.'
          : 'We couldn\'t load your job feed. Tap Try again.';
    }
    return null;
  }

  Future<void> _persistFilters(SwipeDiscoveryFilters filters) async {
    final user = ref.read(authRepositoryProvider).getCurrentUser();
    if (user == null) return;
    try {
      await ref
          .read(swipeFilterPreferencesRepositoryProvider)
          .saveFilters(
            uid: user.uid,
            contextKey: _contextKey,
            filters: filters,
          );
    } catch (_) {}
  }

  void _logLiveTelemetry({
    required SwipeFeedPage page,
    required String context,
  }) {
    final isSlow =
        page.queryDurationMs >= live_geo.SwipeFeedRepository.slowQueryThresholdMs;
    final message =
        '[swipe_feed][$context] live=${page.items.length} '
        'ms=${page.queryDurationMs}';
    if (isSlow) {
      appLogger.w('$message SLOW_QUERY');
      return;
    }
    appLogger.d(message);
  }

  String get _contextKey => arg == SwipeDiscoveryMode.workerJobs
      ? _workerDiscoveryContextKey
      : _employerDiscoveryContextKey;
}
