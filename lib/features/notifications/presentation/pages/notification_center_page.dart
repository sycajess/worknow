import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/errors/user_safe_error.dart';
import '../../../../core/theme/worknow_banani_palette.dart';
import '../../../../core/ui/worknow_snackbar.dart';
import '../../../../shared/presentation/widgets/banani_app_shell.dart';
import '../../../../shared/presentation/widgets/banani_swipe_hire_theme.dart';
import '../../../admin/presentation/pages/admin_dashboard_page.dart';
import '../../../auth/domain/models/app_user_role.dart';
import '../../../auth/presentation/pages/employer_home_page.dart';
import '../../../auth/presentation/pages/worker_home_page.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/in_app_notifications_list_cache.dart';
import '../../domain/models/in_app_notification.dart';
import '../providers/notification_providers.dart';
import '../utils/notification_deep_link_handler.dart';

class NotificationCenterPage extends ConsumerWidget {
  const NotificationCenterPage({super.key});

  static const String routeName = 'notifications';
  static const String routePath = '/notifications';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(userInAppNotificationsProvider);
    final unreadCount = ref.watch(unreadInAppNotificationCountProvider);
    final user = ref.watch(authRepositoryProvider).getCurrentUser();
    final cached = user == null
        ? null
        : InAppNotificationsListCache.instance.get(user.uid);
    final items = async.valueOrNull ?? cached ?? const <InAppNotification>[];
    final isInitialLoad = async.isLoading && items.isEmpty;

    return Scaffold(
      backgroundColor: BananiTabPalette.background,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _NotificationHeader(
            unreadCount: unreadCount,
            onBack: () => _onBack(context, ref),
            onMarkAllRead: user == null
                ? null
                : () async {
                    await ref
                        .read(inAppNotificationRepositoryProvider)
                        .markAllRead(user.uid);
                  },
          ),
          Expanded(
            child: isInitialLoad
                ? const Center(
                    child: CircularProgressIndicator(
                      color: BananiTabPalette.primary,
                      strokeWidth: 2.5,
                    ),
                  )
                : async.hasError && items.isEmpty
                    ? _NotificationsErrorState(
                        error: async.error!,
                        stackTrace: async.stackTrace,
                        onRetry: () {
                          if (user != null) {
                            InAppNotificationsListCache.instance
                                .clearForUser(user.uid);
                          }
                          ref.invalidate(userInAppNotificationsProvider);
                        },
                      )
                    : items.isEmpty
                        ? const _NotificationsEmptyState()
                        : Stack(
                            children: [
                              ListView.builder(
                                padding:
                                    const EdgeInsets.fromLTRB(16, 8, 16, 32),
                                physics: const BouncingScrollPhysics(),
                                itemCount: items.length,
                                itemBuilder: (context, index) {
                                  final n = items[index];
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 10),
                                    child: _NotificationCard(
                                      notification: n,
                                      onTap: () =>
                                          _onNotificationTap(context, ref, n),
                                    ),
                                  );
                                },
                              ),
                              if (async.isLoading && items.isNotEmpty)
                                const Positioned(
                                  top: 0,
                                  left: 0,
                                  right: 0,
                                  child: LinearProgressIndicator(
                                    minHeight: 2,
                                    color: BananiTabPalette.primary,
                                    backgroundColor: Colors.transparent,
                                  ),
                                ),
                            ],
                          ),
          ),
        ],
      ),
    );
  }

  Future<void> _onNotificationTap(
    BuildContext context,
    WidgetRef ref,
    InAppNotification n,
  ) async {
    final user = ref.read(authRepositoryProvider).getCurrentUser();
    if (user != null && !n.read) {
      await ref
          .read(inAppNotificationRepositoryProvider)
          .markRead(uid: user.uid, notificationId: n.id);
    }
    if (!context.mounted) return;
    final opened = NotificationDeepLinkHandler.openNotification(context, n);
    if (!opened && context.mounted) {
      context.showWorkNowSnackBar(
        'Notification link is unavailable. Opened fallback screen.',
        variant: WorkNowSnackBarVariant.warning,
      );
    }
  }
}

class _NotificationHeader extends StatelessWidget {
  const _NotificationHeader({
    required this.unreadCount,
    required this.onBack,
    this.onMarkAllRead,
  });

  final int unreadCount;
  final VoidCallback onBack;
  final VoidCallback? onMarkAllRead;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;

