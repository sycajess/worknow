import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/swipe_feed_repository.dart';
import '../models/swipe_feed_state.dart';

final swipeFeedRepositoryProvider = Provider<SwipeFeedRepository>(
  (ref) => const SwipeFeedRepository(),
);

final swipeFeedControllerProvider =
    AutoDisposeNotifierProvider<SwipeFeedController, SwipeFeedState>(
  SwipeFeedController.new,
);

class SwipeFeedController extends AutoDisposeNotifier<SwipeFeedState> {
  static const int _pageSize = 3;

  @override
  SwipeFeedState build() {
    state = SwipeFeedState.initial();
    Future<void>.microtask(loadInitial);
    return state;
  }

  Future<void> loadInitial() async {
    state = state.copyWith(
      isLoadingInitial: true,
      isLoadingMore: false,
      clearErrorMessage: true,
      cards: [],
      nextCursor: 0,
      hasMore: true,
      submittedCardIds: <String>{},
    );
    try {
      final page = await ref.read(swipeFeedRepositoryProvider).fetchPage(
            cursor: 0,
            pageSize: _pageSize,
          );
      state = state.copyWith(
        cards: page.items,
        nextCursor: page.nextCursor,
        hasMore: page.hasMore,
        isLoadingInitial: false,
      );
    } catch (error) {
      state = state.copyWith(
        isLoadingInitial: false,
        errorMessage: 'Unable to load cards. Pull to retry.',
      );
    }
  }

  Future<void> prefetchIfNeeded({required String currentCardId}) async {
    final index = state.cards.indexWhere((c) => c.id == currentCardId);
    if (index == -1) return;
    final remaining = state.cards.length - index - 1;
    if (remaining > 1 || !state.hasMore || state.isLoadingMore) return;
    await loadMore();
  }

  Future<void> loadMore() async {
    final cursor = state.nextCursor;
    if (!state.hasMore || cursor == null || state.isLoadingMore) return;
    state = state.copyWith(isLoadingMore: true, clearErrorMessage: true);
    try {
      final page = await ref.read(swipeFeedRepositoryProvider).fetchPage(
            cursor: cursor,
            pageSize: _pageSize,
          );
      state = state.copyWith(
        cards: [...state.cards, ...page.items],
        nextCursor: page.nextCursor,
        hasMore: page.hasMore,
        isLoadingMore: false,
      );
    } catch (_) {
      state = state.copyWith(
        isLoadingMore: false,
        errorMessage: 'Unable to load more cards. Tap retry.',
      );
    }
  }

  bool guardDuplicateSubmission(String cardId) {
    if (state.submittedCardIds.contains(cardId)) {
      return false;
    }
    state = state.copyWith(
      submittedCardIds: {...state.submittedCardIds, cardId},
    );
    return true;
  }
}
