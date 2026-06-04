import 'package:cloud_firestore/cloud_firestore.dart';

import 'swipe_profile_card_item.dart';

/// One paginated read from `swipe_feed/{userId}/items` (read-only, no joins).
class SwipeFeedBatch {
  const SwipeFeedBatch({
    required this.items,
    required this.lastDocument,
    required this.hasMore,
    required this.queryDurationMs,
  });

  final List<SwipeProfileCardItem> items;
  final DocumentSnapshot<Map<String, dynamic>>? lastDocument;
  final bool hasMore;
  final int queryDurationMs;
}
