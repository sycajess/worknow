import 'package:flutter/material.dart';

import '../../../core/theme/worknow_spacing.dart';
import '../../../core/ui/app_tab_labels.dart';
import '../../../core/ui/banani_responsive.dart';
import '../../../core/ui/plain_tab_title.dart';
import '../../../shared/presentation/widgets/nav_badge_count.dart';
import 'banani_swipe_hire_theme.dart';

/// Plain tab title bar (Work, Likes, Chats).
class BananiSimpleTabHeader extends StatelessWidget {
  const BananiSimpleTabHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final compact = BananiBreakpoints.isCompact(context);
    final side = compact ? 16.0 : 20.0;
    return Container(
      padding: EdgeInsets.fromLTRB(
        side,
        top + WorkNowSpacing.md,
        side,
        subtitle == null ? WorkNowSpacing.md : WorkNowSpacing.sm + 4,
      ),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: BananiSwipeHireTheme.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  PlainTabTitle.display(title),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: BananiBreakpoints.tabTitleFontSize(context),
                    fontWeight: FontWeight.w800,
                    color: BananiSwipeHireTheme.foreground,
                    letterSpacing: -0.4,
                  ),
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitle!,
              style: TextStyle(
                fontSize: BananiBreakpoints.captionFontSize(context),
                color: BananiSwipeHireTheme.mutedForeground,
                height: 1.35,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Worker Discover — large title + optional notification bell.
class BananiDiscoverHeader extends StatelessWidget {
  const BananiDiscoverHeader({
    super.key,
    this.title = AppTabLabels.workerDiscoverNav,
    this.unreadNotificationCount = 0,
    this.onNotificationTap,
  });

  final String title;
  final int unreadNotificationCount;
  final VoidCallback? onNotificationTap;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final compact = BananiBreakpoints.isCompact(context);
    return Container(
      padding: EdgeInsets.fromLTRB(
        compact ? 16 : 20,
        top + WorkNowSpacing.md,
        compact ? WorkNowSpacing.md : WorkNowSpacing.screenH,
        WorkNowSpacing.md,
      ),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: BananiSwipeHireTheme.border)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Text(
              PlainTabTitle.display(title),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: BananiBreakpoints.tabTitleFontSize(context, base: 28),
                fontWeight: FontWeight.w800,
                color: BananiSwipeHireTheme.foreground,
                letterSpacing: -0.4,
              ),
            ),
          ),
          if (onNotificationTap != null) ...[
            GestureDetector(
              onTap: onNotificationTap,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: BananiSwipeHireTheme.card,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: BananiSwipeHireTheme.border.withValues(alpha: 0.8),
                      ),
                    ),
                    child: const Icon(
                      Icons.notifications_outlined,
                      size: 18,
                      color: BananiSwipeHireTheme.foreground,
                    ),
                  ),
                  if (unreadNotificationCount > 0)
                    NavBadgeCount(
                      count: unreadNotificationCount,
                      top: -2,
                      right: -4,
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Employer Talent tab header with job picker row.
class BananiEmployerTalentHeader extends StatelessWidget {
  const BananiEmployerTalentHeader({
    super.key,
    this.selectedJobTitle,
    this.onJobPickerTap,
    this.showJobPicker = false,
  });

  final String? selectedJobTitle;
  final VoidCallback? onJobPickerTap;
  final bool showJobPicker;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return Container(
      padding: EdgeInsets.fromLTRB(
        WorkNowSpacing.screenH,
        top + WorkNowSpacing.md,
        WorkNowSpacing.screenH,
        WorkNowSpacing.md,
      ),
      decoration: BoxDecoration(
        color: BananiSwipeHireTheme.cardDark,
        border: Border(
          bottom: BorderSide(
            color: BananiSwipeHireTheme.border.withValues(alpha: 0.8),
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            PlainTabTitle.display(AppTabLabels.employerDiscoverTalent),
            style: TextStyle(
              fontSize: BananiBreakpoints.tabTitleFontSize(context, base: 20),
              fontWeight: FontWeight.w800,
              color: BananiSwipeHireTheme.foreground,
              letterSpacing: -0.3,
            ),
          ),
          if (showJobPicker && selectedJobTitle != null) ...[
            const SizedBox(height: 12),
            Material(
              color: BananiSwipeHireTheme.background,
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                onTap: onJobPickerTap,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: BananiSwipeHireTheme.border.withValues(alpha: 0.8),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Text(
                        'Likes for',
                        style: TextStyle(
                          fontSize: 12,
                          color: BananiSwipeHireTheme.mutedForeground,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1D2430),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: BananiSwipeHireTheme.border.withValues(alpha: 0.6),
                            ),
                          ),
                          child: Text(
                            selectedJobTitle!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: BananiSwipeHireTheme.foreground,
                            ),
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 18,
                        color: BananiSwipeHireTheme.mutedForeground,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
