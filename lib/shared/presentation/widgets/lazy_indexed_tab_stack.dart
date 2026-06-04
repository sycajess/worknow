import 'package:flutter/material.dart';

/// Keeps visited tabs alive while only building tabs the user has opened.
///
/// Uses [IndexedStack] (not [Offstage] in a [Stack]) so inactive tabs still get
/// valid layout constraints on web — avoids RenderClipRect / mouse_tracker asserts.
class LazyIndexedTabStack extends StatefulWidget {
  const LazyIndexedTabStack({
    required this.index,
    required this.children,
    super.key,
  });

  final int index;
  final List<Widget> children;

  @override
  State<LazyIndexedTabStack> createState() => _LazyIndexedTabStackState();
}

class _LazyIndexedTabStackState extends State<LazyIndexedTabStack> {
  late Set<int> _mountedIndices;

  int _clampIndex(int value) {
    if (widget.children.isEmpty) return 0;
    return value.clamp(0, widget.children.length - 1);
  }

  @override
  void initState() {
    super.initState();
    _mountedIndices = {_clampIndex(widget.index)};
  }

  @override
  void didUpdateWidget(LazyIndexedTabStack oldWidget) {
    super.didUpdateWidget(oldWidget);
    final active = _clampIndex(widget.index);
    if (!_mountedIndices.contains(active)) {
      setState(() => _mountedIndices = {..._mountedIndices, active});
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.children.isEmpty) {
      return const SizedBox.shrink();
    }

    final active = _clampIndex(widget.index);
    final sorted = _mountedIndices.toList()..sort();
    final visibleIndex = sorted.indexOf(active);

    return IndexedStack(
      index: visibleIndex < 0 ? 0 : visibleIndex,
      sizing: StackFit.expand,
      children: [
        for (final i in sorted)
          _KeepAliveTab(
            key: ValueKey<int>(i),
            child: TickerMode(
              enabled: i == active,
              child: widget.children[i],
            ),
          ),
      ],
    );
  }
}

class _KeepAliveTab extends StatefulWidget {
  const _KeepAliveTab({required this.child, super.key});

  final Widget child;

  @override
  State<_KeepAliveTab> createState() => _KeepAliveTabState();
}

class _KeepAliveTabState extends State<_KeepAliveTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}
