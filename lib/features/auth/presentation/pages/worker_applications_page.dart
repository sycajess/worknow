// worker_applications_page.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/worknow_banani_palette.dart';
import 'worker_discover_page.dart';
import 'worker_home_page.dart';
import 'worker_messages_page.dart';
import '../../../worker_profile/presentation/pages/worker_profile_summary_page.dart';

const Color _workerBg = Color(0xFF0A0A0F);
const Color _workerSurface = Color(0xFF000000);
const Color _workerSurfaceAlt = Color(0xFF141414);
const Color _workerAccent = Color(0xFFF5C542);
const Color _workerTextMuted = Color(0xFFB1AFA6);

class WorkerApplicationsPage extends StatefulWidget {
  const WorkerApplicationsPage({super.key});

  static const String routeName = 'worker-applications';
  static const String routePath = '/worker/applications';

  @override
  State<WorkerApplicationsPage> createState() => _WorkerApplicationsPageState();
}

class _WorkerApplicationsPageState extends State<WorkerApplicationsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _currentIndex = 2;
  int _selectedTab = 0;

  final _tabs = ['All', 'Active', 'Interviews', 'Completed'];

  final List<_ApplicationItem> _applications = const <_ApplicationItem>[];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
    _tabController.addListener(() {
      if (_tabController.indexIsChanging) return;
      setState(() => _selectedTab = _tabController.index);
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<_ApplicationItem> get _filteredApps {
    switch (_selectedTab) {
      case 1:
        return _applications
            .where((a) => a.status == _AppStatus.pending || a.status == _AppStatus.review)
            .toList();
      case 2:
        return _applications.where((a) => a.status == _AppStatus.interview).toList();
      case 3:
        return _applications
            .where((a) => a.status == _AppStatus.accepted || a.status == _AppStatus.rejected)
            .toList();
      default:
        return _applications;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _workerBg,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _ApplicationsHeader(apps: _applications)),
          SliverToBoxAdapter(
            child: Container(
              color: _workerSurface,
              child: TabBar(
                controller: _tabController,
                labelColor: _workerAccent,
                unselectedLabelColor: _workerTextMuted,
                labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
                indicatorColor: _workerAccent,
                indicatorWeight: 3,
                indicatorSize: TabBarIndicatorSize.label,
                tabs: _tabs.map((t) => Tab(text: t)).toList(),
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 16)),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final filtered = _filteredApps;
                if (filtered.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(40),
                    child: Center(
                      child: Text(
                        'No applications here yet.',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                  );
                }
                return _AppCard(app: filtered[index]);
              },
              childCount: _filteredApps.isEmpty ? 1 : _filteredApps.length,
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
      bottomNavigationBar: _CustomBottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          if (index == _currentIndex) return;
          setState(() => _currentIndex = index);
          switch (index) {
            case 0:
              context.go(WorkerHomePage.routePath);
              break;
            case 1:
              context.go(WorkerDiscoverPage.routePath);
              break;
            case 3:
              context.go(WorkerMessagesPage.routePath);
              break;
            case 4:
              context.go(WorkerProfileSummaryPage.routePath);
              break;
            default:
              break;
          }
        },
      ),
    );
  }
}

class _ApplicationsHeader extends StatelessWidget {
  final List<_ApplicationItem> apps;

  const _ApplicationsHeader({required this.apps});

