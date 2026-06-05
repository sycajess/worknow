import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/notification_providers.dart';
import 'notification_bell_button.dart';

/// Optional top-right notification bell over home tab content.
class HomeNotificationBellOverlay extends ConsumerWidget {
  const HomeNotificationBellOverlay({
    required this.child,
    this.showBell = true,
    super.key,
  });

  final Widget child;
  final bool showBell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (showBell) {
      // Warm the notification stream as soon as the bell is visible.
      ref.watch(userInAppNotificationsProvider);
    } else {
      return child;
    }

    final top = MediaQuery.paddingOf(context).top;
    return Stack(
      fit: StackFit.expand,
      children: [
        child,
        Positioned(
          top: top + 8,
          right: 12,
          child: const NotificationBellButton(),
        ),
      ],
    );
  }
}
