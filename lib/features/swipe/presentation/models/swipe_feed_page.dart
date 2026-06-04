import 'swipe_profile_card_item.dart';

class SwipeFeedPage {
  const SwipeFeedPage({
    required this.items,
    required this.nextCursor,
    required this.hasMore,
    required this.scannedCount,
    required this.filteredCount,
    required this.queryDurationMs,
  });

  final List<SwipeProfileCardItem> items;
  final int? nextCursor;
  final bool hasMore;
  final int scannedCount;
  final int filteredCount;
  final int queryDurationMs;
}

