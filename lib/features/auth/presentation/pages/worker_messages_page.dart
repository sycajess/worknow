import 'package:flutter/material.dart';

import '../../../../core/ui/app_tab_labels.dart';
import '../../../../shared/presentation/widgets/banani_swipe_hire_theme.dart';
import '../../../chat/presentation/pages/chat_list_page.dart';

class WorkerMessagesPage extends StatelessWidget {
  const WorkerMessagesPage({super.key});

  static const String routeName = 'worker-messages';
  static const String routePath = '/worker/messages';

  @override
  Widget build(BuildContext context) {
    return const ChatListPage(
      accentColor: BananiSwipeHireTheme.gold,
      gradientColors: [
        BananiSwipeHireTheme.background,
        BananiSwipeHireTheme.card,
      ],
      heading: AppTabLabels.workerMessagesTitle,
      subheading: '',
      emptyStateBody:
          'When you and an employer both swipe right on each other in Discover, '
          'your match and messages will show up here.',
      splitMatchesAndMessages: true,
    );
  }
}
