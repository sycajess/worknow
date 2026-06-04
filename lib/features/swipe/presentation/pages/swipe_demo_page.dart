import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/worknow_banani_palette.dart';
import '../../../../core/sync/action_sync.dart';
import '../../../../core/ui/app_async_state.dart';
import '../../../../core/ui/responsive_content.dart';
import '../../../auth/domain/models/app_user_role.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../models/swipe_discovery_filters.dart';
import '../models/swipe_discovery_mode.dart';
import '../models/swipe_profile_card_item.dart';
import '../providers/swipe_action_providers.dart';
import '../providers/swipe_feed_providers.dart';
import '../widgets/swipe_card_stack.dart';
import '../widgets/swipe_profile_card_stack.dart';

class SwipeDemoPage extends ConsumerStatefulWidget {
  const SwipeDemoPage({super.key});

  static const String routeName = 'swipe-demo';
  static const String routePath = '/worker/swipe-demo';

  @override
  ConsumerState<SwipeDemoPage> createState() => _SwipeDemoPageState();
}

class _SwipeDemoPageState extends ConsumerState<SwipeDemoPage> {
  @override
  Widget build(BuildContext context) {
    final feedState = ref.watch(
      swipeFeedControllerProvider(SwipeDiscoveryMode.workerJobs),
    );
    final feedController = ref.read(
      swipeFeedControllerProvider(SwipeDiscoveryMode.workerJobs).notifier,
    );
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4FF),
      body: SafeArea(
        child: ResponsiveContent(
          maxWidth: 1080,
          child: Column(
            children: [
              _DiscoverAppBar(
                hasActiveFilters: feedState.filters.hasActiveFilters,
                onFilterTap: () => _openFilterSheet(feedState.filters),
                onResetTap: feedState.filters.hasActiveFilters
                    ? feedController.resetFilters
                    : null,
              ),
              _ActiveFilterChips(
                filters: feedState.filters,
                onRemoveDistance: feedState.filters.hasActiveFilters &&
                    feedState.filters.maxDistanceKm <
                        SwipeDiscoveryFilters.defaults().maxDistanceKm
                    ? feedController.clearDistanceFilter
                    : null,
                onRemovePay:
                    (feedState.filters.minPay > 0 ||
                        feedState.filters.maxPay < 300)
                    ? feedController.clearPayFilter
                    : null,
                onRemoveRole:
                    (feedState.filters.roleCategory?.isNotEmpty == true)
                    ? feedController.clearRoleFilter
                    : null,
                onRemoveSkills: feedState.filters.skills.isNotEmpty
                    ? feedController.clearSkillsFilter
                    : null,
                onRemoveAvailability:
                    feedState.filters.availabilityWindows.isNotEmpty
                    ? feedController.clearAvailabilityFilter
                    : null,
                onRemoveVisaStatus:
                    (feedState.filters.visaStatus?.isNotEmpty == true)
                    ? feedController.clearVisaStatusFilter
                    : null,
              ),
              if (feedState.isLoadingInitial)
                const Expanded(child: AppLoadingState())
              else if (feedState.errorMessage != null &&
                  feedState.cards.isEmpty)
                Expanded(
                  child: AppErrorState(
                    message: feedState.errorMessage!,
                    onRetry: feedController.loadInitial,
                  ),
                )
              else if (feedState.cards.isEmpty)
                const Expanded(
                  child: AppEmptyState(
                    message: 'No cards available right now.',
                  ),
                )
              else
                Expanded(
                  child: SwipeProfileCardStack(
                    cards: feedState.cards,
                    onLike: (card, method) =>
                        _onDecision(card, SwipeDecision.like, method),
                    onPass: (card, method) =>
                        _onDecision(card, SwipeDecision.pass, method),
                    onCardChanged: (card) {
                      if (card != null) {
                        feedController.prefetchIfNeeded(currentCardId: card.id);
                      }
                    },
                  ),
                ),
              if (feedState.isLoadingMore)
                const LinearProgressIndicator(minHeight: 3),
              if (feedState.errorMessage != null && feedState.cards.isNotEmpty)
                _InlineError(
                  message: feedState.errorMessage!,
                  onRetry: feedController.loadMore,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _onDecision(
    SwipeProfileCardItem card,
    SwipeDecision decision,
    SwipeInputMethod method,
  ) async {
    final feedController = ref.read(
      swipeFeedControllerProvider(SwipeDiscoveryMode.workerJobs).notifier,
    );
    final isNew = feedController.commitDeckDecision(
      card: card,
      decision: decision,
    );
    if (!isNew) return;

    final authUser = ref.read(authRepositoryProvider).getCurrentUser();
    if (authUser == null) return;

    final firestore = ref.read(firebaseFirestoreProvider);
    final actorProfileSnapshot = await firestore
        .collection('users')
        .doc(authUser.uid)
        .get();
    final actorRole = actorProfileSnapshot.data()?['role'] as String?;
    final jobId = await _resolveJobIdForDecision(
      actorUid: authUser.uid,
      actorRole: actorRole,
      decision: decision,
    );
    if (decision == SwipeDecision.like && jobId == null) return;

    final sync = ref.read(actionSyncControllerProvider.notifier);
    final swipeRepo = ref.read(swipeActionRepositoryProvider);
    final resolvedRole =
        actorRole?.trim().toLowerCase() ?? AppUserRole.worker.value;
    final targetRole = resolvedRole == AppUserRole.employer.value
        ? AppUserRole.worker.value
        : AppUserRole.employer.value;

    Future<void> saveSwipe() {
      return swipeRepo.saveSwipeAction(
        actorUid: authUser.uid,
        targetId: card.id,
        actorRole: resolvedRole,
        targetRole: targetRole,
        action: decision.name,
        sourceScreen: SwipeDemoPage.routePath,
        inputMethod: method.name,
        jobId: jobId,
      );
    }

    try {
      await sync.runWithRetry(saveSwipe);
    } catch (_) {
      await sync.enqueue(
        label: 'swipe_decision_${decision.name}_${card.id}',
        action: saveSwipe,
      );
    }
  }

  Future<String?> _resolveJobIdForDecision({
    required String actorUid,
    required String? actorRole,
    required SwipeDecision decision,
  }) async {
    if (decision != SwipeDecision.like) return null;
    if (actorRole?.trim().toLowerCase() != AppUserRole.employer.value) {
      return null;
    }
    final firestore = ref.read(firebaseFirestoreProvider);
    final activePostingQuery = await firestore
        .collection('job_postings')
        .where('employerUid', isEqualTo: actorUid)
        .where('status', isEqualTo: 'active')
        .limit(1)
        .get();
    if (activePostingQuery.docs.isEmpty) {
      return null;
    }
    return activePostingQuery.docs.first.id;
  }

  Future<void> _openFilterSheet(SwipeDiscoveryFilters initialFilters) async {
    final updated = await showModalBottomSheet<SwipeDiscoveryFilters>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _WorkerFilterSheet(initial: initialFilters),
    );
    if (updated == null || !mounted) return;
    await ref
        .read(
          swipeFeedControllerProvider(SwipeDiscoveryMode.workerJobs).notifier,
        )
        .applyFilters(updated);
  }
}

class _InlineError extends StatelessWidget {
  const _InlineError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: Color(0xFFEF4444), size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: Color(0xFFEF4444), fontSize: 13),
            ),
          ),
          TextButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}

class _DiscoverAppBar extends StatelessWidget {
  const _DiscoverAppBar({
    required this.hasActiveFilters,
    required this.onFilterTap,
    this.onResetTap,
  });

