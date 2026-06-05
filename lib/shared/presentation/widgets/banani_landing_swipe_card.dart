import 'package:flutter/material.dart';

import '../../../core/theme/worknow_banani_palette.dart';

/// Hero image on mobile unfold + web landing (no frame — blends into screen bg).
class BananiLandingSwipeCard extends StatelessWidget {
  const BananiLandingSwipeCard({super.key});

  static const String _primaryAsset = 'assets/images/background.png';

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = _finiteDimension(
          constraints.maxWidth,
          fallback: 320,
        );
        final height = _finiteDimension(
          constraints.maxHeight,
          fallback: width * 4 / 3,
        );

        return SizedBox(
          width: width,
          height: height,
          child: Image.asset(
            _primaryAsset,
            fit: BoxFit.cover,
            width: width,
            height: height,
            alignment: Alignment.center,
            errorBuilder: (_, __, ___) => const _LandingImagePlaceholder(),
          ),
        );
      },
    );
  }

  static double _finiteDimension(double value, {required double fallback}) {
    if (!value.isFinite || value <= 0) {
      return fallback;
    }
    return value;
  }
}

class _LandingImagePlaceholder extends StatelessWidget {
  const _LandingImagePlaceholder();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Icon(
        Icons.image_not_supported_outlined,
        color: Colors.white54,
        size: 48,
      ),
    );
  }
}

class BananiLandingActionButtons extends StatelessWidget {
  const BananiLandingActionButtons({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _action(Icons.close_rounded, WorkNowBananiPalette.primary, 36),
        const SizedBox(width: 14),
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            gradient: WorkNowBananiPalette.primaryButton,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
            boxShadow: [
              BoxShadow(
                color: WorkNowBananiPalette.primary.withValues(alpha: 0.35),
                blurRadius: 12,
              ),
            ],
          ),
          child: const Icon(Icons.favorite_rounded, color: Colors.white, size: 20),
        ),
        const SizedBox(width: 14),
        _action(Icons.star_rounded, WorkNowBananiPalette.primary, 36),
      ],
    );
  }

  Widget _action(IconData icon, Color color, double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.9),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Icon(icon, color: color, size: size * 0.4),
    );
  }
}
