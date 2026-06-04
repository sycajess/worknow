import 'package:flutter/material.dart';

import '../../../core/theme/banani_typography.dart';
import '../../../core/theme/worknow_banani_palette.dart';

/// Center brand block from Banani [MobileLandingSwipe](UlzpRvXrPS_g).
class BananiMobileLandingSwipeBrand extends StatelessWidget {
  const BananiMobileLandingSwipeBrand({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final markSize = compact ? 36.0 : 64.0;
    final iconSize = compact ? 18.0 : 32.0;
    final radius = compact ? 10.0 : 16.0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: markSize,
          height: markSize,
          decoration: BoxDecoration(
            gradient: WorkNowBananiPalette.brandMark,
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
            boxShadow: compact
                ? null
                : [
                    BoxShadow(
                      color: WorkNowBananiPalette.primary.withValues(alpha: 0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
          ),
          child: Icon(
            Icons.auto_awesome_rounded,
            color: Colors.white,
            size: iconSize,
          ),
        ),
        SizedBox(height: compact ? 6 : 16),
        Text(
          'WorkNow',
          style: compact
              ? BananiTypography.mobileLandingTitle().copyWith(fontSize: 18)
              : BananiTypography.mobileLandingTitle(),
        ),
        SizedBox(height: compact ? 4 : 4),
        Text(
          'SWIPE. MATCH. WORK.',
          style: compact
              ? BananiTypography.mobileLandingTagline().copyWith(
                  fontSize: 10,
                  color: WorkNowBananiPalette.primary,
                  letterSpacing: 2,
                )
              : BananiTypography.mobileLandingTagline(),
        ),
      ],
    );
  }
}
