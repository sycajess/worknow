import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/ui/app_bottom_nav_icons.dart';
import '../../../../core/ui/app_tab_labels.dart';
import '../../../../shared/presentation/widgets/banani_web_app_shell.dart';
import '../../../../shared/presentation/widgets/curved_notch_bottom_nav_bar.dart';
import '../../../../shared/presentation/widgets/lazy_indexed_tab_stack.dart';
import '../../../employer_profile/presentation/providers/employer_profile_providers.dart';
import '../../../job_posting/data/watch_employer_job_postings.dart';
import '../../../job_posting/presentation/providers/job_posting_providers.dart';
import '../providers/auth_providers.dart';
import '../providers/employer_nav_badge_providers.dart';
import '../../../contracts_payroll/presentation/pages/employer_contracts_payroll_page.dart';
import '../../../swipe/presentation/models/swipe_discovery_mode.dart';
import '../../../swipe/presentation/pages/employer_worker_swipe_page.dart';
import '../../../swipe/presentation/providers/swipe_feed_providers.dart';
import '../../../notifications/presentation/widgets/home_notification_bell_overlay.dart';
import '../../../swipe/presentation/widgets/mutual_match_realtime_host.dart';
import 'employer_company_page.dart';
import 'employer_messages_page.dart';
import 'employer_post_job_page.dart';

class EmployerHomePage extends ConsumerStatefulWidget {
  const EmployerHomePage({super.key});

  static const String routeName = 'employer-home';
  static const String routePath = '/employer/home';

  static const String tabTalent = 'talent';
  static const String tabChat = 'chat';
  static const String tabJobs = 'jobs';
  static const String tabShifts = 'shifts';
  /// Legacy deep-link alias.
  static const String tabPayroll = tabShifts;
  static const String tabCompany = 'company';

  /// Deep-link / post-flow navigation with bottom nav visible.
  static String routeWithTab(String tab) => '$routePath?tab=$tab';

  @override
  ConsumerState<EmployerHomePage> createState() => _EmployerHomePageState();
}

class _EmployerHomePageState extends ConsumerState<EmployerHomePage> {
  int _currentIndex = 0;
  String? _appliedRouteTab;

  int _indexForTab(String? tab) {
    return switch (tab) {
      EmployerHomePage.tabTalent => 0,
      EmployerHomePage.tabChat => 1,
      EmployerHomePage.tabJobs => 2,
      EmployerHomePage.tabShifts => 3,
      'payroll' => 3,
      EmployerHomePage.tabCompany => 4,
      _ => 0,
    };
  }

  void _syncTabFromRoute() {
    final tab = GoRouterState.of(context).uri.queryParameters['tab'];
    if (_appliedRouteTab == tab) return;
    _appliedRouteTab = tab;
    final index = _indexForTab(tab);
    if (index != _currentIndex) {
      setState(() => _currentIndex = index);
      if (index == 0) {
        markEmployerTalentLikesSeen(ref);
      } else if (index == 1) {
        markEmployerChatTabSeen(ref);
      }
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncTabFromRoute();
      ref.read(employerProfileByCurrentUserProvider.future);
      final uid = ref.read(authRepositoryProvider).getCurrentUser()?.uid;
      if (uid != null) {
        unawaited(
          refreshEmployerJobPostings(
            repository: ref.read(jobPostingRepositoryProvider),
            employerUid: uid,
          ).then((_) {
            if (mounted) {
              ref.invalidate(employerJobPostingsProvider);
            }
          }),
        );
      }
      final talentFeed = ref.read(
        swipeFeedControllerProvider(SwipeDiscoveryMode.employerWorkers).notifier,
      );
      unawaited(talentFeed.loadInitial());
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _syncTabFromRoute();
    });
  }

  final List<Widget> _pages = const [
    EmployerWorkerSwipePage(),
    EmployerMessagesPage(),
    EmployerPostJobPage(),
    EmployerContractsPayrollPage(),
    EmployerCompanyPage(),
  ];

  void _onNavIndexChanged(int index) {
    setState(() => _currentIndex = index);
    if (index == 0) {
      markEmployerTalentLikesSeen(ref);
    } else if (index == 1) {
      markEmployerChatTabSeen(ref);
    } else if (index == 3) {
      markEmployerShiftsTabSeen(ref);
    }
  }

  List<BananiWebNavItem> _buildNavItems() {
    final talentBadge = ref.watch(employerIncomingWorkerLikesBadgeCountProvider);
    final chatBadge = ref.watch(employerChatNavBadgeCountProvider);
    final shiftsBadge = ref.watch(employerShiftsNavBadgeCountProvider);
    return [
      BananiWebNavItem(
        icon: AppBottomNavIcons.employerTalent.outlined,
        selectedIcon: AppBottomNavIcons.employerTalent.filled,
        label: AppTabLabels.employerTalentNav,
        routeTab: EmployerHomePage.tabTalent,
        badgeCount: talentBadge,
      ),
      BananiWebNavItem(
        icon: AppBottomNavIcons.employerChat.outlined,
        selectedIcon: AppBottomNavIcons.employerChat.filled,
        label: AppTabLabels.employerChatNav,
        routeTab: EmployerHomePage.tabChat,
        badgeCount: chatBadge,
      ),
      BananiWebNavItem(
        icon: AppBottomNavIcons.employerJobs.outlined,
        selectedIcon: AppBottomNavIcons.employerJobs.filled,
        label: AppTabLabels.employerJobsNav,
        routeTab: EmployerHomePage.tabJobs,
      ),
      BananiWebNavItem(
        icon: AppBottomNavIcons.employerShifts.outlined,
        selectedIcon: AppBottomNavIcons.employerShifts.filled,
        label: AppTabLabels.employerShiftsNav,
        routeTab: EmployerHomePage.tabShifts,
        badgeCount: shiftsBadge,
      ),
      BananiWebNavItem(
        icon: AppBottomNavIcons.employerCompany.outlined,
        selectedIcon: AppBottomNavIcons.employerCompany.filled,
        label: AppTabLabels.employerCompanyNav,
        routeTab: EmployerHomePage.tabCompany,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return BananiWebAppShell(
      currentIndex: _currentIndex,
      homeRoutePath: EmployerHomePage.routePath,
      navItems: _buildNavItems(),
      isEmployer: true,
      bottomNavStyle: CurvedNotchNavStyle.bananiEmployer(),
      onIndexChanged: _onNavIndexChanged,
      body: MutualMatchRealtimeHost(
        isWorker: false,
        child: HomeNotificationBellOverlay(
          showBell: _currentIndex == 0,
          child: LazyIndexedTabStack(
            index: _currentIndex,
            children: _pages,
          ),
        ),
      ),
    );
  }
}
