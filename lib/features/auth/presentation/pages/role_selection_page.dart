import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/models/app_user_role.dart';
import '../providers/onboarding_role_provider.dart';
import '../widgets/auth_header.dart';
import 'employer_onboarding_preview_page.dart';
import 'worker_onboarding_preview_page.dart';

class RoleSelectionPage extends ConsumerWidget {
  const RoleSelectionPage({super.key});

  static const String routeName = 'role-selection';
  static const String routePath = '/onboarding/role';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AuthHeader(
                    title: 'Choose your path',
                    subtitle: 'Tell us how you want to use WorkNow today.',
                  ),
                  const SizedBox(height: 20),
                  _RoleOptionCard(
                    title: 'I am looking for work',
                    description:
                        'Browse nearby jobs, swipe quickly, and get matched faster.',
                    icon: Icons.work_outline,
                    toneColor: Theme.of(context).colorScheme.primary,
                    onTap: () {
                      ref.read(onboardingSelectedRoleProvider.notifier).state =
                          AppUserRole.worker;
                      context.go(WorkerOnboardingPreviewPage.routePath);
                    },
                  ),
                  const SizedBox(height: 14),
                  _RoleOptionCard(
                    title: 'I am hiring',
                    description:
                        'Post jobs, discover qualified workers, and hire confidently.',
                    icon: Icons.business_center_outlined,
                    toneColor: const Color(0xFF22C55E),
                    onTap: () {
                      ref.read(onboardingSelectedRoleProvider.notifier).state =
                          AppUserRole.employer;
                      context.go(EmployerOnboardingPreviewPage.routePath);
                    },
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'This choice is temporary and only guides onboarding screens for now.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleOptionCard extends StatelessWidget {
  const _RoleOptionCard({
    required this.title,
    required this.description,
    required this.icon,
    required this.toneColor,
    required this.onTap,
  });

  final String title;
  final String description;
  final IconData icon;
  final Color toneColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Ink(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: toneColor.withValues(alpha: 0.3),
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x14000000),
              blurRadius: 16,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: toneColor.withValues(alpha: 0.15),
              child: Icon(icon, color: toneColor),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(description),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.arrow_forward_ios_rounded, size: 16),
          ],
        ),
      ),
    );
  }
}
