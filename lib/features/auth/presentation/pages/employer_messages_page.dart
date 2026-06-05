import 'package:flutter/material.dart';

import '../../../../core/ui/app_tab_labels.dart';
import '../../../../shared/presentation/widgets/banani_swipe_hire_theme.dart';
import '../../../chat/presentation/pages/chat_list_page.dart';

class EmployerMessagesPage extends StatelessWidget {
  const EmployerMessagesPage({super.key});

  static const String routeName = 'employer-messages';
  static const String routePath = '/employer/messages';

  @override
  Widget build(BuildContext context) {
    return const ChatListPage(
      accentColor: BananiSwipeHireTheme.green,
      gradientColors: [
        BananiSwipeHireTheme.background,
        BananiSwipeHireTheme.card,
      ],
      heading: AppTabLabels.employerHiringChats,
      subheading: 'Your matched worker conversations',
      emptyStateBody:
          'When you and a worker both swipe right on each other in Talent, '
          'your conversation will show up here.',
      splitMatchesAndMessages: true,
      isEmployerView: true,
    );
  }
}