    return Container(
      padding: EdgeInsets.fromLTRB(8, top + 8, 16, 16),
      decoration: BoxDecoration(
        color: BananiTabPalette.surface,
        border: const Border(
          bottom: BorderSide(color: BananiTabPalette.border),
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(WorkNowBananiPalette.radiusXl),
          bottomRight: Radius.circular(WorkNowBananiPalette.radiusXl),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_rounded),
                color: BananiTabPalette.textPrimary,
                tooltip: 'Back',
                onPressed: onBack,
              ),
              Expanded(
                child: const Text(
                  'Notifications',
                  style: TextStyle(
                    color: BananiTabPalette.textPrimary,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4,
                  ),
                ),
              ),
              if (unreadCount > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        BananiTabPalette.primary,
                        BananiTabPalette.primary.withValues(alpha: 0.75),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: BananiTabPalette.primary.withValues(alpha: 0.35),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  child: Text(
                    '$unreadCount new',
                    style: const TextStyle(
                      color: BananiSwipeHireTheme.goldForeground,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
            ],
          ),
          if (onMarkAllRead != null && unreadCount > 0) ...[
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: onMarkAllRead,
                icon: const Icon(Icons.done_all_rounded, size: 18),
                label: const Text('Mark all read'),
                style: TextButton.styleFrom(
                  foregroundColor: BananiTabPalette.primary,
                  textStyle: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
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

class _NotificationCard extends ConsumerWidget {
  const _NotificationCard({
    required this.notification,
    required this.onTap,
  });

  final InAppNotification notification;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final style = _styleForEventType(notification.eventType);
    final when = _formatWhen(notification.createdAt);
    final displayAsync =
        ref.watch(notificationDisplayTextsProvider(notification));
    final display = displayAsync.valueOrNull;
    final title = display?.title ??
        (notification.title.trim().isEmpty
            ? 'Update'
            : notification.title.trim());
    final body = display?.body ?? notification.body.trim();

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          decoration: BoxDecoration(
            color: notification.read
                ? BananiTabPalette.surface.withValues(alpha: 0.65)
                : BananiTabPalette.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: notification.read
                  ? BananiTabPalette.border.withValues(alpha: 0.7)
                  : style.accent.withValues(alpha: 0.45),
              width: notification.read ? 1 : 1.5,
            ),
            boxShadow: notification.read
                ? null
                : [
                    BoxShadow(
                      color: style.accent.withValues(alpha: 0.12),
                      blurRadius: 14,
                      offset: const Offset(0, 4),
                    ),
                  ],
          ),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  width: 4,
                  decoration: BoxDecoration(
                    color: notification.read
                        ? Colors.transparent
                        : style.accent,
                    borderRadius: const BorderRadius.horizontal(
                      left: Radius.circular(16),
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                style.accent.withValues(alpha: 0.35),
                                style.accent.withValues(alpha: 0.12),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: style.accent.withValues(alpha: 0.35),
                            ),
                          ),
                          child: Icon(
                            style.icon,
                            size: 22,
                            color: style.accent,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: BananiTabPalette.textPrimary,
                                        fontSize: 14,
                                        fontWeight: notification.read
                                            ? FontWeight.w600
                                            : FontWeight.w800,
                                        height: 1.25,
                                      ),
                                    ),
                                  ),
                                  if (!notification.read)
                                    Container(
                                      width: 8,
                                      height: 8,
                                      margin: const EdgeInsets.only(left: 6),
                                      decoration: BoxDecoration(
                                        color: style.accent,
                                        shape: BoxShape.circle,
                                        boxShadow: [
                                          BoxShadow(
                                            color: style.accent.withValues(
                                              alpha: 0.5,
                                            ),
                                            blurRadius: 6,
                                          ),
                                        ],
                                      ),
                                    ),
                                ],
                              ),
                              if (body.isNotEmpty) ...[
                                const SizedBox(height: 6),
                                Text(
                                  body,
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: BananiTabPalette.textMuted,
                                    fontSize: 13,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: style.accent.withValues(
                                        alpha: 0.12,
                                      ),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      style.label,
                                      style: TextStyle(
                                        color: style.accent,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.3,
                                      ),
                                    ),
                                  ),
                                  if (when.isNotEmpty) ...[
                                    const SizedBox(width: 8),
                                    Text(
                                      when,
                                      style: TextStyle(
                                        color: BananiTabPalette.textMuted
                                            .withValues(alpha: 0.85),
                                        fontSize: 11,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                  const Spacer(),
                                  Icon(
                                    Icons.chevron_right_rounded,
                                    size: 20,
                                    color: BananiTabPalette.textMuted
                                        .withValues(alpha: 0.6),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NotificationsEmptyState extends StatelessWidget {
  const _NotificationsEmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    BananiTabPalette.primary.withValues(alpha: 0.2),
                    BananiTabPalette.surface,
                  ],
                ),
                shape: BoxShape.circle,
                border: Border.all(
                  color: BananiTabPalette.border,
                ),
              ),
              child: Icon(
                Icons.notifications_none_rounded,
                size: 36,
                color: BananiTabPalette.textMuted.withValues(alpha: 0.85),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'All caught up',
              style: TextStyle(
                color: BananiTabPalette.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Matches, messages, and schedule updates will show up here.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: BananiTabPalette.textMuted.withValues(alpha: 0.9),
                fontSize: 13,
                height: 1.45,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationsErrorState extends StatelessWidget {
  const _NotificationsErrorState({
    required this.error,
    required this.stackTrace,
    required this.onRetry,
  });

  final Object error;
  final StackTrace? stackTrace;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cloud_off_rounded,
              size: 40,
              color: BananiTabPalette.textMuted.withValues(alpha: 0.7),
            ),
            const SizedBox(height: 12),
            Text(
              userSafeErrorMessage(
                fallbackMessage: 'Unable to load notifications right now.',
                context: 'notification_center_load',
                error: error,
                stackTrace: stackTrace,
              ),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: BananiTabPalette.textMuted,
                fontSize: 13,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Try again'),
              style: FilledButton.styleFrom(
                backgroundColor: BananiTabPalette.primary,
                foregroundColor: BananiSwipeHireTheme.goldForeground,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationVisualStyle {
  const _NotificationVisualStyle({
    required this.icon,
    required this.accent,
    required this.label,
  });

  final IconData icon;
  final Color accent;
  final String label;
}

_NotificationVisualStyle _styleForEventType(String eventTypeRaw) {
  final eventType = eventTypeRaw.trim().toLowerCase();
  if (eventType.startsWith('match_')) {
    return const _NotificationVisualStyle(
      icon: Icons.favorite_rounded,
      accent: Color(0xFFF472B6),
      label: 'Match',
    );
  }
  if (eventType.startsWith('chat_')) {
    return const _NotificationVisualStyle(
      icon: Icons.chat_bubble_rounded,
      accent: BananiTabPalette.accent,
      label: 'Chat',
    );
  }
  if (eventType.startsWith('schedule_')) {
    return const _NotificationVisualStyle(
      icon: Icons.event_rounded,
      accent: Color(0xFFA78BFA),
      label: 'Schedule',
    );
  }
  if (eventType.startsWith('job_')) {
    return const _NotificationVisualStyle(
      icon: Icons.work_rounded,
      accent: Color(0xFF38BDF8),
      label: 'Job',
    );
  }
  if (eventType.contains('rating')) {
    return const _NotificationVisualStyle(
      icon: Icons.star_rounded,
      accent: BananiTabPalette.primary,
      label: 'Rating',
    );
  }
  if (eventType.contains('profile')) {
    return const _NotificationVisualStyle(
      icon: Icons.person_rounded,
      accent: Color(0xFF38BDF8),
      label: 'Profile',
    );
  }
  if (eventType.contains('ready_now')) {
    return const _NotificationVisualStyle(
      icon: Icons.bolt_rounded,
      accent: BananiTabPalette.primary,
      label: 'Ready now',
    );
  }
  return const _NotificationVisualStyle(
    icon: Icons.notifications_rounded,
    accent: BananiTabPalette.textMuted,
    label: 'Update',
  );
}

String _formatWhen(DateTime? createdAt) {
  if (createdAt == null) return '';
  final diff = DateTime.now().difference(createdAt);
  if (diff.inSeconds < 60) return 'Just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
  if (diff.inHours < 24) return '${diff.inHours}h ago';
  if (diff.inDays < 7) return '${diff.inDays}d ago';
  return '${createdAt.month}/${createdAt.day}/${createdAt.year}';
}

Future<void> _onBack(BuildContext context, WidgetRef ref) async {
  if (context.canPop()) {
    context.pop();
    return;
  }

  final uid = ref.read(authRepositoryProvider).getCurrentUser()?.uid;
  if (uid == null) {
    if (context.mounted) context.go('/');
    return;
  }

  final profile = await ref.read(authRepositoryProvider).getUserProfile(uid);
  if (!context.mounted) return;

  final homePath = switch (profile?.role) {
    AppUserRole.employer => EmployerHomePage.routePath,
    AppUserRole.admin => AdminDashboardPage.routePath,
    AppUserRole.worker => WorkerHomePage.routePath,
    null => WorkerHomePage.routePath,
  };
  context.go(homePath);
}
