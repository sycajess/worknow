import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/swipe_profile_card_item.dart';
import 'swipe_card_stack.dart' show SwipeDecision, SwipeInputMethod;
import 'swipe_profile_card.dart';

/// Horizontal swipe stack for worker profile cards (employer discover).
class SwipeProfileCardStack extends StatefulWidget {
  const SwipeProfileCardStack({
    required this.cards,
    required this.onLike,
    required this.onPass,
    required this.onCardChanged,
    this.onSave,
    this.onViewReviews,
    super.key,
  });

  final List<SwipeProfileCardItem> cards;
  final void Function(SwipeProfileCardItem card, SwipeInputMethod method)
      onLike;
  final void Function(SwipeProfileCardItem card, SwipeInputMethod method)
      onPass;
  final void Function(SwipeProfileCardItem card)? onSave;
  final ValueChanged<SwipeProfileCardItem?> onCardChanged;
  final ValueChanged<SwipeProfileCardItem>? onViewReviews;

  @override
  State<SwipeProfileCardStack> createState() => _SwipeProfileCardStackState();
}

class _SwipeProfileCardStackState extends State<SwipeProfileCardStack>
    with SingleTickerProviderStateMixin {
  static const double _dismissThreshold = 130;
  static const Duration _stackMotion = Duration(milliseconds: 260);
  static const double _actionBarHeight = 72;
  static const double _actionBarGap = 8;
  late final AnimationController _animationController;
  Animation<Offset>? _slideOutAnimation;

  int _currentIndex = 0;
  Offset _dragOffset = Offset.zero;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: _stackMotion,
    )..addListener(() {
        final anim = _slideOutAnimation;
        if (anim != null) setState(() => _dragOffset = anim.value);
      });
    _notifyCardChanged();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant SwipeProfileCardStack oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.cards.isEmpty) {
      if (_currentIndex != 0) {
        setState(() => _currentIndex = 0);
      }
      return;
    }
    if (_currentIndex >= widget.cards.length) {
      setState(() => _currentIndex = 0);
      _notifyCardChanged();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.cards.isEmpty) {
      return const SizedBox.shrink();
    }
    if (_currentIndex >= widget.cards.length) {
      return const _ProfileStackCaughtUp();
    }

    final topCard = widget.cards[_currentIndex];
    final nextCard = _currentIndex + 1 < widget.cards.length
        ? widget.cards[_currentIndex + 1]
        : null;
    final rotation = _dragOffset.dx / 1800;
    final enabled = _currentCard != null;

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxHeight = constraints.maxHeight;
        if (!maxHeight.isFinite || maxHeight <= _actionBarHeight + _actionBarGap) {
          return const SizedBox.shrink();
        }

        final width = constraints.maxWidth;
        final cardWidth = width.isFinite ? width.clamp(280.0, 520.0) : 520.0;
        Widget cardStack(BoxConstraints slot) {
          final slotW = math.min(cardWidth, slot.maxWidth);
          var slotH = slotW * 4 / 3;
          if (slotH > slot.maxHeight) {
            slotH = slot.maxHeight;
          }
          final slotWidth = slotH * 3 / 4;

          return Center(
            child: SizedBox(
              width: slotWidth,
              height: slotH,
              child: Stack(
                clipBehavior: Clip.hardEdge,
                fit: StackFit.expand,
                children: [
                  if (nextCard != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Opacity(
                        opacity: 0.5,
                        child: SwipeProfileCard(item: nextCard),
                      ),
                    ),
                  GestureDetector(
                    onPanUpdate: (d) =>
                        setState(() => _dragOffset += d.delta),
                    onPanEnd: _onPanEnd,
                    child: Transform.translate(
                      offset: _dragOffset,
                      child: Transform.rotate(
                        angle: rotation,
                        child: Stack(
                          clipBehavior: Clip.hardEdge,
                          fit: StackFit.expand,
                          children: [
                            SwipeProfileCard(
                              item: topCard,
                              onViewReviews: widget.onViewReviews,
                            ),
                            SwipeDecisionOverlay(dragOffset: _dragOffset),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return SizedBox(
          height: maxHeight,
          width: double.infinity,
          child: Column(
            children: [
              Expanded(
                child: LayoutBuilder(
                  builder: (context, slot) => cardStack(slot),
                ),
              ),
              Center(
                child: SizedBox(
                width: cardWidth,
                height: _actionBarHeight,
                child: SwipeJobActionBar(
                  enabled: enabled,
                  onPass: enabled
                      ? () => _animateOut(
                            SwipeDecision.pass,
                            SwipeInputMethod.button,
                          )
                      : null,
                  onSave: enabled && widget.onSave != null
                      ? () => widget.onSave!(topCard)
                      : null,
                  onLike: enabled
                      ? () => _animateOut(
                            SwipeDecision.like,
                            SwipeInputMethod.button,
                          )
                      : null,
                ),
              ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _onPanEnd(DragEndDetails details) {
    final dx = _dragOffset.dx;
    if (dx.abs() < _dismissThreshold) {
      _animateBack();
      return;
    }
    _animateOut(
      dx > 0 ? SwipeDecision.like : SwipeDecision.pass,
      SwipeInputMethod.gesture,
    );
  }

  void _animateBack() {
    _slideOutAnimation = Tween<Offset>(begin: _dragOffset, end: Offset.zero)
        .animate(CurvedAnimation(
          parent: _animationController,
          curve: Curves.elasticOut,
        ));
    _animationController
      ..reset()
      ..forward();
  }

  void _animateOut(SwipeDecision decision, SwipeInputMethod method) {
    if (_currentCard == null) return;
    if (method == SwipeInputMethod.button) {
      _dragOffset = Offset.zero;
    }
    final endDx = decision == SwipeDecision.like ? 800.0 : -800.0;
    _slideOutAnimation = Tween<Offset>(
      begin: _dragOffset,
      end: Offset(endDx, _dragOffset.dy),
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInBack,
    ));
    _animationController
      ..reset()
      ..forward().whenComplete(() {
        final card = widget.cards[_currentIndex];
        if (decision == SwipeDecision.like) {
          widget.onLike(card, method);
        } else {
          widget.onPass(card, method);
        }
        setState(() {
          _currentIndex++;
          _dragOffset = Offset.zero;
          _slideOutAnimation = null;
        });
        _notifyCardChanged();
      });
  }

  SwipeProfileCardItem? get _currentCard =>
      _currentIndex < widget.cards.length ? widget.cards[_currentIndex] : null;

  void _notifyCardChanged() {
    widget.onCardChanged(
      _currentIndex < widget.cards.length ? widget.cards[_currentIndex] : null,
    );
  }
}

class _ProfileStackCaughtUp extends StatelessWidget {
  const _ProfileStackCaughtUp();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          'You\'re all caught up for now. New profiles will appear here as they join.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ),
    );
  }
}
