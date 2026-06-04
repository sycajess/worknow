import 'package:flutter/material.dart';

import '../../../core/theme/worknow_banani_palette.dart';
import '../../../core/ui/banani_responsive.dart';

class BananiScreenBackground extends StatelessWidget {
  const BananiScreenBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: WorkNowBananiPalette.screenBackground),
      child: child,
    );
  }
}

class BananiProgressBar extends StatelessWidget {
  const BananiProgressBar({
    super.key,
    required this.total,
    required this.current,
    this.pulseCurrent = false,
  });

  final int total;
  final int current;
  final bool pulseCurrent;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(total, (index) {
        final active = index <= current;
        final isCurrent = index == current;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: index == total - 1 ? 0 : 6),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              height: 6,
              decoration: BoxDecoration(
                color: active ? WorkNowBananiPalette.primary : WorkNowBananiPalette.muted,
                borderRadius: BorderRadius.circular(999),
                boxShadow: isCurrent && pulseCurrent
                    ? [
                        BoxShadow(
                          color: WorkNowBananiPalette.primary.withValues(alpha: 0.45),
                          blurRadius: 8,
                        ),
                      ]
                    : null,
              ),
            ),
          ),
        );
      }),
    );
  }
}

class BananiStepLabel extends StatelessWidget {
  const BananiStepLabel({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label.toUpperCase(),
      style: TextStyle(
        color: WorkNowBananiPalette.primary,
        fontSize: BananiBreakpoints.kickerFontSize(context),
        fontWeight: FontWeight.w800,
        letterSpacing: 2,
      ),
    );
  }
}

class BananiPageTitle extends StatelessWidget {
  const BananiPageTitle({
    super.key,
    required this.title,
    this.subtitle,
  });

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: WorkNowBananiPalette.foreground,
            fontSize: BananiBreakpoints.tabTitleFontSize(context, base: 26),
            fontWeight: FontWeight.w900,
            height: 1.05,
            letterSpacing: -0.5,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 8),
          Text(
            subtitle!,
            style: TextStyle(
              color: WorkNowBananiPalette.mutedForeground,
              fontSize: BananiBreakpoints.captionFontSize(context),
              height: 1.4,
            ),
          ),
        ],
      ],
    );
  }
}

class BananiPrimaryButton extends StatelessWidget {
  const BananiPrimaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.loading = false,
    this.icon,
    this.fontSize = 14,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final IconData? icon;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final labelSize = BananiBreakpoints.isCompact(context) && fontSize <= 14
        ? fontSize + 1
        : fontSize;

    return SizedBox(
      width: double.infinity,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: WorkNowBananiPalette.primaryButton,
          borderRadius: BorderRadius.circular(WorkNowBananiPalette.radiusMd),
          boxShadow: [
            BoxShadow(
              color: WorkNowBananiPalette.primary.withValues(alpha: 0.25),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: loading ? null : onPressed,
            borderRadius: BorderRadius.circular(WorkNowBananiPalette.radiusMd),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Center(
                child: loading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            label,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: labelSize,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          if (icon != null) ...[
                            const SizedBox(width: 8),
                            Icon(icon, color: Colors.white, size: fontSize + 2),
                          ],
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class BananiOutlinePillButton extends StatelessWidget {
  const BananiOutlinePillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.foregroundColor,
  });

  final String label;
  final VoidCallback onPressed;
  final Color? foregroundColor;

  @override
  Widget build(BuildContext context) {
    final labelColor = foregroundColor ?? WorkNowBananiPalette.primary;

    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: labelColor,
          side: const BorderSide(color: WorkNowBananiPalette.primary, width: 2),
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
        ),
        child: Text(
          label.toUpperCase(),
          style: TextStyle(
            color: labelColor,
            fontSize: BananiBreakpoints.captionFontSize(context),
            fontWeight: FontWeight.w800,
            letterSpacing: 1,
          ),
        ),
      ),
    );
  }
}

