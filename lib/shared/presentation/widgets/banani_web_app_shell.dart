import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/employer_ui_theme.dart';
import '../../../core/ui/banani_responsive.dart';
import 'banani_app_shell.dart';
import 'nav_badge_count.dart';
import 'banani_swipe_hire_theme.dart';
import 'curved_notch_bottom_nav_bar.dart';

/// Sidebar navigation item for web/desktop app shell.
class BananiWebNavItem {
  const BananiWebNavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.routeTab,
    this.badgeCount = 0,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final String routeTab;
  final int badgeCount;
}

/// On web (≥900px): left rail + centered app panel. On mobile: [bottomNav] only.
class BananiWebAppShell extends StatelessWidget {
  const BananiWebAppShell({
    required this.currentIndex,
    required this.onIndexChanged,
    required this.navItems,
    required this.body,
    required this.homeRoutePath,
    this.isEmployer = false,
    super.key,
    this.bottomNavStyle,
  });

  final int currentIndex;
  final ValueChanged<int> onIndexChanged;
  final List<BananiWebNavItem> navItems;
  final Widget body;
  final String homeRoutePath;
  final bool isEmployer;
  final CurvedNotchNavStyle? bottomNavStyle;

  static bool shouldUseSidebar(BuildContext context) =>
      BananiBreakpoints.isWebWide(context);

  void _onNavTap(BuildContext context, int index) {
    if (index == currentIndex) return;
    onIndexChanged(index);
    final tab = navItems[index].routeTab;
    context.go('$homeRoutePath?tab=$tab');
  }

  @override
  Widget build(BuildContext context) {
    final useSidebar = shouldUseSidebar(context);
    final accent =
        isEmployer ? BananiSwipeHireTheme.green : BananiSwipeHireTheme.gold;

    if (!useSidebar) {
      final curvedItems = navItems
          .map(
            (item) => CurvedNotchNavItem(
              iconOutlined: item.icon,
              iconFilled: item.selectedIcon,
              label: item.label,
              badgeCount: item.badgeCount,
            ),
          )
          .toList();

      return Scaffold(
        backgroundColor: BananiTabPalette.background,
        body: body,
        bottomNavigationBar: CurvedNotchBottomNavBar(
          currentIndex: currentIndex,
          items: curvedItems,
          style: bottomNavStyle ??
              (isEmployer
                  ? CurvedNotchNavStyle.bananiEmployer()
                  : CurvedNotchNavStyle.bananiWorker()),
          onTap: (index) => _onNavTap(context, index),
        ),
      );
    }

    return Scaffold(
      backgroundColor: BananiTabPalette.background,
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _WebSidebar(
            currentIndex: currentIndex,
            navItems: navItems,
            accent: accent,
            isEmployer: isEmployer,
            onTap: (index) => _onNavTap(context, index),
          ),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: BananiBreakpoints.appPanelMaxWidth(context),
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: BananiTabPalette.background,
                    border: Border(
                      left: BorderSide(
                        color: BananiTabPalette.border.withValues(alpha: 0.5),
                      ),
                      right: BorderSide(
                        color: BananiTabPalette.border.withValues(alpha: 0.5),
                      ),
                    ),
                  ),
                  child: body,
                ),
              ),
            ),
          ),
          if (MediaQuery.sizeOf(context).width >= BananiBreakpoints.desktop)
            const SizedBox(width: 48),
        ],
      ),
    );
  }
}

class _WebSidebar extends StatelessWidget {
  const _WebSidebar({
    required this.currentIndex,
    required this.navItems,
    required this.accent,
    required this.isEmployer,
    required this.onTap,
  });

  final int currentIndex;
  final List<BananiWebNavItem> navItems;
  final Color accent;
  final bool isEmployer;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width >= BananiBreakpoints.desktop
        ? 260.0
        : 220.0;

    return Container(
      width: width,
      decoration: BoxDecoration(
        color: BananiSwipeHireTheme.cardDark,
        border: Border(
          right: BorderSide(color: BananiTabPalette.border.withValues(alpha: 0.8)),
        ),
      ),
      child: SafeArea(
        right: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 12, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: isEmployer
                            ? [
                                EmployerUiTheme.accent,
                                EmployerUiTheme.accentMuted,
                              ]
                            : [
                                BananiSwipeHireTheme.accent,
                                BananiSwipeHireTheme.accent.withValues(alpha: 0.75),
                              ],
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      isEmployer ? Icons.business_rounded : Icons.work_rounded,
                      color: isEmployer
                          ? EmployerUiTheme.onAccent
                          : BananiSwipeHireTheme.goldForeground,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'WorkNow',
                          style: TextStyle(
                            color: BananiTabPalette.textPrimary,
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                            letterSpacing: -0.3,
                          ),
                        ),
                        Text(
                          'SwipeHire',
                          style: TextStyle(
                            color: BananiTabPalette.textMuted,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (!isEmployer) ...[
                const SizedBox(height: 8),
                Text(
                  'WORKER APP',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                    color: accent.withValues(alpha: 0.9),
                  ),
                ),
              ],
              const SizedBox(height: 24),
              Expanded(
                child: ListView.builder(
                  itemCount: navItems.length,
                  itemBuilder: (context, index) {
                    final item = navItems[index];
                    final selected = index == currentIndex;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Material(
                        color: selected
                            ? accent.withValues(alpha: 0.15)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                        child: InkWell(
                          onTap: () => onTap(index),
                          borderRadius: BorderRadius.circular(12),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 12,
                            ),
                            child: Row(
                              children: [
                                Stack(
                                  clipBehavior: Clip.none,
                                  children: [
                                    Icon(
                                      selected ? item.selectedIcon : item.icon,
                                      size: 22,
                                      color: selected
                                          ? accent
                                          : BananiTabPalette.textMuted,
                                    ),
                                    NavBadgeCount(count: item.badgeCount),
                                  ],
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    item.label,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: selected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color: selected
                                          ? BananiTabPalette.textPrimary
                                          : BananiTabPalette.textMuted,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              if (kIsWeb)
                Text(
                  'Web',
                  style: TextStyle(
                    fontSize: 10,
                    color: BananiTabPalette.textMuted.withValues(alpha: 0.6),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
