import 'swipe_profile_card_item.dart';

class SwipeFeedPage {
  const SwipeFeedPage({
    required this.items,
    required this.nextCursor,
    required this.hasMore,
  });

  final List<SwipeProfileCardItem> items;
  final int? nextCursor;
  final bool hasMore;
}