class BananiFilledPillButton extends StatelessWidget {
  const BananiFilledPillButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: WorkNowBananiPalette.primaryButton,
          borderRadius: BorderRadius.circular(999),
          boxShadow: [
            BoxShadow(
              color: WorkNowBananiPalette.primary.withValues(alpha: 0.25),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(999),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Center(
                child: Text(
                  label.toUpperCase(),
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: BananiBreakpoints.captionFontSize(context),
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Animated brand mark (Banani splash) or static logo for landing/auth.
class BananiBrandMark extends StatefulWidget {
  const BananiBrandMark({
    super.key,
    this.size = 64,
    this.iconSize = 32,
    this.showGlow = false,
    this.pulse = false,
  });

  final double size;
  final double iconSize;
  final bool showGlow;
  final bool pulse;

  @override
  State<BananiBrandMark> createState() => _BananiBrandMarkState();
}

class _BananiBrandMarkState extends State<BananiBrandMark>
    with SingleTickerProviderStateMixin {
  AnimationController? _pulseController;

  @override
  void initState() {
    super.initState();
    if (widget.pulse) {
      _pulseController = AnimationController(
        vsync: this,
        duration: const Duration(seconds: 1),
      )..repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant BananiBrandMark oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.pulse && _pulseController == null) {
      _pulseController = AnimationController(
        vsync: this,
        duration: const Duration(seconds: 1),
      )..repeat(reverse: true);
    } else if (!widget.pulse) {
      _pulseController?.dispose();
      _pulseController = null;
    }
  }

  @override
  void dispose() {
    _pulseController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final radius = widget.size * 0.3;
    final pulse = widget.pulse && _pulseController != null;

    Widget mark(double size, double iconSize, {List<Widget>? behind}) {
      return Stack(
        alignment: Alignment.center,
        children: [
          if (behind != null) ...behind,
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              gradient: WorkNowBananiPalette.brandMark,
              borderRadius: BorderRadius.circular(radius),
              border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
              boxShadow: [
                BoxShadow(
                  color: WorkNowBananiPalette.primary.withValues(alpha: 0.12),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                  spreadRadius: pulse ? 2 : 0,
                ),
              ],
            ),
            child: Icon(
              Icons.auto_awesome_rounded,
              color: Colors.white,
              size: iconSize,
            ),
          ),
        ],
      );
    }

    if (!pulse) {
      final behind = widget.showGlow
          ? [
              Container(
                width: widget.size * 1.35,
                height: widget.size * 1.35,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(radius * 1.2),
                  color: WorkNowBananiPalette.primary.withValues(alpha: 0.25),
                ),
              ),
              Container(
                width: widget.size * 1.2,
                height: widget.size * 1.2,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(radius * 1.1),
                  color: WorkNowBananiPalette.primary.withValues(alpha: 0.12),
                ),
              ),
            ]
          : null;
      return mark(widget.size, widget.iconSize, behind: behind);
    }

    return AnimatedBuilder(
      animation: _pulseController!,
      builder: (context, _) {
        final t = _pulseController!.value;
        return mark(
          widget.size,
          widget.iconSize,
          behind: [
            Container(
              width: widget.size * (1 + t * 0.25),
              height: widget.size * (1 + t * 0.25),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(radius * 1.15),
                color: WorkNowBananiPalette.primary
                    .withValues(alpha: 0.3 * (1 - t * 0.3)),
              ),
            ),
            Container(
              width: widget.size * (1 + t * 0.15),
              height: widget.size * (1 + t * 0.15),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(radius * 1.08),
                color: WorkNowBananiPalette.primary
                    .withValues(alpha: 0.2 * (1 - t * 0.2)),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Fractional progress (e.g. ~12% on worker setup choice).
class BananiPartialProgressBar extends StatelessWidget {
  const BananiPartialProgressBar({super.key, required this.fraction});

  final double fraction;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final clamped = fraction.clamp(0.05, 1.0);
        final radius = BorderRadius.circular(3);
        final activeDecoration = BoxDecoration(
          color: WorkNowBananiPalette.primary,
          borderRadius: radius,
        );
        final trackDecoration = BoxDecoration(
          color: WorkNowBananiPalette.muted,
          borderRadius: radius,
        );

        if (clamped >= 1.0) {
          return Container(
            width: width,
            height: 6,
            decoration: activeDecoration,
          );
        }

        const gap = 6.0;
        final activeWidth = (width * clamped).clamp(24.0, width - gap);
        return Row(
          children: [
            Container(
              width: activeWidth,
              height: 6,
              decoration: activeDecoration,
            ),
            const SizedBox(width: gap),
            Expanded(
              child: Container(
                height: 6,
                decoration: trackDecoration,
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Matching pay / distance controls from Banani worker onboarding step 3.
class BananiMatchingPreferencesPanel extends StatefulWidget {
  const BananiMatchingPreferencesPanel({
    super.key,
    required this.minHourlyPay,
    required this.maxDistanceMiles,
    required this.onMinPayChanged,
    required this.onDistanceChanged,
  });

  final double minHourlyPay;
  final double maxDistanceMiles;
  final ValueChanged<double> onMinPayChanged;
  final ValueChanged<double> onDistanceChanged;

  @override
  State<BananiMatchingPreferencesPanel> createState() =>
      _BananiMatchingPreferencesPanelState();
}

class _BananiMatchingPreferencesPanelState
    extends State<BananiMatchingPreferencesPanel> {
  late final TextEditingController _payController;
  late final TextEditingController _distanceController;

  @override
  void initState() {
    super.initState();
    _payController = TextEditingController(
      text: widget.minHourlyPay.round().toString(),
    );
    _distanceController = TextEditingController(
      text: widget.maxDistanceMiles.round().toString(),
    );
  }

  @override
  void didUpdateWidget(covariant BananiMatchingPreferencesPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    final pay = widget.minHourlyPay.round().toString();
    final distance = widget.maxDistanceMiles.round().toString();
    if (_payController.text != pay) {
      _payController.text = pay;
    }
    if (_distanceController.text != distance) {
      _distanceController.text = distance;
    }
  }

  @override
  void dispose() {
    _payController.dispose();
    _distanceController.dispose();
    super.dispose();
  }

  void _applyPayInput() {
    final parsed = double.tryParse(_payController.text.trim());
    if (parsed == null) {
      _payController.text = widget.minHourlyPay.round().toString();
      return;
    }
    final clamped = parsed.clamp(15, 60).toDouble();
    widget.onMinPayChanged(clamped);
    _payController.text = clamped.round().toString();
  }

  void _applyDistanceInput() {
    final parsed = double.tryParse(_distanceController.text.trim());
    if (parsed == null) {
      _distanceController.text = widget.maxDistanceMiles.round().toString();
      return;
    }
    final clamped = parsed.clamp(1, 50).toDouble();
    widget.onDistanceChanged(clamped);
    _distanceController.text = clamped.round().toString();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: WorkNowBananiPalette.input.withValues(alpha: 0.6),
        border: Border.all(color: WorkNowBananiPalette.border),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Minimum Hourly Pay',
                style: TextStyle(color: WorkNowBananiPalette.foreground, fontSize: 12),
              ),
              Row(
                children: [
                  const Text(
                    '\$',
                    style: TextStyle(
                      color: WorkNowBananiPalette.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(
                    width: 38,
                    child: TextField(
                      controller: _payController,
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: WorkNowBananiPalette.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                      decoration: const InputDecoration(
                        isDense: true,
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                      ),
                      onSubmitted: (_) => _applyPayInput(),
                      onEditingComplete: _applyPayInput,
                    ),
                  ),
                  const Text(
                    '/hr',
                    style: TextStyle(
                      color: WorkNowBananiPalette.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
          Slider(
            value: widget.minHourlyPay,
            min: 15,
            max: 60,
            divisions: 45,
            activeColor: WorkNowBananiPalette.primary,
            inactiveColor: WorkNowBananiPalette.border,
            onChanged: widget.onMinPayChanged,
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Maximum Distance',
                style: TextStyle(color: WorkNowBananiPalette.foreground, fontSize: 12),
              ),
              Row(
                children: [
                  SizedBox(
                    width: 38,
                    child: TextField(
                      controller: _distanceController,
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: WorkNowBananiPalette.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                      decoration: const InputDecoration(
                        isDense: true,
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                      ),
                      onSubmitted: (_) => _applyDistanceInput(),
                      onEditingComplete: _applyDistanceInput,
                    ),
                  ),
                  const Text(
                    ' miles',
                    style: TextStyle(
                      color: WorkNowBananiPalette.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
          Slider(
            value: widget.maxDistanceMiles,
            min: 1,
            max: 50,
            divisions: 49,
            activeColor: WorkNowBananiPalette.primary,
            inactiveColor: WorkNowBananiPalette.border,
            onChanged: widget.onDistanceChanged,
          ),
        ],
      ),
    );
  }
}

/// Compact advance control for multi-step onboarding (label or icon-only).
class BananiNextButton extends StatelessWidget {
  const BananiNextButton({
    super.key,
    this.onPressed,
    this.loading = false,
    this.isFinish = false,
    this.iconOnly = false,
  });

  final VoidCallback? onPressed;
  final bool loading;
  final bool isFinish;
  final bool iconOnly;

  @override
  Widget build(BuildContext context) {
    final icon = isFinish ? Icons.auto_awesome_rounded : Icons.arrow_forward_rounded;

    if (iconOnly) {
      return Align(
        alignment: Alignment.centerRight,
        child: _BananiNextIconChip(
          icon: icon,
          loading: loading,
          onPressed: onPressed,
        ),
      );
    }

    return SizedBox(
      width: double.infinity,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: WorkNowBananiPalette.primaryButton,
          borderRadius: BorderRadius.circular(WorkNowBananiPalette.radiusMd),
          boxShadow: [
            BoxShadow(
              color: WorkNowBananiPalette.primary.withValues(alpha: 0.25),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: loading ? null : onPressed,
            borderRadius: BorderRadius.circular(WorkNowBananiPalette.radiusMd),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Center(
                child: loading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            isFinish ? 'Finish' : 'Next',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(icon, color: Colors.white, size: 18),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BananiNextIconChip extends StatelessWidget {
  const _BananiNextIconChip({
    required this.icon,
    required this.loading,
    this.onPressed,
  });

  final IconData icon;
  final bool loading;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: WorkNowBananiPalette.primaryButton,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: WorkNowBananiPalette.primary.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          onTap: loading ? null : onPressed,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 52,
            height: 52,
            child: Center(
              child: loading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Icon(icon, color: Colors.white, size: 22),
            ),
          ),
        ),
      ),
    );
  }
}

class BananiBackButton extends StatelessWidget {
  const BananiBackButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: IconButton(
        onPressed: onPressed,
        icon: const Icon(Icons.chevron_left_rounded, color: WorkNowBananiPalette.mutedForeground),
      ),
    );
  }
}
