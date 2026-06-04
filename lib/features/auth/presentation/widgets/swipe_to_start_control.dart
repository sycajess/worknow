import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';

import '../../../../core/theme/banani_typography.dart';
import '../../../../core/theme/worknow_banani_palette.dart';

/// Banani MobileLandingSwipe swipe pill (`max-w-[320px]`, 72px track).
class SwipeToStartControl extends StatefulWidget {
  const SwipeToStartControl({
    super.key,
    required this.onComplete,
    this.enabled = true,
  });

  final VoidCallback onComplete;
  final bool enabled;

  static const Key trackKey = Key('swipe_to_start_track');

  static const double trackHeight = 72;
  static const double thumbSize = 60;
  static const double maxTrackWidth = 320;

  @override
  State<SwipeToStartControl> createState() => SwipeToStartControlState();
}

@visibleForTesting
class SwipeToStartControlState extends State<SwipeToStartControl>
    with SingleTickerProviderStateMixin {
  double _dragOffset = 0;
  double _maxDrag = 0;
  bool _completed = false;

  late final AnimationController _pulseController;
  late final Animation<double> _pulse;

  static const double _padding = 6;
  static const Color _lightBlue = Color(0xFF38BDF8);

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
    _pulse = Tween<double>(begin: 0.65, end: 1).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  double get _progress =>
      _maxDrag <= 0 ? 0 : (_dragOffset / _maxDrag).clamp(0.0, 1.0);

  void _refreshDragExtent(double trackWidth) {
    _maxDrag = math.max(
      0,
      trackWidth - SwipeToStartControl.thumbSize - _padding * 2,
    );
  }

  @visibleForTesting
  void completeSwipeForTest() {
    if (_completed || !widget.enabled) {
      return;
    }
    _refreshDragExtent(SwipeToStartControl.maxTrackWidth);
    setState(() {
      _dragOffset = _maxDrag;
      _completed = true;
    });
    _pulseController.stop();
    widget.onComplete();
  }

  Future<void> _snapBack() async {
    final start = _dragOffset;
    const duration = Duration(milliseconds: 300);
    final clock = Stopwatch()..start();
    while (mounted && clock.elapsed < duration) {
      final t = Curves.easeOutCubic.transform(
        (clock.elapsedMilliseconds / duration.inMilliseconds).clamp(0.0, 1.0),
      );
      setState(() => _dragOffset = start * (1 - t));
      await Future<void>.delayed(const Duration(milliseconds: 16));
    }
    if (mounted) {
      setState(() => _dragOffset = 0);
    }
  }

  Future<void> _snapToEnd() async {
    final start = _dragOffset;
    const duration = Duration(milliseconds: 160);
    final clock = Stopwatch()..start();
    while (mounted && clock.elapsed < duration) {
      final t = Curves.easeOutCubic.transform(
        (clock.elapsedMilliseconds / duration.inMilliseconds).clamp(0.0, 1.0),
      );
      setState(() => _dragOffset = start + (_maxDrag - start) * t);
      await Future<void>.delayed(const Duration(milliseconds: 16));
    }
    if (mounted) {
      setState(() {
        _dragOffset = _maxDrag;
        _completed = true;
      });
      _pulseController.stop();
      widget.onComplete();
    }
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (!widget.enabled || _completed) {
      return;
    }
    setState(() {
      _dragOffset = (_dragOffset + details.delta.dx).clamp(0, _maxDrag);
    });
  }

  void _onPanEnd(DragEndDetails details) {
    if (!widget.enabled || _completed) {
      return;
    }
    if (_progress >= 0.86) {
      unawaited(_snapToEnd());
      return;
    }
    final velocity = details.velocity.pixelsPerSecond.dx;
    if (velocity > 750 && _progress > 0.5) {
      unawaited(_snapToEnd());
      return;
    }
    unawaited(_snapBack());
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: SwipeToStartControl.maxTrackWidth),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final trackWidth = constraints.maxWidth;
            _refreshDragExtent(trackWidth);

            return AnimatedBuilder(
              animation: _pulse,
              builder: (context, _) {
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onPanUpdate: _onPanUpdate,
                  onPanEnd: _onPanEnd,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                      child: Container(
                        key: SwipeToStartControl.trackKey,
                        height: SwipeToStartControl.trackHeight,
                        width: trackWidth,
                        padding: const EdgeInsets.all(_padding),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.05),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.2),
                          ),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Positioned.fill(
                              child: Padding(
                                padding: const EdgeInsets.only(left: 48),
                                child: Align(
                                  alignment: Alignment.center,
                                  child: Text(
                                    'SWIPE TO GET STARTED',
                                    style: BananiTypography.swipeTrackLabel(),
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              left: _padding + _dragOffset,
                              top: 0,
                              bottom: 0,
                              child: Opacity(
                                opacity: _pulse.value,
                                child: Container(
                                  width: SwipeToStartControl.thumbSize,
                                  height: SwipeToStartControl.thumbSize,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.black,
                                    border: Border.all(
                                      color: _lightBlue,
                                      width: 1.5,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha: 0.35),
                                        blurRadius: 12,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: const Icon(
                                    Icons.keyboard_double_arrow_right_rounded,
                                    color: Colors.white,
                                    size: 24,
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              right: 0,
                              top: 0,
                              bottom: 0,
                              width: SwipeToStartControl.thumbSize,
                              child: Icon(
                                Icons.arrow_forward_rounded,
                                color: WorkNowBananiPalette.primary
                                    .withValues(alpha: 0.4),
                                size: 20,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
