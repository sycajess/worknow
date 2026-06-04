import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/employer_ui_theme.dart';
import '../../../core/theme/worknow_banani_palette.dart';
import '../../../core/ui/banani_responsive.dart';
import 'banani_app_shell.dart';
import 'nav_badge_count.dart';

/// Tab descriptor for [CurvedNotchBottomNavBar].
class CurvedNotchNavItem {
  const CurvedNotchNavItem({
    required this.iconOutlined,
    required this.iconFilled,
    required this.label,
    this.badgeCount = 0,
  });

  final IconData iconOutlined;
  final IconData iconFilled;
  final String label;
  final int badgeCount;
}

/// Visual configuration for the notched bottom bar.
class CurvedNotchNavStyle {
  const CurvedNotchNavStyle({
    required this.barColor,
    required this.activeColor,
    required this.inactiveColor,
    this.barGradient,
    this.shadows = const <BoxShadow>[
      BoxShadow(
        color: Color(0x35000000),
        blurRadius: 20,
        offset: Offset(0, 8),
        spreadRadius: -2,
      ),
    ],
    this.horizontalMargin = 20,
    this.bottomMargin = 8,
    this.barHeight = 64,
    this.cornerRadius = 24,
    this.activeIconSize = 26,
    this.inactiveIconSize = 22,
    this.borderColor,
  });

  final Color barColor;
  final Gradient? barGradient;
  final Color activeColor;
  final Color inactiveColor;
  final List<BoxShadow> shadows;
  final double horizontalMargin;
  final double bottomMargin;
  final double barHeight;
  final double cornerRadius;
  final double activeIconSize;
  final double inactiveIconSize;
  final Color? borderColor;

  double get fabDiameter => activeIconSize + 20;

  /// How far the active button rises above the bar top edge.
  double get fabLift => fabDiameter * 0.42;

  static CurvedNotchNavStyle worker() => bananiWorker();

  static CurvedNotchNavStyle employer({
    Color? activeColor,
  }) =>
      bananiEmployer(activeColor: activeColor);

  /// Banani dark dock for worker tabs.
  static CurvedNotchNavStyle bananiWorker() {
    return const CurvedNotchNavStyle(
      barColor: WorkNowBananiPalette.carbonCard,
      barGradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF1A1D28), WorkNowBananiPalette.carbonCard],
      ),
      activeColor: WorkNowBananiPalette.primary,
      inactiveColor: WorkNowBananiPalette.mutedForeground,
      borderColor: WorkNowBananiPalette.carbonBorder,
      inactiveIconSize: 23,
      activeIconSize: 28,
    );
  }

  /// Banani dark dock for employer tabs.
  static CurvedNotchNavStyle bananiEmployer({Color? activeColor}) {
    return CurvedNotchNavStyle(
      barColor: WorkNowBananiPalette.carbonCard,
      barGradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF1A1D28), WorkNowBananiPalette.carbonCard],
      ),
      activeColor: activeColor ?? EmployerUiTheme.accent,
      inactiveColor: WorkNowBananiPalette.mutedForeground,
      borderColor: WorkNowBananiPalette.carbonBorder,
      shadows: const [
        BoxShadow(
          color: Color(0x35000000),
          blurRadius: 20,
          offset: Offset(0, 8),
          spreadRadius: -2,
        ),
      ],
    );
  }
}

/// Dock-style bottom nav: bar scoops around the active tab with a smooth arc.
class CurvedNotchBottomNavBar extends StatefulWidget {
  const CurvedNotchBottomNavBar({
    required this.currentIndex,
    required this.onTap,
    required this.items,
    required this.style,
    super.key,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<CurvedNotchNavItem> items;
  final CurvedNotchNavStyle style;

  /// Vertical space to keep clear above [CurvedNotchBottomNavBar] (bar + FAB lift).
  static double reserveHeight(
    BuildContext context, {
    CurvedNotchNavStyle style = const CurvedNotchNavStyle(
      barColor: Color(0xFF2A3349),
      activeColor: Color(0xFFF5C542),
      inactiveColor: Color(0xFF9CA3AF),
    ),
  }) {
    return style.barHeight +
        style.fabLift +
        style.bottomMargin +
        MediaQuery.paddingOf(context).bottom;
  }

  @override
  State<CurvedNotchBottomNavBar> createState() =>
      _CurvedNotchBottomNavBarState();
}

class _CurvedNotchBottomNavBarState extends State<CurvedNotchBottomNavBar>
    with SingleTickerProviderStateMixin {
  static const Duration _animDuration = Duration(milliseconds: 360);

  late final AnimationController _controller;
  Animation<double> _centerX = const AlwaysStoppedAnimation(0);

  double _barWidth = 0;
  int? _lastIndex;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: _animDuration)
      ..addListener(() => setState(() {}));
  }

