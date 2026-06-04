import 'swipe_deck_undo_entry.dart';
import 'swipe_profile_card_item.dart';
import 'swipe_discovery_filters.dart';

class SwipeFeedState {
  const SwipeFeedState({
    required this.cards,
    required this.nextCursor,
    required this.hasMore,
    required this.isLoadingInitial,
    required this.isLoadingMore,
    required this.errorMessage,
    required this.submittedCardIds,
    required this.savedCardIds,
    required this.filters,
    this.lastUndo,
  });

  factory SwipeFeedState.initial() {
    return SwipeFeedState(
      cards: const [],
      nextCursor: 0,
      hasMore: true,
      isLoadingInitial: false,
      isLoadingMore: false,
      errorMessage: null,
      submittedCardIds: const {},
      savedCardIds: const {},
      filters: SwipeDiscoveryFilters.defaults(),
    );
  }

  final List<SwipeProfileCardItem> cards;
  final int? nextCursor;
  final bool hasMore;
  final bool isLoadingInitial;
  final bool isLoadingMore;
  final String? errorMessage;
  /// Job/worker ids removed from the active deck (liked or passed this session).
  final Set<String> submittedCardIds;
  /// Bookmarked ids — does not remove cards from the deck.
  final Set<String> savedCardIds;
  final SwipeDiscoveryFilters filters;
  final SwipeDeckUndoEntry? lastUndo;

  bool get isEmpty => cards.isEmpty;

  bool get canUndo => lastUndo != null;

  bool isSaved(String cardId) => savedCardIds.contains(cardId.trim());

  SwipeFeedState copyWith({
    List<SwipeProfileCardItem>? cards,
    int? nextCursor,
    bool clearNextCursor = false,
    bool? hasMore,
    bool? isLoadingInitial,
    bool? isLoadingMore,
    String? errorMessage,
    bool clearErrorMessage = false,
    Set<String>? submittedCardIds,
    bool clearSubmittedCardIds = false,
    Set<String>? savedCardIds,
    SwipeDiscoveryFilters? filters,
    SwipeDeckUndoEntry? lastUndo,
    bool clearLastUndo = false,
  }) {
    return SwipeFeedState(
      cards: cards ?? this.cards,
      nextCursor: clearNextCursor ? null : (nextCursor ?? this.nextCursor),
      hasMore: hasMore ?? this.hasMore,
      isLoadingInitial: isLoadingInitial ?? this.isLoadingInitial,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      errorMessage: clearErrorMessage ? null : (errorMessage ?? this.errorMessage),
      submittedCardIds: clearSubmittedCardIds
          ? const {}
          : (submittedCardIds ?? this.submittedCardIds),
      savedCardIds: savedCardIds ?? this.savedCardIds,
      filters: filters ?? this.filters,
      lastUndo: clearLastUndo ? null : (lastUndo ?? this.lastUndo),
    );
  }
}
