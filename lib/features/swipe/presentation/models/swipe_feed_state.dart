import 'swipe_profile_card_item.dart';

class SwipeFeedState {
  const SwipeFeedState({
    required this.cards,
    required this.nextCursor,
    required this.hasMore,
    required this.isLoadingInitial,
    required this.isLoadingMore,
    required this.errorMessage,
    required this.submittedCardIds,
  });

  factory SwipeFeedState.initial() {
    return const SwipeFeedState(
      cards: [],
      nextCursor: 0,
      hasMore: true,
      isLoadingInitial: true,
      isLoadingMore: false,
      errorMessage: null,
      submittedCardIds: {},
    );
  }

  final List<SwipeProfileCardItem> cards;
  final int? nextCursor;
  final bool hasMore;
  final bool isLoadingInitial;
  final bool isLoadingMore;
  final String? errorMessage;
  final Set<String> submittedCardIds;

  bool get isEmpty => cards.isEmpty;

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
  }) {
    return SwipeFeedState(
      cards: cards ?? this.cards,
      nextCursor: clearNextCursor ? null : (nextCursor ?? this.nextCursor),
      hasMore: hasMore ?? this.hasMore,
      isLoadingInitial: isLoadingInitial ?? this.isLoadingInitial,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      errorMessage: clearErrorMessage ? null : (errorMessage ?? this.errorMessage),
      submittedCardIds: submittedCardIds ?? this.submittedCardIds,
    );
  }
}
