import 'package:flutter/material.dart';

import '../../../core/ui/banani_responsive.dart';
import 'banani_onboarding_widgets.dart';

/// Centers Banani flows on wide viewports (auth, onboarding, setup) without
/// changing mobile layout.
class BananiResponsivePage extends StatelessWidget {
  const BananiResponsivePage({
    required this.child,
    super.key,
    this.maxWidth,
    this.padding,
    this.background = true,
    this.safeArea = true,
  });

  final Widget child;
  final double? maxWidth;
  final EdgeInsetsGeometry? padding;
  final bool background;
  final bool safeArea;

  @override
  Widget build(BuildContext context) {
    final resolvedMax = maxWidth ?? BananiBreakpoints.flowMaxWidth(context);
    final resolvedPadding =
        padding ?? BananiBreakpoints.pagePadding(context);

    Widget content = Padding(
      padding: resolvedPadding,
      child: child,
    );

    if (resolvedMax.isFinite) {
      content = Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: resolvedMax),
          child: content,
        ),
      );
    }

    if (safeArea) {
      content = SafeArea(child: content);
    }

    if (background) {
      content = BananiScreenBackground(child: content);
    }

    return content;
  }
}

/// Narrow centered column for sign-in / sign-up on desktop web.
class BananiResponsiveAuthFrame extends StatelessWidget {
  const BananiResponsiveAuthFrame({
    required this.child,
    super.key,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final wide = BananiBreakpoints.isWebWide(context);
    if (!wide) {
      return child;
    }

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: BananiBreakpoints.appPanelMaxWidth(context),
        ),
        child: child,
      ),
    );
  }
}
