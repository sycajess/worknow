import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/job_taxonomy/hospitality_skills.dart';
import '../../../../core/logging/app_logger.dart';
import '../../../../core/theme/worknow_banani_palette.dart';
import '../../../../core/ui/worknow_snackbar.dart';
import '../../../auth/presentation/pages/worker_home_page.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../worker_profile/presentation/providers/worker_profile_providers.dart';

class WorkerJobPreferencesPage extends ConsumerStatefulWidget {
  const WorkerJobPreferencesPage({super.key});



  static const String routeName = 'worker-job-preferences';

  static const String routePath = '/onboarding/worker-job-preferences';



  @override
  ConsumerState<WorkerJobPreferencesPage> createState() =>
      _WorkerJobPreferencesPageState();
}

class _WorkerJobPreferencesPageState extends ConsumerState<WorkerJobPreferencesPage>
    with TickerProviderStateMixin {
  final Set<String> _selected = {};
  bool _saving = false;

  static const int _max = 5;

  static const int _min = 1;



  late final AnimationController _entryCtrl;

  late final Animation<Offset> _slideIn;



  static final List<_JobCategory> _categories = [
    _JobCategory('Restaurants', Icons.restaurant_rounded, WorkNowBananiPalette.primary, const Color(0x1AFF416C)),
    _JobCategory('Hotels', Icons.hotel_rounded, WorkNowBananiPalette.primaryEnd, const Color(0x1AFF6B8B)),
    _JobCategory('Bars & Pubs', Icons.local_bar_rounded, WorkNowBananiPalette.primary, const Color(0x1AFF416C)),
    _JobCategory('Cafés', Icons.local_cafe_rounded, WorkNowBananiPalette.primaryEnd, const Color(0x1AFF6B8B)),
    _JobCategory('Catering', Icons.celebration_rounded, WorkNowBananiPalette.primary, const Color(0x1AFF416C)),
    _JobCategory('Events', Icons.festival_rounded, WorkNowBananiPalette.primaryEnd, const Color(0x1AFF6B8B)),
    _JobCategory('Quick Service', Icons.fastfood_rounded, WorkNowBananiPalette.primary, const Color(0x1AFF416C)),
    _JobCategory('Resorts', Icons.beach_access_rounded, WorkNowBananiPalette.primaryEnd, const Color(0x1AFF6B8B)),
    _JobCategory('Nightlife', Icons.nightlife_rounded, WorkNowBananiPalette.foreground, const Color(0xFF1A1D28)),
  ];



  @override

  void initState() {

    super.initState();

    _entryCtrl = AnimationController(

      vsync: this,

      duration: const Duration(milliseconds: 500),

    );

    _slideIn = Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero)

        .animate(CurvedAnimation(parent: _entryCtrl, curve: Curves.easeOut));

    _entryCtrl.forward();

  }



  @override

  void dispose() {

    _entryCtrl.dispose();

    super.dispose();

  }



  void _toggle(String label) {

    setState(() {

      if (_selected.contains(label)) {

        _selected.remove(label);

      } else if (_selected.length < _max) {

        _selected.add(label);

      }

    });

  }



  Future<void> _finish() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      final user = ref.read(authRepositoryProvider).getCurrentUser();
      if (user != null && _selected.isNotEmpty) {
        final repo = ref.read(workerProfileRepositoryProvider);
        final existing = await repo.fetchByUid(user.uid);
        final interests = _selected.toList(growable: false);
        final now = DateTime.now();
        if (existing != null) {
          await repo.upsert(
            existing.copyWith(
              roleInterests: interests,
              updatedAt: now,
            ),
          );
        }
      }
    } catch (e, st) {
      appLogger.e('worker_job_preferences_save', error: e, stackTrace: st);
      if (mounted) {
        context.showWorkNowSnackBar(
          'Could not save venue preferences. You can update them later in Profile.',
          variant: WorkNowSnackBarVariant.warning,
        );
      }
    }
    if (!mounted) return;
    setState(() => _saving = false);
    context.go(WorkerHomePage.routePath);
  }



  @override

  Widget build(BuildContext context) {

    final canContinue = _selected.length >= _min;



    return Scaffold(

      backgroundColor: WorkNowBananiPalette.background,

      body: SafeArea(

        child: SlideTransition(

          position: _slideIn,

          child: Column(

            children: [

              _TopBar(onSkip: _finish),

              Expanded(

                child: ListView(

                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),

                  children: [

                    _Header(selectedCount: _selected.length, max: _max),

                    const SizedBox(height: 20),

                    GridView.count(

                      crossAxisCount: 3,

                      shrinkWrap: true,

                      physics: const NeverScrollableScrollPhysics(),

                      crossAxisSpacing: 10,

                      mainAxisSpacing: 10,

                      childAspectRatio: 0.9,

                      children: _categories

                          .map(

                            (cat) => _CategoryTile(

                              category: cat,

                              isSelected: _selected.contains(cat.label),

                              isDisabled:

                                  _selected.length >= _max &&

                                  !_selected.contains(cat.label),

                              onTap: () => _toggle(cat.label),

                            ),

                          )

                          .toList(),

                    ),

                    const SizedBox(height: 20),

                    _InfoBanner(),

                    const SizedBox(height: 24),

                    _ActionButton(

                      onTap: canContinue ? _finish : null,

                      label: canContinue

                          ? 'Continue  →'

                          : 'Select at least $_min venue type',

                      active: canContinue,

                    ),

                  ],

                ),

              ),

            ],

          ),

        ),

      ),

    );

  }

}