  int get _activeCount => apps.where((a) => a.status == _AppStatus.pending || a.status == _AppStatus.review).length;
  int get _interviewCount => apps.where((a) => a.status == _AppStatus.interview).length;
  int get _acceptedCount => apps.where((a) => a.status == _AppStatus.accepted).length;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 60, 20, 28),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [_workerBg, _workerSurfaceAlt],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Track your progress',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.8),
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'My Applications',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.description_outlined, color: Colors.white, size: 16),
                    const SizedBox(width: 6),
                    Text(
                      '${apps.length} Total',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              _HeaderStat(value: '$_activeCount', label: 'In Review', color: const Color(0xFFFBBF24)),
              const SizedBox(width: 12),
              _HeaderStat(value: '$_interviewCount', label: 'Interviews', color: const Color(0xFF34D399)),
              const SizedBox(width: 12),
              _HeaderStat(value: '$_acceptedCount', label: 'Accepted', color: Colors.white),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeaderStat extends StatelessWidget {
  final String value;
  final String label;
  final Color color;

  const _HeaderStat({required this.value, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: _workerSurfaceAlt,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.8),
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AppCard extends StatelessWidget {
  final _ApplicationItem app;

  const _AppCard({required this.app});

  Color get _statusBg {
    switch (app.status) {
      case _AppStatus.accepted:
        return WorkNowBananiPalette.success.withValues(alpha: 0.1);
      case _AppStatus.rejected:
        return const Color(0xFFEF4444).withValues(alpha: 0.1);
      case _AppStatus.interview:
        return WorkNowBananiPalette.primary.withValues(alpha: 0.1);
      case _AppStatus.review:
        return WorkNowBananiPalette.primary.withValues(alpha: 0.1);
      case _AppStatus.pending:
        return const Color(0xFFF59E0B).withValues(alpha: 0.1);
    }
  }

  Color get _statusColor {
    switch (app.status) {
      case _AppStatus.accepted:
        return WorkNowBananiPalette.success;
      case _AppStatus.rejected:
        return const Color(0xFFEF4444);
      case _AppStatus.interview:
        return WorkNowBananiPalette.primary;
      case _AppStatus.review:
        return WorkNowBananiPalette.primaryEnd;
      case _AppStatus.pending:
        return const Color(0xFFF59E0B);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 7),
      child: Container(
        decoration: BoxDecoration(
          color: _workerSurfaceAlt,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 14,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [app.color, app.color.withValues(alpha: 0.7)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Icon(app.logo, color: Colors.white, size: 26),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          app.jobTitle,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${app.company} · ${app.location}',
                          style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: _statusBg,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      app.statusLabel,
                      style: TextStyle(
                        fontSize: 11,
                        color: _statusColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              height: 1,
              color: const Color(0xFFF3F4F6),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Icon(Icons.calendar_today_outlined, size: 13, color: Colors.grey[500]),
                  const SizedBox(width: 5),
                  Text(
                    'Applied ${app.appliedDate}',
                    style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                  ),
                  if (app.interviewDate != null) ...[
                    const SizedBox(width: 16),
                    Icon(Icons.videocam_outlined, size: 13, color: _statusColor),
                    const SizedBox(width: 5),
                    Text(
                      app.interviewDate!,
                      style: TextStyle(
                        fontSize: 12,
                        color: _statusColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                  const Spacer(),
                  if (app.status == _AppStatus.interview)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [_workerAccent, _workerAccent],
                        ),
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: _workerAccent.withValues(alpha: 0.28),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Text(
                        'Prepare',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (app.status != _AppStatus.rejected && app.status != _AppStatus.accepted)
              _ProgressTracker(status: app.status),
          ],
        ),
      ),
    );
  }
}

class _ProgressTracker extends StatelessWidget {
  final _AppStatus status;

  const _ProgressTracker({required this.status});

  int get _activeStep {
    switch (status) {
      case _AppStatus.pending:
        return 0;
      case _AppStatus.review:
        return 1;
      case _AppStatus.interview:
        return 2;
      default:
        return 3;
    }
  }

  @override
  Widget build(BuildContext context) {
    final steps = ['Applied', 'Review', 'Interview', 'Offer'];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Row(
        children: List.generate(steps.length * 2 - 1, (i) {
          if (i.isOdd) {
            final stepIndex = i ~/ 2;
            final isActive = stepIndex < _activeStep;
            return Expanded(
              child: Container(
                height: 2,
                color: isActive ? WorkNowBananiPalette.primary : const Color(0xFFE5E7EB),
              ),
            );
          }
          final stepIndex = i ~/ 2;
          final isDone = stepIndex < _activeStep;
          final isCurrent = stepIndex == _activeStep;
          return Column(
            children: [
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: isDone
                      ? WorkNowBananiPalette.primary
                      : isCurrent
                          ? Colors.white
                          : const Color(0xFFE5E7EB),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isCurrent ? WorkNowBananiPalette.primary : Colors.transparent,
                    width: 2,
                  ),
                ),
                child: isDone
                    ? const Icon(Icons.check_rounded, color: Colors.white, size: 12)
                    : isCurrent
                        ? Container(
                            margin: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: WorkNowBananiPalette.primary,
                              shape: BoxShape.circle,
                            ),
                          )
                        : null,
              ),
              const SizedBox(height: 4),
              Text(
                steps[stepIndex],
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
                  color: isCurrent ? WorkNowBananiPalette.primary : Colors.grey[400],
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}

enum _AppStatus { pending, review, interview, accepted, rejected }

class _ApplicationItem {
  final String jobTitle;
  final String company;
  final String location;
  final String appliedDate;
  final _AppStatus status;
  final String statusLabel;
  final IconData logo;
  final Color color;
  final String? interviewDate;

  const _ApplicationItem({
    required this.jobTitle,
    required this.company,
    required this.location,
    required this.appliedDate,
    required this.status,
    required this.statusLabel,
    required this.logo,
    required this.color,
    required this.interviewDate,
  });
}

class _CustomBottomNavBar extends StatelessWidget {
  const _CustomBottomNavBar({
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final Function(int) onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 85,
      decoration: BoxDecoration(
        color: _workerSurface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 25,
            offset: const Offset(0, -8),
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: CurvedBottomNavPainter(),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(0, Icons.home_rounded, 'Home'),
              _buildNavItem(1, Icons.search_rounded, 'Discover'),
              _buildNavItem(2, Icons.work_outline_rounded, 'Jobs'),
              _buildNavItem(3, Icons.chat_bubble_outline_rounded, 'Messages'),
              _buildNavItem(4, Icons.person_outline_rounded, 'Profile'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    final isSelected = currentIndex == index;
    return GestureDetector(
      onTap: () => onTap(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOutCubic,
        padding: EdgeInsets.only(top: isSelected ? 8 : 12, bottom: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeOutCubic,
              transform: Matrix4.translationValues(0, isSelected ? -12 : 0, 0),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isSelected
                      ? WorkNowBananiPalette.primary.withValues(alpha: 0.1)
                      : Colors.transparent,
                  shape: BoxShape.circle,
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: _workerAccent.withValues(alpha: 0.35),
                            blurRadius: 12,
                            spreadRadius: 2,
                            offset: const Offset(0, 6),
                          ),
                        ]
                      : [],
                ),
                child: Icon(
                  icon,
                  color: isSelected ? _workerAccent : _workerTextMuted,
                  size: isSelected ? 32 : 26,
                ),
              ),
            ),
            const SizedBox(height: 4),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 300),
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? _workerAccent : _workerTextMuted,
              ),
              child: Text(label),
            ),
          ],
        ),
      ),
    );
  }
}

class CurvedBottomNavPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = _workerSurface
      ..style = PaintingStyle.fill;

    final path = Path();
    path.moveTo(0, 30);
    path.quadraticBezierTo(size.width * 0.25, 10, size.width * 0.5, 25);
    path.quadraticBezierTo(size.width * 0.75, 40, size.width, 30);
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
