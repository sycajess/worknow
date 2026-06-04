import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/presentation/widgets/banani_swipe_hire_theme.dart';
import '../../../../shared/presentation/widgets/nav_badge_count.dart';
import '../pages/notification_center_page.dart';
import '../providers/notification_providers.dart';

/// Bell icon + live unread count → notification center.
class NotificationBellButton extends ConsumerWidget {
  const NotificationBellButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unreadCount =
        ref.watch(unreadInAppNotificationCountProvider).valueOrNull ?? 0;

    return GestureDetector(
      onTap: () => context.push(NotificationCenterPage.routePath),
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
          if (unreadCount > 0)
            NavBadgeCount(
              count: unreadCount,
              top: -2,
              right: -4,
            ),
        ],
      ),
    );
  }
}