  final bool hasActiveFilters;
  final VoidCallback onFilterTap;
  final VoidCallback? onResetTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 16, 8),
      child: Row(
        children: [
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Discover',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF0F172A),
                  letterSpacing: -0.5,
                ),
              ),
              Text(
                'Find your next opportunity',
                style: TextStyle(
                  fontSize: 13,
                  color: Color(0xFF64748B),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const Spacer(),
          GestureDetector(
            onTap: onFilterTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: hasActiveFilters
                    ? WorkNowBananiPalette.primary
                    : Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: hasActiveFilters
                        ? WorkNowBananiPalette.primary.withValues(alpha: 0.3)
                        : Colors.black.withValues(alpha: 0.08),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.tune_rounded,
                    size: 18,
                    color: hasActiveFilters
                        ? Colors.white
                        : const Color(0xFF0F172A),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Filters',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: hasActiveFilters
                          ? Colors.white
                          : const Color(0xFF0F172A),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (onResetTap != null) ...[
            const SizedBox(width: 8),
            GestureDetector(
              onTap: onResetTap,
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.refresh_rounded,
                  size: 18,
                  color: Color(0xFF64748B),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ActiveFilterChips extends StatelessWidget {
  const _ActiveFilterChips({
    required this.filters,
    required this.onRemoveDistance,
    required this.onRemovePay,
    required this.onRemoveRole,
    required this.onRemoveSkills,
    required this.onRemoveAvailability,
    required this.onRemoveVisaStatus,
  });

  final SwipeDiscoveryFilters filters;
  final VoidCallback? onRemoveDistance;
  final VoidCallback? onRemovePay;
  final VoidCallback? onRemoveRole;
  final VoidCallback? onRemoveSkills;
  final VoidCallback? onRemoveAvailability;
  final VoidCallback? onRemoveVisaStatus;

  @override
  Widget build(BuildContext context) {
    final chips = <Widget>[
      if (onRemoveDistance != null)
        _FilterChip(
          label: '${filters.maxDistanceKm.toStringAsFixed(0)} km',
          icon: Icons.location_on_rounded,
          onRemove: onRemoveDistance!,
        ),
      if (onRemovePay != null)
        _FilterChip(
          label: 'Pay ${filters.minPay}–${filters.maxPay}',
          icon: Icons.payments_rounded,
          onRemove: onRemovePay!,
        ),
      if (onRemoveRole != null)
        _FilterChip(
          label: filters.roleCategory ?? 'Role',
          icon: Icons.work_outline_rounded,
          onRemove: onRemoveRole!,
        ),
      if (onRemoveSkills != null)
        _FilterChip(
          label: 'Skills',
          icon: Icons.star_outline_rounded,
          onRemove: onRemoveSkills!,
        ),
      if (onRemoveAvailability != null)
        _FilterChip(
          label: 'Availability',
          icon: Icons.schedule_rounded,
          onRemove: onRemoveAvailability!,
        ),
      if (onRemoveVisaStatus != null)
        _FilterChip(
          label: filters.visaStatus ?? 'Visa',
          icon: Icons.article_outlined,
          onRemove: onRemoveVisaStatus!,
        ),
    ];

    if (chips.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: 38,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        scrollDirection: Axis.horizontal,
        itemCount: chips.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) => chips[i],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.icon,
    required this.onRemove,
  });

  final String label;
  final IconData icon;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: WorkNowBananiPalette.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: WorkNowBananiPalette.primary.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: WorkNowBananiPalette.primary),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: WorkNowBananiPalette.primary,
            ),
          ),
          const SizedBox(width: 5),
          GestureDetector(
            onTap: onRemove,
            child: const Icon(
              Icons.close_rounded,
              size: 14,
              color: WorkNowBananiPalette.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _WorkerFilterSheet extends StatefulWidget {
  const _WorkerFilterSheet({required this.initial});

  final SwipeDiscoveryFilters initial;

  @override
  State<_WorkerFilterSheet> createState() => _WorkerFilterSheetState();
}

class _WorkerFilterSheetState extends State<_WorkerFilterSheet> {
  late double _maxDistanceKm;
  late RangeValues _payRange;
  String? _roleCategory;
  late Set<String> _skills;
  late Set<String> _availabilityWindows;
  String? _visaStatus;

  static const List<String> _roles = <String>[
    'Barista',
    'Warehouse Assistant',
    'Retail Assistant',
    'Kitchen Helper',
    'Care Assistant',
    'Delivery Rider',
    'Receptionist',
    'Storekeeper',
    'Hostess',
  ];
  static const List<String> _skillsOptions = <String>[
    'coffee prep',
    'customer service',
    'inventory',
    'cash handling',
    'communication',
    'route navigation',
  ];
  static const List<String> _availabilityOptions = <String>[
    'evening availability',
    'full-time',
    'weekends',
    'morning shifts',
    'night shifts',
    'flexible',
    'weekdays',
    'evenings',
  ];

  @override
  void initState() {
    super.initState();
    _maxDistanceKm = widget.initial.maxDistanceKm;
    _payRange = RangeValues(
      widget.initial.minPay.toDouble(),
      widget.initial.maxPay.toDouble(),
    );
    _roleCategory = widget.initial.roleCategory;
    _skills = {...widget.initial.skills};
    _availabilityWindows = {...widget.initial.availabilityWindows};
    _visaStatus = widget.initial.visaStatus;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Worker Filters',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          Text('Distance radius: ${_maxDistanceKm.toStringAsFixed(1)} km'),
          Slider(
            value: _maxDistanceKm,
            min: 1,
            max: 10,
            divisions: 18,
            label: _maxDistanceKm.toStringAsFixed(1),
            onChanged: (value) => setState(() => _maxDistanceKm = value),
          ),
          const SizedBox(height: 8),
          Text(
            'Pay range: ${_payRange.start.round()} - ${_payRange.end.round()}',
          ),
          RangeSlider(
            values: _payRange,
            min: 0,
            max: 300,
            divisions: 30,
            labels: RangeLabels(
              _payRange.start.round().toString(),
              _payRange.end.round().toString(),
            ),
            onChanged: (value) => setState(() => _payRange = value),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String?>(
            value: _roleCategory,
            decoration: const InputDecoration(labelText: 'Role category'),
            items: <DropdownMenuItem<String?>>[
              const DropdownMenuItem<String?>(
                value: null,
                child: Text('All roles'),
              ),
              ..._roles.map(
                (role) =>
                    DropdownMenuItem<String?>(value: role, child: Text(role)),
              ),
            ],
            onChanged: (value) => setState(() => _roleCategory = value),
          ),
          const SizedBox(height: 8),
          const Text('Skills (employer discovery)'),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: _skillsOptions
                .map(
                  (skill) => FilterChip(
                    label: Text(skill),
                    selected: _skills.contains(skill),
                    onSelected: (selected) {
                      setState(() {
                        if (selected) {
                          _skills.add(skill);
                        } else {
                          _skills.remove(skill);
                        }
                      });
                    },
                  ),
                )
                .toList(growable: false),
          ),
          const SizedBox(height: 8),
          const Text('Availability window (employer discovery)'),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: _availabilityOptions
                .map(
                  (window) => FilterChip(
                    label: Text(window),
                    selected: _availabilityWindows.contains(window),
                    onSelected: (selected) {
                      setState(() {
                        if (selected) {
                          _availabilityWindows.add(window);
                        } else {
                          _availabilityWindows.remove(window);
                        }
                      });
                    },
                  ),
                )
                .toList(growable: false),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String?>(
            value: _visaStatus,
            decoration: const InputDecoration(labelText: 'Visa status'),
            items: const <DropdownMenuItem<String?>>[
              DropdownMenuItem<String?>(
                value: null,
                child: Text('Any visa status'),
              ),
              DropdownMenuItem<String?>(
                value: 'authorized',
                child: Text('Authorized'),
              ),
              DropdownMenuItem<String?>(
                value: 'needs_sponsorship',
                child: Text('Needs sponsorship'),
              ),
            ],
            onChanged: (value) => setState(() => _visaStatus = value),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.of(
                    context,
                  ).pop(SwipeDiscoveryFilters.defaults()),
                  child: const Text('Reset'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton(
                  onPressed: () {
                    Navigator.of(context).pop(
                      SwipeDiscoveryFilters(
                        maxDistanceKm: _maxDistanceKm,
                        minPay: _payRange.start.round(),
                        maxPay: _payRange.end.round(),
                        roleCategory: _roleCategory?.trim().isEmpty == true
                            ? null
                            : _roleCategory,
                        skills: _skills,
                        availabilityWindows: _availabilityWindows,
                        visaStatus: _visaStatus?.trim().isEmpty == true
                            ? null
                            : _visaStatus,
                      ),
                    );
                  },
                  child: const Text('Apply'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
