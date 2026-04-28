import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/ui/responsive_content.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../models/swipe_profile_card_item.dart';
import '../providers/swipe_action_providers.dart';
import '../providers/swipe_feed_providers.dart';
import '../widgets/swipe_card_stack.dart';

class SwipeDemoPage extends ConsumerStatefulWidget {
  const SwipeDemoPage({super.key});

  static const String routeName = 'swipe-demo';
  static const String routePath = '/worker/swipe-demo';

  @override
  ConsumerState<SwipeDemoPage> createState() => _SwipeDemoPageState();
}

class _SwipeDemoPageState extends ConsumerState<SwipeDemoPage> {
  String _statusText = 'Swipe right to accept, left to pass, up for priority.';

  @override
  Widget build(BuildContext context) {
    final feedState = ref.watch(swipeFeedControllerProvider);
    final feedController = ref.read(swipeFeedControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Discover')),
      body: ResponsiveContent(
        maxWidth: 1080,
        child: Column(
          children: [
            if (feedState.isLoadingInitial)
              const Expanded(
                child: Center(child: CircularProgressIndicator()),
              )
            else if (feedState.errorMessage != null && feedState.cards.isEmpty)
              Expanded(
                child: _SwipeErrorState(
                  message: feedState.errorMessage!,
                  onRetry: feedController.loadInitial,
                ),
              )
            else if (feedState.cards.isEmpty)
              const Expanded(
                child: Center(
                  child: Text('No cards available right now.'),
                ),
              )
            else
              Expanded(
                child: SwipeCardStack(
                  cards: feedState.cards,
                  onLike: (card, method) =>
                      _onDecision(card, SwipeDecision.like, method),
                  onPass: (card, method) =>
                      _onDecision(card, SwipeDecision.pass, method),
                  onPriority: (card, method) =>
                      _onDecision(card, SwipeDecision.priority, method),
                  onCardChanged: (card) {
                    setState(() {
                      _statusText = card == null
                          ? 'All cards completed.'
                          : 'Current card: ${card.title}';
                    });
                    if (card != null) {
                      feedController.prefetchIfNeeded(currentCardId: card.id);
                    }
                  },
                ),
              ),
            const SizedBox(height: 12),
            if (feedState.isLoadingMore) const LinearProgressIndicator(minHeight: 4),
            if (feedState.errorMessage != null && feedState.cards.isNotEmpty) ...[
              const SizedBox(height: 8),
              _InlineError(
                message: feedState.errorMessage!,
                onRetry: feedController.loadMore,
              ),
            ],
            const SizedBox(height: 8),
            Text(
              _statusText,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _onDecision(
    SwipeProfileCardItem card,
    SwipeDecision decision,
    SwipeInputMethod method,
  ) async {
    final feedController = ref.read(swipeFeedControllerProvider.notifier);
    final allowed = feedController.guardDuplicateSubmission(card.id);
    if (!allowed) {
      setState(() {
        _statusText = 'Skipped duplicate ${decision.name} for ${card.title}.';
      });
      return;
    }

    final authUser = ref.read(authRepositoryProvider).getCurrentUser();
    if (authUser != null) {
      await ref.read(swipeActionRepositoryProvider).saveSwipeAction(
            actorUid: authUser.uid,
            targetId: card.id,
            action: decision.name,
            sourceScreen: SwipeDemoPage.routePath,
            inputMethod: method.name,
          );
    }

    setState(() {
      _statusText = switch (decision) {
        SwipeDecision.like => 'Accepted ${card.title} (${method.name})',
        SwipeDecision.pass => 'Passed ${card.title} (${method.name})',
        SwipeDecision.priority => 'Priority on ${card.title} (${method.name})',
      };
    });
  }
}

class _SwipeErrorState extends StatelessWidget {
  const _SwipeErrorState({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 10),
          ElevatedButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}

class _InlineError extends StatelessWidget {
  const _InlineError({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(message)),
        TextButton(onPressed: onRetry, child: const Text('Retry')),
      ],
    );
  }
}
