import 'package:flutter/material.dart';

import '../../../core/theme/worknow_banani_palette.dart';
import '../../../core/ui/plain_tab_title.dart';
import 'banani_onboarding_widgets.dart';
import 'banani_swipe_hire_theme.dart';
import 'worknow_logo.dart';

/// Shared colors for main-app tab screens (SwipeHire flow).
abstract final class BananiTabPalette {
  static const Color background = BananiSwipeHireTheme.background;
  static const Color surface = BananiSwipeHireTheme.card;
  static const Color border = BananiSwipeHireTheme.border;
  static const Color primary = BananiSwipeHireTheme.accent;
  static const Color accent = BananiSwipeHireTheme.accent;
  static const Color textPrimary = BananiSwipeHireTheme.foreground;
  static const Color textMuted = BananiSwipeHireTheme.mutedForeground;
}

/// Rounded header used on swipe, chat, and list tabs.
class BananiAppHeader extends StatelessWidget {
  const BananiAppHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.unreadNotificationCount = 0,
    this.onNotificationTap,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final int unreadNotificationCount;
  final VoidCallback? onNotificationTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final compact = MediaQuery.sizeOf(context).width < 360;

    return Container(
      padding: EdgeInsets.fromLTRB(16, top + 10, 16, subtitle == null ? 14 : 12),
      decoration: BoxDecoration(
        color: BananiTabPalette.surface,
        border: const Border(
          bottom: BorderSide(color: BananiTabPalette.border),
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(WorkNowBananiPalette.radiusXl),
          bottomRight: Radius.circular(WorkNowBananiPalette.radiusXl),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const WorkNowLogoHeaderChip(
                errorIconColor: BananiTabPalette.primary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  PlainTabTitle.display(title),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: BananiTabPalette.textPrimary,
                    fontSize: compact ? 20 : 24,
                    fontWeight: FontWeight.w800,
                    height: 1.15,
                    letterSpacing: -0.4,
                  ),
                ),
              ),
              if (trailing != null) trailing!,
              if (onNotificationTap != null) ...[
                if (trailing != null) const SizedBox(width: 8),
                _NotificationBell(
                  count: unreadNotificationCount,
                  onTap: onNotificationTap!,
                ),
              ],
            ],
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 6),
            Text(
              subtitle!,
              style: const TextStyle(
                color: BananiTabPalette.textMuted,
                fontSize: 12,
                height: 1.35,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _NotificationBell extends StatelessWidget {
  const _NotificationBell({required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: WorkNowBananiPalette.input,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: BananiTabPalette.border),
            ),
            child: const Icon(
              Icons.notifications_outlined,
              color: BananiTabPalette.textPrimary,
              size: 20,
            ),
          ),
          if (count > 0)
            Positioned(
              right: -6,
              top: -6,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                decoration: BoxDecoration(
                  color: BananiTabPalette.primary,
                  borderRadius: BorderRadius.circular(12),
                ),
                constraints: const BoxConstraints(minWidth: 18),
                child: Text(
                  count > 99 ? '99+' : '$count',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Dark Banani background for tab roots (optional gradient overlay).
class BananiTabBackground extends StatelessWidget {
  const BananiTabBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BananiScreenBackground(child: child);
  }
}