class _TopBar extends StatelessWidget {

  const _TopBar({required this.onSkip});

  final VoidCallback onSkip;



  @override

  Widget build(BuildContext context) {

    return Padding(

      padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),

      child: Row(

        children: [

          IconButton(

            icon: const Icon(Icons.arrow_back_rounded),

            onPressed: () => Navigator.maybePop(context),

            color: WorkNowBananiPalette.foreground,

          ),

          const Spacer(),

          TextButton(

            onPressed: onSkip,

            child: const Text(

              'Skip',

              style: TextStyle(
                color: WorkNowBananiPalette.mutedForeground,
                fontWeight: FontWeight.w600,
              ),

            ),

          ),

        ],

      ),

    );

  }

}



class _Header extends StatelessWidget {

  const _Header({required this.selectedCount, required this.max});

  final int selectedCount;

  final int max;



  @override

  Widget build(BuildContext context) {

    return Column(

      children: [

        Container(

          width: 64,

          height: 64,

          decoration: BoxDecoration(

            gradient: WorkNowBananiPalette.primaryButton,

            borderRadius: BorderRadius.circular(20),

            boxShadow: [

              BoxShadow(

                color: WorkNowBananiPalette.primary.withValues(alpha: 0.35),

                blurRadius: 20,

                offset: const Offset(0, 8),

              ),

            ],

          ),

          child: const Icon(Icons.local_dining_rounded, color: Colors.white, size: 32),

        ),

        const SizedBox(height: 14),

        const Text(

          'Where do you want\nto work in hospitality?',

          textAlign: TextAlign.center,

          style: TextStyle(

            fontSize: 24,

            fontWeight: FontWeight.w900,

            color: WorkNowBananiPalette.foreground,

            height: 1.2,

            letterSpacing: -0.5,

          ),

        ),

        const SizedBox(height: 8),

        Text(

          '${AppBranding.industryTagline} • Pick up to $max',

          textAlign: TextAlign.center,

          style: const TextStyle(

            fontSize: 13,

            color: WorkNowBananiPalette.mutedForeground,

            fontWeight: FontWeight.w500,

          ),

        ),

        const SizedBox(height: 12),

        Row(

          mainAxisAlignment: MainAxisAlignment.center,

          children: List.generate(

            max,

            (i) => AnimatedContainer(

              duration: const Duration(milliseconds: 300),

              margin: const EdgeInsets.symmetric(horizontal: 3),

              width: i < selectedCount ? 20 : 8,

              height: 8,

              decoration: BoxDecoration(

                color: i < selectedCount
                    ? WorkNowBananiPalette.primary
                    : WorkNowBananiPalette.muted,

                borderRadius: BorderRadius.circular(4),

              ),

            ),

          ),

        ),

      ],

    );

  }

}



class _CategoryTile extends StatefulWidget {

  const _CategoryTile({

    required this.category,

    required this.isSelected,

    required this.isDisabled,

    required this.onTap,

  });



  final _JobCategory category;

  final bool isSelected;

  final bool isDisabled;

  final VoidCallback onTap;



  @override

  State<_CategoryTile> createState() => _CategoryTileState();

}



