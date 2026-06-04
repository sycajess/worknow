import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../chat/domain/models/chat_conversation.dart';

import '../../../../core/ui/app_bottom_nav_icons.dart';
import '../../../../core/ui/app_tab_labels.dart';
import '../../../../shared/presentation/widgets/banani_web_app_shell.dart';
import '../../../../shared/presentation/widgets/curved_notch_bottom_nav_bar.dart';
import '../../../../shared/presentation/widgets/lazy_indexed_tab_stack.dart';
import '../providers/auth_providers.dart';
import '../providers/worker_nav_badge_providers.dart';
import 'worker_messages_page.dart';
import '../../../worker_profile/presentation/pages/worker_profile_summary_page.dart';
import '../../../worker_profile/presentation/providers/worker_profile_providers.dart';
import '../../../worker_profile/presentation/services/worker_onboarding_profile_persist.dart';
import '../../../chat/data/chat_conversations_list_cache.dart';
import '../../../chat/data/chat_conversations_watch.dart';
import '../../../chat/presentation/providers/chat_providers.dart';
import '../../../contracts_payroll/presentation/pages/worker_contracts_payroll_page.dart';
import '../../../swipe/presentation/models/swipe_discovery_mode.dart';
import '../../../swipe/presentation/pages/worker_job_swipe_page.dart';
import '../../../swipe/presentation/pages/worker_likes_page.dart';
import '../../../swipe/presentation/providers/swipe_feed_providers.dart';
import '../../../notifications/presentation/widgets/home_notification_bell_overlay.dart';
import '../../../swipe/presentation/widgets/mutual_match_realtime_host.dart';

class WorkerHomePage extends ConsumerStatefulWidget {
  const WorkerHomePage({super.key});

  static const String routeName = 'worker-home';
  static const String routePath = '/worker/home';

  static const String tabDiscover = 'discover';
  static const String tabMatches = 'matches';
  static const String tabMessages = 'messages';
  static const String tabProfile = 'profile';

  /// Legacy query params still accepted by [_indexForTab].
  static const String tabLikes = 'likes';
  static const String tabChat = 'chat';
  static const String tabWork = 'work';

  static String routeWithTab(String tab) => '$routePath?tab=$tab';

  @override
  ConsumerState<WorkerHomePage> createState() => _WorkerHomePageState();
}

class _WorkerHomePageState extends ConsumerState<WorkerHomePage> {
  int _currentIndex = discoverNavIndex;
  String? _appliedRouteTab;
  StreamSubscription<List<ChatConversation>>? _chatWarmSubscription;

  /// Discover is the center tab (curved notch highlight).
  static const int discoverNavIndex = 2;

  int _indexForTab(String? tab) {
    return switch (tab) {
      WorkerHomePage.tabMatches || WorkerHomePage.tabLikes => 0,
      WorkerHomePage.tabMessages || WorkerHomePage.tabChat => 1,
      WorkerHomePage.tabDiscover => discoverNavIndex,
      WorkerHomePage.tabWork => 3,
      WorkerHomePage.tabProfile => 4,
      _ => discoverNavIndex,
    };
  }

  void _warmChatListForCurrentUser() {
    final uid = ref.read(authRepositoryProvider).getCurrentUser()?.uid;
    if (uid == null || uid.isEmpty) return;
    ChatConversationsListCache.instance.put(uid, const []);
    _chatWarmSubscription?.cancel();
    _chatWarmSubscription = watchConversationsWithCache(
      repository: ref.read(chatRepositoryProvider),
      requesterUid: uid,
    ).listen((_) {});
  }

  @override
  void dispose() {
    _chatWarmSubscription?.cancel();
    super.dispose();
  }

  void _syncTabFromRoute() {
    final tab = GoRouterState.of(context).uri.queryParameters['tab'];
    if (_appliedRouteTab == tab) return;
    _appliedRouteTab = tab;
    final index = _indexForTab(tab);
    if (index != _currentIndex) {
      setState(() => _currentIndex = index);
      if (index == 1) {
        markWorkerChatTabSeen(ref);
      } else if (index == 3) {
        markWorkerWorkTabSeen(ref);
      }
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncTabFromRoute();
      ref.read(workerProfileByCurrentUserProvider.future);
      _warmChatListForCurrentUser();
      // Warm worker discovery deck from live job_postings on home open.
      final workerFeed = ref.read(
        swipeFeedControllerProvider(SwipeDiscoveryMode.workerJobs).notifier,
      );
      unawaited(workerFeed.loadInitial());
      if (mounted) {
        ensureWorkerProfileDraftSaved(ref, snackbarContext: context);
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncTabFromRoute();
  }

  final List<Widget> _pages = const [
    WorkerLikesPage(),
    WorkerMessagesPage(),
    WorkerJobSwipePage(),
    WorkerContractsPayrollPage(),
    WorkerProfileSummaryPage(),
  ];

  void _onNavIndexChanged(int index) {
    setState(() => _currentIndex = index);
    if (index == 1) {
      markWorkerChatTabSeen(ref);
    } else if (index == 3) {
      markWorkerWorkTabSeen(ref);
    }
  }

  List<BananiWebNavItem> _buildNavItems() {
    final likesBadge = ref.watch(workerIncomingLikesBadgeCountProvider);
    final chatBadge = ref.watch(workerChatNavBadgeCountProvider);
    final workBadge = ref.watch(workerWorkNavBadgeCountProvider);
    return [
      BananiWebNavItem(
        icon: AppBottomNavIcons.workerLikes.outlined,
        selectedIcon: AppBottomNavIcons.workerLikes.filled,
        label: AppTabLabels.workerMatchesNav,
        routeTab: WorkerHomePage.tabMatches,
        badgeCount: likesBadge,
      ),
      BananiWebNavItem(
        icon: AppBottomNavIcons.workerChats.outlined,
        selectedIcon: AppBottomNavIcons.workerChats.filled,
        label: AppTabLabels.workerMessagesNav,
        routeTab: WorkerHomePage.tabMessages,
        badgeCount: chatBadge,
      ),
      BananiWebNavItem(
        icon: AppBottomNavIcons.workerDiscover.outlined,
        selectedIcon: AppBottomNavIcons.workerDiscover.filled,
        label: AppTabLabels.workerDiscoverNav,
        routeTab: WorkerHomePage.tabDiscover,
      ),
      BananiWebNavItem(
        icon: AppBottomNavIcons.workerWork.outlined,
        selectedIcon: AppBottomNavIcons.workerWork.filled,
        label: AppTabLabels.workerWorkNav,
        routeTab: WorkerHomePage.tabWork,
        badgeCount: workBadge,
      ),
      BananiWebNavItem(
        icon: AppBottomNavIcons.workerProfile.outlined,
        selectedIcon: AppBottomNavIcons.workerProfile.filled,
        label: AppTabLabels.workerProfileNav,
        routeTab: WorkerHomePage.tabProfile,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return BananiWebAppShell(
      currentIndex: _currentIndex,
      homeRoutePath: WorkerHomePage.routePath,
      navItems: _buildNavItems(),
      bottomNavStyle: CurvedNotchNavStyle.bananiWorker(),
      onIndexChanged: _onNavIndexChanged,
      body: MutualMatchRealtimeHost(
        isWorker: true,
        child: HomeNotificationBellOverlay(
          showBell: _currentIndex == discoverNavIndex,
          child: LazyIndexedTabStack(
            index: _currentIndex,
            children: _pages,
          ),
        ),
      ),
    );
  }
}
