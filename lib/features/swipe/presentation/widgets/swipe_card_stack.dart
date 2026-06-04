import 'dart:math' as math;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import '../../../../core/ui/worknow_snackbar.dart';

import '../models/swipe_profile_card_item.dart'
    show SwipeProfileCardItem, SwipeReadyNowBadge;
import 'banani_swipe_discovery_card.dart';
import 'swipe_job_discovery_view.dart';
import 'swipe_profile_card.dart';

enum SwipeDecision { like, pass }

enum SwipeInputMethod { gesture, button }

class SwipeCardStack extends StatefulWidget {
  const SwipeCardStack({
    required this.cards,
    required this.onLike,
    required this.onPass,
    required this.onCardChanged,
    this.onSave,
    this.onViewReviews,
    this.onInfoPress,
    this.onUndoLast,
    this.isCardSaved,
    this.heroSectionFlex = 11,
    this.detailSectionFlex = 10,
    this.detailBottomPadding = 88,
    this.actionBarBottomGap = 6,
    this.dockBelowCard = false,
    this.readyNowBadge = SwipeReadyNowBadge.jobHiring,
    this.onlyShowAvailableFields = false,
    this.heroImageAlignment = Alignment.center,
    this.useBananiFullBleed = true,
    this.isEmployerFlow = false,
    super.key,
  });

  final List<SwipeProfileCardItem> cards;
  final int heroSectionFlex;
  final int detailSectionFlex;
  final double detailBottomPadding;
  /// Gap between the pass/like dock and the bottom of this stack (above nav).
  final double actionBarBottomGap;
  /// When true, the dock sits below the card (not over the About section).
  final bool dockBelowCard;
  final SwipeReadyNowBadge readyNowBadge;
  final bool onlyShowAvailableFields;
  final Alignment heroImageAlignment;
  final bool useBananiFullBleed;
  final bool isEmployerFlow;
  final void Function(SwipeProfileCardItem card, SwipeInputMethod method)
  onLike;
  final void Function(SwipeProfileCardItem card, SwipeInputMethod method)
  onPass;
  final void Function(SwipeProfileCardItem card)? onSave;
  final ValueChanged<SwipeProfileCardItem?> onCardChanged;
  final ValueChanged<SwipeProfileCardItem>? onViewReviews;
  final ValueChanged<SwipeProfileCardItem>? onInfoPress;
  final VoidCallback? onUndoLast;
  final bool Function(SwipeProfileCardItem card)? isCardSaved;

  @override
  State<SwipeCardStack> createState() => _SwipeCardStackState();
}

