import 'swipe_profile_card_item.dart';
import '../widgets/swipe_card_stack.dart';

/// One-step undo snapshot for the active swipe deck.
class SwipeDeckUndoEntry {
  const SwipeDeckUndoEntry({
    required this.card,
    required this.decision,
    this.targetUid,
    this.jobId,
  });

  final SwipeProfileCardItem card;
  final SwipeDecision decision;
  final String? targetUid;
  final String? jobId;
}
