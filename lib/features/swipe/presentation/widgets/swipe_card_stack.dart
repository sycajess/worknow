import 'dart:ui';

import 'package:flutter/material.dart';

import '../models/swipe_profile_card_item.dart';
import 'swipe_profile_card.dart';

enum SwipeDecision {
  like,
  pass,
  priority;
}

enum SwipeInputMethod {
  gesture,
  button;
}

class SwipeCardStack extends StatefulWidget {
  const SwipeCardStack({
    required this.cards,
    required this.onLike,
    required this.onPass,
    required this.onPriority,
    required this.onCardChanged,
    super.key,
  });

  final List<SwipeProfileCardItem> cards;
  final void Function(SwipeProfileCardItem card, SwipeInputMethod method) onLike;
  final void Function(SwipeProfileCardItem card, SwipeInputMethod method) onPass;
  final void Function(SwipeProfileCardItem card, SwipeInputMethod method) onPriority;
  final ValueChanged<SwipeProfileCardItem?> onCardChanged;

  @override
  State<SwipeCardStack> createState() => _SwipeCardStackState();
}

class _SwipeCardStackState extends State<SwipeCardStack>
    with SingleTickerProviderStateMixin {
  static const double _dismissThreshold = 120;
  static const double _verticalDismissThreshold = 110;

  late final AnimationController _animationController;
  Animation<Offset>? _slideOutAnimation;

  int _currentIndex = 0;
  Offset _dragOffset = Offset.zero;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    )..addListener(() {
        final anim = _slideOutAnimation;
        if (anim != null) {
          setState(() {
            _dragOffset = anim.value;
          });
        }
      });
    _notifyCardChanged();
  }

  @override
  void didUpdateWidget(covariant SwipeCardStack oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.cards != widget.cards && _currentIndex >= widget.cards.length) {
      _currentIndex = widget.cards.isEmpty ? 0 : widget.cards.length - 1;
      _notifyCardChanged();
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.cards.isEmpty || _currentIndex >= widget.cards.length) {
      return const _SwipeEmptyState();
    }

    final topCard = widget.cards[_currentIndex];
    final nextCard = (_currentIndex + 1 < widget.cards.length)
        ? widget.cards[_currentIndex + 1]
        : null;

    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = constraints.maxWidth.clamp(300.0, 560.0);
        final cardHeight = (constraints.maxHeight * 0.72).clamp(380.0, 560.0);
        final backCardHeight = (cardHeight * 0.94).clamp(360.0, 530.0);

        return Column(
          children: [
            Expanded(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  if (nextCard != null)
                    Transform.scale(
                      scale: 0.96,
                      child: Transform.translate(
                        offset: const Offset(0, 12),
                        child: Opacity(
                          opacity: 0.72,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(24),
                            child: BackdropFilter(
                              filter: ImageFilter.blur(sigmaX: 1.8, sigmaY: 1.8),
                              child: SizedBox(
                                width: cardWidth,
                                height: backCardHeight,
                                child: SwipeProfileCard(item: nextCard),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  GestureDetector(
                    onPanUpdate: _onPanUpdate,
                    onPanEnd: _onPanEnd,
                    child: Transform.translate(
                      offset: _dragOffset,
                      child: Transform.rotate(
                        angle: _dragOffset.dx / 1000,
                        child: SizedBox(
                          width: cardWidth,
                          height: cardHeight,
                          child: Stack(
                            children: [
                              SwipeProfileCard(item: topCard),
                              _SwipeDecisionOverlay(dragOffset: _dragOffset),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _currentCard == null
                    ? null
                    : () => _animateCardOut(
                          SwipeDecision.pass,
                          SwipeInputMethod.button,
                        ),
                icon: const Icon(Icons.close),
                label: const Text('Pass'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _currentCard == null
                    ? null
                    : () => _animateCardOut(
                          SwipeDecision.priority,
                          SwipeInputMethod.button,
                        ),
                icon: const Icon(Icons.bolt),
                label: const Text('Priority'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _currentCard == null
                    ? null
                    : () => _animateCardOut(
                          SwipeDecision.like,
                          SwipeInputMethod.button,
                        ),
                icon: const Icon(Icons.favorite),
                label: const Text('Like'),
              ),
            ),
          ],
        ),
          ],
        );
      },
    );
  }

  void _onPanUpdate(DragUpdateDetails details) {
    setState(() {
      _dragOffset += details.delta;
    });
  }

  void _onPanEnd(DragEndDetails details) {
    final dx = _dragOffset.dx;
    final dy = _dragOffset.dy;
    if (dy < -_verticalDismissThreshold) {
      _animateCardOut(SwipeDecision.priority, SwipeInputMethod.gesture);
      return;
    }

    if (dx.abs() < _dismissThreshold) {
      _animateBackToCenter();
      return;
    }

    final decision = dx > 0 ? SwipeDecision.like : SwipeDecision.pass;
    _animateCardOut(decision, SwipeInputMethod.gesture);
  }

  void _animateBackToCenter() {
    _slideOutAnimation = Tween<Offset>(
      begin: _dragOffset,
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animationController, curve: Curves.easeOut));

    _animationController
      ..reset()
      ..forward();
  }

  void _animateCardOut(SwipeDecision decision, SwipeInputMethod method) {
    if (_currentCard == null) {
      return;
    }
    final endDx = switch (decision) {
      SwipeDecision.like => 600.0,
      SwipeDecision.pass => -600.0,
      SwipeDecision.priority => 0.0,
    };
    final endDy = decision == SwipeDecision.priority ? -620.0 : _dragOffset.dy;
    _slideOutAnimation = Tween<Offset>(
      begin: _dragOffset,
      end: Offset(endDx, endDy),
    ).animate(CurvedAnimation(parent: _animationController, curve: Curves.easeIn));

    _animationController
      ..reset()
      ..forward().whenComplete(() {
        final card = widget.cards[_currentIndex];
        if (decision == SwipeDecision.like) {
          widget.onLike(card, method);
        } else if (decision == SwipeDecision.pass) {
          widget.onPass(card, method);
        } else {
          widget.onPriority(card, method);
        }
        setState(() {
          _currentIndex++;
          _dragOffset = Offset.zero;
          _slideOutAnimation = null;
        });
        _notifyCardChanged();
      });
  }

  SwipeProfileCardItem? get _currentCard {
    if (widget.cards.isEmpty || _currentIndex >= widget.cards.length) {
      return null;
    }
    return widget.cards[_currentIndex];
  }

  void _notifyCardChanged() {
    final next = (_currentIndex < widget.cards.length) ? widget.cards[_currentIndex] : null;
    widget.onCardChanged(next);
  }
}

class _SwipeDecisionOverlay extends StatelessWidget {
  const _SwipeDecisionOverlay({required this.dragOffset});

  final Offset dragOffset;

  @override
  Widget build(BuildContext context) {
    String? label;
    Color color = const Color(0xFF0F172A);
    Alignment alignment = Alignment.center;

    if (dragOffset.dy < -48) {
      label = 'PRIORITY';
      color = const Color(0xFF7C3AED);
      alignment = Alignment.topCenter;
    } else if (dragOffset.dx > 38) {
      label = 'ACCEPT';
      color = const Color(0xFF16A34A);
      alignment = Alignment.centerLeft;
    } else if (dragOffset.dx < -38) {
      label = 'PASS';
      color = const Color(0xFFDC2626);
      alignment = Alignment.centerRight;
    }

    if (label == null) return const SizedBox.shrink();

    return Align(
      alignment: alignment,
      child: Container(
        margin: const EdgeInsets.all(18),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: color.withValues(alpha: 0.55)),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.8,
          ),
        ),
      ),
    );
  }
}

class _SwipeEmptyState extends StatelessWidget {
  const _SwipeEmptyState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text('No more cards'),
    );
  }
}