  @override
  void didUpdateWidget(covariant CurvedNotchBottomNavBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentIndex != widget.currentIndex && _barWidth > 0) {
      _animateTo(widget.currentIndex);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double _slotCenter(int index, double width) {
    if (widget.items.isEmpty) return width / 2;
    final slot = width / widget.items.length;
    return slot * index + slot / 2;
  }

  void _animateTo(int index) {
    final end = _slotCenter(index, _barWidth);
    final begin = _centerX.value;
    _centerX = Tween<double>(begin: begin, end: end).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
    _lastIndex = index;
    _controller.forward(from: 0);
  }

  void _initCenter(double width) {
    if (width <= 0) return;
    final idx = widget.currentIndex;
    if (_barWidth == width && _lastIndex == idx) return;
    _barWidth = width;
    if (!_controller.isAnimating) {
      _centerX = AlwaysStoppedAnimation(_slotCenter(idx, width));
      _lastIndex = idx;
    }
  }

  @override
  Widget build(BuildContext context) {
    final style = widget.style;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final fabSize = style.fabDiameter;
    final stackH = style.barHeight + style.fabLift;
    final totalH = stackH + style.bottomMargin + bottomInset;

    return ColoredBox(
      color: BananiTabPalette.background,
      child: SizedBox(
        height: totalH,
        child: Padding(
        padding: EdgeInsets.only(
          left: style.horizontalMargin,
          right: style.horizontalMargin,
          bottom: style.bottomMargin + bottomInset,
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            _initCenter(width);

            if (_lastIndex != widget.currentIndex && width > 0) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) _animateTo(widget.currentIndex);
              });
            }

            return AnimatedBuilder(
              animation: _centerX,
              builder: (context, _) {
                final cx = _centerX.value;
                final fabLeft = cx - fabSize / 2;
                final fabBottom = style.barHeight - fabSize * 0.62;

                return SizedBox(
                  height: stackH,
                  child: Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.bottomCenter,
                    children: [
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        height: style.barHeight,
                        child: CustomPaint(
                          painter: _DockNavPainter(
                            notchCenterX: cx,
                            scoopRadius: fabSize / 2 + 6,
                            style: style,
                          ),
                          child: SizedBox(
                            height: style.barHeight,
                            child: Row(
                              children: List.generate(
                                widget.items.length,
                                (i) => Expanded(
                                  child: _NavSlot(
                                    item: widget.items[i],
                                    selected: i == widget.currentIndex,
                                    style: style,
                                    onTap: () => widget.onTap(i),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: fabLeft,
                        bottom: fabBottom,
                        child: _ActiveFab(
                          key: ValueKey(widget.currentIndex),
                          item: widget.items[widget.currentIndex],
                          style: style,
                          onTap: () => widget.onTap(widget.currentIndex),
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
      ),
    );
  }
}

class _NavSlot extends StatelessWidget {
  const _NavSlot({
    required this.item,
    required this.selected,
    required this.style,
    required this.onTap,
  });

  final CurvedNotchNavItem item;
  final bool selected;
  final CurvedNotchNavStyle style;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      splashColor: style.activeColor.withValues(alpha: 0.1),
      highlightColor: Colors.transparent,
      child: SizedBox(
        height: style.barHeight,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            AnimatedOpacity(
              duration: const Duration(milliseconds: 200),
              opacity: selected ? 0 : 1,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(
                    item.iconOutlined,
                    size: style.inactiveIconSize,
                    color: style.inactiveColor,
                  ),
                  NavBadgeCount(count: item.badgeCount),
                ],
              ),
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.center,
              child: Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: BananiBreakpoints.navLabelFontSize(context),
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? style.activeColor : style.inactiveColor,
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

class _ActiveFab extends StatelessWidget {
  const _ActiveFab({
    required this.item,
    required this.style,
    required this.onTap,
    super.key,
  });

  final CurvedNotchNavItem item;
  final CurvedNotchNavStyle style;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final size = style.fabDiameter;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              style.barGradient?.colors.first ?? style.barColor,
              style.barColor,
            ],
          ),
          border: Border.all(
            color: style.activeColor.withValues(alpha: 0.9),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: style.activeColor.withValues(alpha: 0.42),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.28),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Icon(
              item.iconFilled,
              size: style.activeIconSize,
              color: style.activeColor,
            ),
            NavBadgeCount(
              count: item.badgeCount,
              top: -2,
              right: -8,
            ),
          ],
        ),
      ),
    );
  }
}

/// Rounded bar with a single smooth semicircular scoop for the active tab.
class _DockNavPainter extends CustomPainter {
  _DockNavPainter({
    required this.notchCenterX,
    required this.scoopRadius,
    required this.style,
  });

  final double notchCenterX;
  final double scoopRadius;
  final CurvedNotchNavStyle style;

  @override
  void paint(Canvas canvas, Size size) {
    final path = _buildBarPath(
      size,
      notchCenterX,
      scoopRadius,
      style.cornerRadius,
    );
    final bounds = path.getBounds();

    canvas.drawShadow(path, Colors.black38, 10, false);

    for (final s in style.shadows) {
      canvas.drawPath(
        path.shift(s.offset),
        Paint()
          ..color = s.color
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, s.blurRadius / 2),
      );
    }

    final paint = Paint();
    if (style.barGradient != null) {
      paint.shader = style.barGradient!.createShader(bounds);
    } else {
      paint.color = style.barColor;
    }
    canvas.drawPath(path, paint);

    if (style.borderColor != null) {
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = style.borderColor!,
      );
    }
  }

  /// Keeps the scoop centered on [cx] by shrinking radius near bar edges
  /// (avoids shifting the curve inward on first/last tabs).
  static double _resolveScoopRadius({
    required double width,
    required double cx,
    required double cornerRadius,
    required double desiredScoop,
  }) {
    if (width <= 0) return 0;

    final maxCorner = math.max(0.0, width / 2 - 1);
    final r = maxCorner <= 0
        ? 0.0
        : _safeClamp(cornerRadius, 0.0, maxCorner);
    final room = math.min(cx - r - 1, width - r - cx - 1);
    if (room <= 0) return 0;

    final upper = room;
    final lower = math.min(14.0, upper);
    return _safeClamp(desiredScoop, lower, upper);
  }

  static double _safeClamp(double value, double min, double max) {
    if (min > max) return max;
    return value.clamp(min, max);
  }

  static Path _buildBarPath(
    Size size,
    double cx,
    double scoopR,
    double cornerRadius,
  ) {
    final w = size.width;
    final h = size.height;
    final maxCorner = math.max(0.0, w / 2 - 1);
    final r = maxCorner <= 0
        ? 0.0
        : _safeClamp(cornerRadius, 0.0, maxCorner);
    final maxDesired = math.max(0.0, w / 2 - r - 4);
    final desiredLower = math.min(24.0, maxDesired);
    final desired = _safeClamp(scoopR, desiredLower, maxDesired);
    final scoop = _resolveScoopRadius(
      width: w,
      cx: cx,
      cornerRadius: r,
      desiredScoop: desired,
    );
    final center = cx;

    final path = Path()
      ..moveTo(0, h)
      ..lineTo(0, r)
      ..quadraticBezierTo(0, 0, r, 0);

    final scoopLeft = center - scoop;
    final scoopRight = center + scoop;

    if (scoopLeft > r) {
      path.lineTo(scoopLeft, 0);
    }

    if (scoop > 0.5) {
      // One clean semicircular scoop — matches the active button curve.
      path.arcToPoint(
        Offset(scoopRight, 0),
        radius: Radius.circular(scoop),
        clockwise: false,
      );
    } else if (scoopRight > scoopLeft) {
      path.lineTo(scoopRight, 0);
    }

    if (scoopRight < w - r) {
      path.lineTo(w - r, 0);
    }

    path
      ..quadraticBezierTo(w, 0, w, r)
      ..lineTo(w, h)
      ..close();

    return path;
  }

  @override
  bool shouldRepaint(covariant _DockNavPainter old) {
    return (old.notchCenterX - notchCenterX).abs() > 0.2 ||
        old.scoopRadius != scoopRadius;
  }
}
