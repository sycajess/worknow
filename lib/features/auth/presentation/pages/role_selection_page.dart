import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/worknow_banani_palette.dart';
import '../../../../core/ui/banani_responsive.dart';
import '../../../../shared/presentation/widgets/banani_onboarding_widgets.dart';
import '../../../../shared/presentation/widgets/banani_responsive_page.dart';
import '../../domain/models/app_user_role.dart';
import '../providers/onboarding_role_provider.dart';
import 'employer_onboarding_preview_page.dart';
import 'worker_onboarding_preview_page.dart';

class RoleSelectionPage extends ConsumerStatefulWidget {
  const RoleSelectionPage({super.key});

  static const String routeName = 'role-selection';
  static const String routePath = '/onboarding/role';

  @override
  ConsumerState<RoleSelectionPage> createState() => _RoleSelectionPageState();
}

class _RoleSelectionPageState extends ConsumerState<RoleSelectionPage> {
  void _selectRole(AppUserRole role) {
    ref.read(onboardingSelectedRoleProvider.notifier).state = role;
    if (role == AppUserRole.employer) {
      context.go(EmployerOnboardingPreviewPage.routePath);
      return;
    }
    context.go(WorkerOnboardingPreviewPage.routePath);
  }

  @override
  Widget build(BuildContext context) {
    final sideBySide = MediaQuery.sizeOf(context).width >= BananiBreakpoints.tablet;

    const workerDescription =
        'I\u2019m looking for flexible hospitality jobs that match my skills and availability.';
    const employerDescription =
        'I\u2019m looking to hire reliable hospitality staff quickly and efficiently.';

    final workerCard = _RoleChoiceCard(
      emoji: '✨',
      title: 'Job Seeker',
      description: workerDescription,
      onTap: () => _selectRole(AppUserRole.worker),
    );
    final employerCard = _RoleChoiceCard(
      emoji: '🏢',
      title: 'Employer',
      description: employerDescription,
      onTap: () => _selectRole(AppUserRole.employer),
    );

    final roleCards = sideBySide
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: workerCard),
              const SizedBox(width: 16),
              Expanded(child: employerCard),
            ],
          )
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              workerCard,
              const SizedBox(height: 24),
              employerCard,
            ],
          );

    return Scaffold(
      backgroundColor: WorkNowBananiPalette.background,
      body: BananiResponsivePage(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const BananiPartialProgressBar(fraction: 0.12),
            const SizedBox(height: 40),
            const Text(
              "LET'S GET YOU SET UP",
              style: TextStyle(
                color: WorkNowBananiPalette.primary,
                fontSize: 24,
                fontWeight: FontWeight.w800,
                letterSpacing: 2.6,
              ),
            ),
            const SizedBox(height: 40),
            const Text(
              'What are you here for?',
              style: TextStyle(
                color: WorkNowBananiPalette.foreground,
                fontSize: 36,
                fontWeight: FontWeight.w800,
                height: 1.1,
                letterSpacing: -0.5,
              ),
            ),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: roleCards,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoleChoiceCard extends StatelessWidget {
  const _RoleChoiceCard({
    required this.emoji,
    required this.title,
    required this.description,
    required this.onTap,
  });

  final String emoji;
  final String title;
  final String description;
  final VoidCallback onTap;

  static const double _emojiBoxSize = 52;
  static const double _emojiFontSize = 26;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(WorkNowBananiPalette.radiusLg),
        child: Ink(
          width: double.infinity,
          decoration: WorkNowBananiPalette.cardDecoration(),
          child: Container(
            constraints: const BoxConstraints(minHeight: 120),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
            child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: _emojiBoxSize,
                height: _emojiBoxSize,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: WorkNowBananiPalette.muted,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  emoji,
                  style: const TextStyle(
                    fontSize: _emojiFontSize,
                    height: 1,
                  ),
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: WorkNowBananiPalette.foreground,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        height: 1.15,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      description,
                      style: const TextStyle(
                        color: WorkNowBananiPalette.mutedForeground,
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                        height: 1.45,
                      ),
                    ),
                  ],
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
