import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import 'banani_responsive.dart';

class ResponsiveContent extends StatelessWidget {
  const ResponsiveContent({
    required this.child,
    super.key,
    this.maxWidth,
    this.padding = const EdgeInsets.fromLTRB(16, 16, 16, 24),
    this.expandChild = false,
    this.safeAreaBottom = true,
  });

  final Widget child;
  final double? maxWidth;
  final EdgeInsetsGeometry padding;

  double _resolvedMaxWidth(BuildContext context) =>
      maxWidth ??
      (kIsWeb
          ? BananiBreakpoints.appPanelMaxWidth(context)
          : 900);

  /// When true, the child receives the full remaining height (for stacks, lists).
  final bool expandChild;

  /// Set false when a parent already pads for a floating bottom nav bar.
  final bool safeAreaBottom;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: safeAreaBottom,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final paddingInsets = padding.resolve(Directionality.of(context));
          final contentMaxHeight =
              constraints.maxHeight - paddingInsets.vertical;
          final padded = Padding(
            padding: padding,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: _resolvedMaxWidth(context),
                maxHeight: contentMaxHeight,
              ),
              child: expandChild
                  ? SizedBox(
                      width: constraints.maxWidth.clamp(0.0, double.infinity),
                      height: contentMaxHeight.clamp(0.0, double.infinity),
                      child: child,
                    )
                  : Align(
                      alignment: Alignment.topCenter,
                      child: child,
                    ),
            ),
          );
          if (expandChild) {
            return Align(
              alignment: Alignment.topCenter,
              child: padded,
            );
          }
          return Center(child: padded);
        },
      ),
    );
  }
}