class _SwipeCardStackState extends State<SwipeCardStack>
    with SingleTickerProviderStateMixin {
  static const double _dismissThreshold = 120;
  static const int _precacheAheadCount = 6;
  static const Duration _stackMotion = Duration(milliseconds: 280);
  static const double _actionBarHeight = 88;

  late final AnimationController _slideController;
  Animation<Offset>? _slideOutAnimation;

  int _currentIndex = 0;
  Offset _dragOffset = Offset.zero;
  bool _isAnimatingOut = false;

  @override
  void initState() {
    super.initState();
    _slideController = AnimationController(
      vsync: this,
      duration: _stackMotion,
    )..addListener(() {
        final anim = _slideOutAnimation;
        if (anim != null && mounted) {
          setState(() => _dragOffset = anim.value);
        }
      });
    _notifyCardChanged();
    WidgetsBinding.instance.addPostFrameCallback((_) => _precacheAroundIndex(0));
  }

  @override
  void didUpdateWidget(covariant SwipeCardStack oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.cards.isEmpty) {
      if (_currentIndex != 0) {
        setState(() => _currentIndex = 0);
      }
      return;
    }
    if (_currentIndex >= widget.cards.length) {
      setState(() => _currentIndex = widget.cards.length - 1);
      _notifyCardChanged();
    } else if (oldWidget.cards.length > widget.cards.length &&
        _currentIndex < oldWidget.cards.length) {
      final priorTopId = oldWidget.cards[_currentIndex].id;
      if (!widget.cards.any((c) => c.id == priorTopId)) {
        // Parent removed the visible card; successor is now at [_currentIndex].
        _notifyCardChanged();
      }
    }
    if (widget.cards.isNotEmpty &&
        oldWidget.cards.isNotEmpty &&
        widget.cards.length > oldWidget.cards.length &&
        widget.cards.first.id != oldWidget.cards.first.id) {
      if (_currentIndex != 0) {
        setState(() => _currentIndex = 0);
      }
      _notifyCardChanged();
    }
    if (oldWidget.cards != widget.cards) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _precacheAroundIndex(_currentIndex),
      );
    }
  }

  @override
  void dispose() {
    _slideController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.cards.isEmpty || _currentIndex >= widget.cards.length) {
      return const _SwipeEmptyState();
    }

    final topCard = widget.cards[_currentIndex];
    final nextCard = _currentIndex + 1 < widget.cards.length
        ? widget.cards[_currentIndex + 1]
        : null;
    final enabled = _currentCard != null;
    final rotation = _dragOffset.dx / 2000;

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxW = constraints.maxWidth.clamp(0.0, double.infinity);
        final cardWidth = maxW > 520 ? 520.0 : maxW;
        final maxHeight = constraints.maxHeight.clamp(0.0, double.infinity);
        final dockGap = widget.dockBelowCard
            ? widget.actionBarBottomGap
            : 0.0;
        final cardHeight = widget.dockBelowCard
            ? (maxHeight - _actionBarHeight - dockGap).clamp(0.0, double.infinity)
            : maxHeight;
        // Negative [actionBarBottomGap] extends the dock below the card; grow the
        // stack so it is not clipped (otherwise the hero shows through on top).
        final dockBleed = widget.dockBelowCard
            ? 0.0
            : math.max(0.0, -widget.actionBarBottomGap);
        final dockBottom = widget.actionBarBottomGap + dockBleed;
        final stackHeight = cardHeight + dockBleed;

        BananiSwipeDiscoveryCard discoveryCard(
          SwipeProfileCardItem item, {
          required bool showActionDock,
        }) {
          return BananiSwipeDiscoveryCard(
            item: item,
            isEmployerFlow: widget.isEmployerFlow,
            readyNowBadge: widget.readyNowBadge,
            enabled: enabled,
            showActionDock: showActionDock,
            onPass: enabled
                ? () => _commitDecision(
                    SwipeDecision.pass,
                    SwipeInputMethod.button,
                  )
                : null,
            onLike: enabled
                ? () => _commitDecision(
                    SwipeDecision.like,
                    SwipeInputMethod.button,
                  )
                : null,
            onRewind: enabled && widget.onUndoLast != null
                ? widget.onUndoLast
                : null,
            onBoost: widget.onInfoPress != null
                ? () => widget.onInfoPress!(item)
                : null,
            onSave: enabled
                ? () {
                    if (widget.onSave != null) {
                      widget.onSave!(item);
                    } else {
                      _showSavedSnack(item);
                    }
                  }
                : null,
            isSaved: widget.isCardSaved?.call(item) ?? false,
            onInfoPress: widget.onInfoPress != null
                ? () => widget.onInfoPress!(item)
                : null,
            onViewReviews: widget.onViewReviews != null
                ? () => widget.onViewReviews!(item)
                : null,
          );
        }

        Widget legacyDiscoveryCard(SwipeProfileCardItem item) {
          return SwipeJobDiscoveryView(
            item: item,
            onViewReviews: widget.onViewReviews,
            heroSectionFlex: widget.heroSectionFlex,
            detailSectionFlex: widget.detailSectionFlex,
            detailBottomPadding: widget.detailBottomPadding,
            readyNowBadge: widget.readyNowBadge,
            onlyShowAvailableFields: widget.onlyShowAvailableFields,
            heroImageAlignment: widget.heroImageAlignment,
          );
        }

        Widget discoveryCardBody(SwipeProfileCardItem item) {
          if (widget.useBananiFullBleed) {
            return discoveryCard(item, showActionDock: false);
          }
          return legacyDiscoveryCard(item);
        }

        Widget bananiActionDock(SwipeProfileCardItem item) {
          return BananiSwipeActionDock(
            isEmployerFlow: widget.isEmployerFlow,
            enabled: enabled,
            onPass: enabled
                ? () => _commitDecision(
                    SwipeDecision.pass,
                    SwipeInputMethod.button,
                  )
                : null,
            onLike: enabled
                ? () => _commitDecision(
                    SwipeDecision.like,
                    SwipeInputMethod.button,
                  )
                : null,
            onRewind: enabled && widget.onUndoLast != null
                ? widget.onUndoLast
                : null,
            onBoost: widget.onInfoPress != null
                ? () => widget.onInfoPress!(item)
                : null,
            onSave: enabled
                ? () {
                    if (widget.onSave != null) {
                      widget.onSave!(item);
                    } else {
                      _showSavedSnack(item);
                    }
                  }
                : null,
            isSaved: widget.isCardSaved?.call(item) ?? false,
            onViewReviews: widget.onViewReviews != null
                ? () => widget.onViewReviews!(item)
                : null,
          );
        }

        Widget draggableCard(SwipeProfileCardItem item) {
          return GestureDetector(
            onPanUpdate: (details) {
              if (_isAnimatingOut) return;
              setState(() => _dragOffset += details.delta);
            },
            onPanEnd: _onPanEnd,
            child: Transform.translate(
              offset: _dragOffset,
              child: Transform.rotate(
                angle: rotation,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    discoveryCardBody(item),
                    SwipeDecisionOverlay(dragOffset: _dragOffset),
                  ],
                ),
              ),
            ),
          );
        }

        Widget cardStack() {
          if (widget.useBananiFullBleed) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Stack(
                    clipBehavior: Clip.hardEdge,
                    fit: StackFit.expand,
                    children: [
                      if (nextCard != null)
                        Opacity(
                          opacity: 0.55,
                          child: discoveryCardBody(nextCard),
                        ),
                      draggableCard(topCard),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                bananiActionDock(topCard),
              ],
            );
          }

          return Stack(
            clipBehavior: Clip.hardEdge,
            fit: StackFit.expand,
            children: [
              if (nextCard != null)
                Opacity(
                  opacity: 0.55,
                  child: legacyDiscoveryCard(nextCard),
                ),
              draggableCard(topCard),
            ],
          );
        }

        Widget actionBar() {
          if (widget.useBananiFullBleed) {
            return const SizedBox.shrink();
          }
          return SizedBox(
            width: cardWidth,
            height: _actionBarHeight,
            child: SwipeJobActionBar(
              enabled: enabled,
              onPass: enabled
                  ? () => _commitDecision(
                      SwipeDecision.pass,
                      SwipeInputMethod.button,
                    )
                  : null,
              onSave: enabled && widget.onSave != null
                  ? () => widget.onSave!(topCard)
                  : enabled
                  ? () => _showSavedSnack(topCard)
                  : null,
              onLike: enabled
                  ? () => _commitDecision(
                      SwipeDecision.like,
                      SwipeInputMethod.button,
                    )
                  : null,
            ),
          );
        }

        if (widget.dockBelowCard || widget.useBananiFullBleed) {
          return Column(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: SizedBox(
                    width: cardWidth,
                    child: cardStack(),
                  ),
                ),
              ),
              if (!widget.useBananiFullBleed) ...[
                SizedBox(height: dockGap),
                Center(child: actionBar()),
              ],
            ],
          );
        }

        return OverflowBox(
          maxHeight: stackHeight,
          alignment: Alignment.topCenter,
          child: SizedBox(
            height: stackHeight,
            width: constraints.maxWidth,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.bottomCenter,
              children: [
                Align(
                  alignment: Alignment.topCenter,
                  child: SizedBox(
                    width: cardWidth,
                    height: cardHeight,
                    child: cardStack(),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: dockBottom,
                  child: Center(
                    child: Material(
                      type: MaterialType.transparency,
                      elevation: 12,
                      child: actionBar(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showSavedSnack(SwipeProfileCardItem card) {
    widget.onSave?.call(card);
    if (!mounted) return;
    context.showWorkNowSnackBar(
      'Saved "${card.title}"',
      variant: WorkNowSnackBarVariant.success,
      duration: const Duration(seconds: 2),
    );
  }

  void _onPanEnd(DragEndDetails details) {
    if (_isAnimatingOut) return;
    final dx = _dragOffset.dx;
    if (dx.abs() < _dismissThreshold) {
      _animateBackToCenter();
      return;
    }
    _commitDecision(
      dx > 0 ? SwipeDecision.like : SwipeDecision.pass,
      SwipeInputMethod.gesture,
    );
  }

  void _animateBackToCenter() {
    _slideOutAnimation = Tween<Offset>(begin: _dragOffset, end: Offset.zero)
        .animate(
          CurvedAnimation(parent: _slideController, curve: Curves.elasticOut),
        );
    _slideController
      ..reset()
      ..forward().whenComplete(() {
        if (mounted) {
          setState(() {
            _dragOffset = Offset.zero;
            _slideOutAnimation = null;
          });
        }
      });
  }

  void _commitDecision(SwipeDecision decision, SwipeInputMethod method) {
    if (_currentCard == null || _isAnimatingOut) return;
    _isAnimatingOut = true;

    if (method == SwipeInputMethod.button) {
      _dragOffset = Offset.zero;
    }

    final endDx = switch (decision) {
      SwipeDecision.like => 700.0,
      SwipeDecision.pass => -700.0,
    };

    _slideOutAnimation = Tween<Offset>(
      begin: _dragOffset,
      end: Offset(endDx, _dragOffset.dy),
    ).animate(
      CurvedAnimation(parent: _slideController, curve: Curves.easeInBack),
    );

    _slideController
      ..reset()
      ..forward().whenComplete(() {
        if (!mounted) return;
        final index = _currentIndex.clamp(0, widget.cards.length - 1);
        final card = widget.cards[index];
        if (decision == SwipeDecision.like) {
          widget.onLike(card, method);
        } else {
          widget.onPass(card, method);
        }
        // Parent removes [card]; next card slides into [_currentIndex].
        setState(() {
          _dragOffset = Offset.zero;
          _slideOutAnimation = null;
          _isAnimatingOut = false;
        });
        _notifyCardChanged();
        _precacheAroundIndex(_currentIndex);
      });
  }

  SwipeProfileCardItem? get _currentCard {
    if (widget.cards.isEmpty || _currentIndex >= widget.cards.length) {
      return null;
    }
    return widget.cards[_currentIndex];
  }

  void _notifyCardChanged() {
    final next = _currentIndex < widget.cards.length
        ? widget.cards[_currentIndex]
        : null;
    widget.onCardChanged(next);
  }

  void _precacheAroundIndex(int index) {
    if (!mounted || widget.cards.isEmpty) return;
    final end = (index + _precacheAheadCount < widget.cards.length - 1)
        ? index + _precacheAheadCount
        : widget.cards.length - 1;
    for (var i = index; i <= end; i++) {
      final c = widget.cards[i];
      final imageUrl = c.imageUrl?.trim();
      if (imageUrl == null || imageUrl.isEmpty) continue;
      if (imageUrl.startsWith('gs://')) continue;
      if (kIsWeb && imageUrl.contains('firebasestorage.googleapis.com')) {
        continue;
      }
      precacheImage(NetworkImage(imageUrl), context);
    }
  }
}

class _SwipeEmptyState extends StatelessWidget {
  const _SwipeEmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFF5C542).withValues(alpha: 0.1),
              border: Border.all(
                color: const Color(0xFFF5C542).withValues(alpha: 0.2),
              ),
            ),
            child: const Icon(
              Icons.search_off_rounded,
              color: Color(0xFFF5C542),
              size: 44,
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'You\'re all caught up!',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: Color(0xFFF7F7FB),
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Check back later for new matches',
            style: TextStyle(
              fontSize: 14,
              color: Color(0xFF94A3B8),
            ),
          ),
        ],
      ),
    );
  }
}