class _CategoryTileState extends State<_CategoryTile>

    with SingleTickerProviderStateMixin {

  late final AnimationController _ctrl;

  late final Animation<double> _scale;



  @override

  void initState() {

    super.initState();

    _ctrl = AnimationController(

      vsync: this,

      duration: const Duration(milliseconds: 120),

    );

    _scale = Tween<double>(begin: 1.0, end: 0.92).animate(

      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),

    );

  }



  @override

  void dispose() {

    _ctrl.dispose();

    super.dispose();

  }



  @override

  Widget build(BuildContext context) {

    final cat = widget.category;

    final disabled = widget.isDisabled;



    return GestureDetector(

      onTapDown: disabled ? null : (_) => _ctrl.forward(),

      onTapUp: disabled

          ? null

          : (_) {

              _ctrl.reverse();

              widget.onTap();

            },

      onTapCancel: disabled ? null : () => _ctrl.reverse(),

      child: AnimatedBuilder(

        animation: _scale,

        builder: (_, child) => Transform.scale(scale: _scale.value, child: child),

        child: AnimatedContainer(

          duration: const Duration(milliseconds: 200),

          padding: const EdgeInsets.all(10),

          decoration: BoxDecoration(

            color: widget.isSelected
                ? cat.accent
                : WorkNowBananiPalette.carbonCard,

            borderRadius: BorderRadius.circular(18),

            border: Border.all(

              color: widget.isSelected ? cat.color : Colors.transparent,

              width: 2,

            ),

            boxShadow: [

              BoxShadow(

                color: widget.isSelected

                    ? cat.color.withValues(alpha: 0.25)

                    : Colors.black.withValues(alpha: 0.04),

                blurRadius: widget.isSelected ? 14 : 6,

                offset: const Offset(0, 3),

              ),

            ],

          ),

          child: Opacity(

            opacity: disabled ? 0.35 : 1.0,

            child: Column(

              mainAxisAlignment: MainAxisAlignment.center,

              children: [

                AnimatedContainer(

                  duration: const Duration(milliseconds: 200),

                  padding: const EdgeInsets.all(10),

                  decoration: BoxDecoration(

                    color: widget.isSelected

                        ? cat.color

                        : cat.color.withValues(alpha: 0.12),

                    borderRadius: BorderRadius.circular(14),

                  ),

                  child: Icon(

                    cat.icon,

                    color: widget.isSelected ? Colors.white : cat.color,

                    size: 22,

                  ),

                ),

                const SizedBox(height: 8),

                Text(

                  cat.label,

                  textAlign: TextAlign.center,

                  maxLines: 2,

                  overflow: TextOverflow.ellipsis,

                  style: TextStyle(

                    fontSize: 11,

                    fontWeight: FontWeight.w700,

                    color: widget.isSelected
                        ? cat.color
                        : WorkNowBananiPalette.mutedForeground,

                    height: 1.2,

                  ),

                ),

                if (widget.isSelected)

                  Padding(

                    padding: const EdgeInsets.only(top: 4),

                    child: Icon(Icons.check_circle_rounded, color: cat.color, size: 14),

                  ),

              ],

            ),

          ),

        ),

      ),

    );

  }

}



class _InfoBanner extends StatelessWidget {

  @override

  Widget build(BuildContext context) {

    return Container(

      padding: const EdgeInsets.all(14),

      decoration: BoxDecoration(

        gradient: LinearGradient(

          colors: [

            WorkNowBananiPalette.primary.withValues(alpha: 0.08),

            const Color(0xFFFF6B35).withValues(alpha: 0.08),

          ],

          begin: Alignment.topLeft,

          end: Alignment.bottomRight,

        ),

        borderRadius: BorderRadius.circular(16),

        border: Border.all(color: WorkNowBananiPalette.primary.withValues(alpha: 0.15)),

      ),

      child: const Row(

        children: [

          Icon(Icons.lock_outline_rounded, size: 18, color: WorkNowBananiPalette.primary),

          SizedBox(width: 10),

          Expanded(

            child: Text(

              'Venue preferences are private and only used to recommend hospitality shifts — not shown on your public profile.',

              style: TextStyle(

                fontSize: 12,

                color: Color(0xFF334155),

                height: 1.4,

              ),

            ),

          ),

        ],

      ),

    );

  }

}



class _ActionButton extends StatelessWidget {

  const _ActionButton({

    required this.label,

    required this.active,

    this.onTap,

  });



  final String label;

  final bool active;

  final VoidCallback? onTap;



  @override

  Widget build(BuildContext context) {

    return GestureDetector(

      onTap: onTap,

      child: AnimatedContainer(

        duration: const Duration(milliseconds: 300),

        height: 56,

        decoration: BoxDecoration(

          gradient: LinearGradient(

            colors: active
                ? [
                    WorkNowBananiPalette.primary,
                    WorkNowBananiPalette.primaryEnd,
                  ]
                : [
                    WorkNowBananiPalette.muted,
                    WorkNowBananiPalette.muted,
                  ],

            begin: Alignment.centerLeft,

            end: Alignment.centerRight,

          ),

          borderRadius: BorderRadius.circular(28),

          boxShadow: active

              ? [

                  BoxShadow(

                    color: WorkNowBananiPalette.primary.withValues(alpha: 0.4),

                    blurRadius: 20,

                    offset: const Offset(0, 8),

                  ),

                ]

              : [],

        ),

        child: Center(

          child: Text(

            label,

            style: const TextStyle(

              color: Colors.white,

              fontWeight: FontWeight.w800,

              fontSize: 16,

            ),

          ),

        ),

      ),

    );

  }

}



class _JobCategory {

  const _JobCategory(this.label, this.icon, this.color, this.accent);

  final String label;

  final IconData icon;

  final Color color;

  final Color accent;

}

