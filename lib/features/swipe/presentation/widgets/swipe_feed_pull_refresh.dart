import 'package:flutter/material.dart';

/// Optional pull-to-refresh for manual reconnect / try again.
///
/// Normal discovery updates come from live Firestore listeners — leave [enabled]
/// false unless the feed is in an error state that needs a manual retry.
///
/// Use [expandChild] when the child contains flex children (e.g. [SwipeCardStack]
/// with [Expanded]). A scroll view only supplies a minimum height by default,
/// which breaks flex layout and triggers "RenderBox was not laid out" errors.
class SwipeFeedPullRefresh extends StatelessWidget {
  const SwipeFeedPullRefresh({
    required this.onRefresh,
    required this.child,
    this.expandChild = false,
    this.enabled = false,
    super.key,
  });

  final Future<void> Function() onRefresh;
  final Widget child;

  /// When true, the child is given the viewport's exact height so flex layouts work.
  final bool expandChild;

  /// When false, returns [child] without a [RefreshIndicator] (live stream only).
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    if (!enabled) {
      if (expandChild) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final maxHeight = constraints.maxHeight;
            final maxWidth = constraints.maxWidth;
            if (!maxHeight.isFinite || maxHeight <= 0) {
              return child;
            }
            return SizedBox(
              height: maxHeight,
              width: maxWidth.isFinite ? maxWidth : null,
              child: child,
            );
          },
        );
      }
      return child;
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxHeight = constraints.maxHeight;
        final maxWidth = constraints.maxWidth;

        // RefreshIndicator clips its scroll child; needs a finite height first.
        if (expandChild && (!maxHeight.isFinite || maxHeight <= 0)) {
          return child;
        }

        final Widget scrollChild;
        if (expandChild) {
          scrollChild = SizedBox(
            height: maxHeight,
            width: maxWidth.isFinite ? maxWidth : null,
            child: child,
          );
        } else {
          scrollChild = ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: maxHeight.isFinite ? maxHeight : 0,
            ),
            child: child,
          );
        }

        return RefreshIndicator(
          onRefresh: onRefresh,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: scrollChild,
          ),
        );
      },
    );
  }
}