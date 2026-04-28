import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/models/app_user_role.dart';
import '../controllers/auth_action_controller.dart';
import '../utils/auth_error_message_mapper.dart';
import '../providers/onboarding_role_provider.dart';
import 'employer_home_page.dart';

class EmployerOnboardingPreviewPage extends ConsumerWidget {
  const EmployerOnboardingPreviewPage({super.key});

  static const String routeName = 'employer-onboarding-preview';
  static const String routePath = '/onboarding/employer-preview';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedRole = ref.watch(onboardingSelectedRoleProvider);
    final actionState = ref.watch(authActionControllerProvider);
    final controller = ref.read(authActionControllerProvider.notifier);

    const sampleJobs = <Map<String, String>>[
      {
        'title': 'Restaurant Shift Lead',
        'pay': 'GHS 180/day',
        'schedule': 'Mon-Fri, 2pm - 10pm',
      },
      {
        'title': 'Retail Floor Assistant',
        'pay': 'GHS 120/day',
        'schedule': 'Weekends, 9am - 6pm',
      },
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Employer onboarding')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _HeroCard(
            title: 'Post jobs with clarity',
            subtitle:
                'Define pay, schedule, and role expectations to attract quality matches.',
            color: const Color(0xFF22C55E),
          ),
          const SizedBox(height: 16),
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Dummy job templates',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                  ...sampleJobs.map(
                    (job) => ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.badge_outlined),
                      title: Text(job['title']!),
                      subtitle: Text('${job['pay']} • ${job['schedule']}'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Temporary route role: ${selectedRole?.name ?? 'none'}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          if (actionState.hasError) ...[
            const SizedBox(height: 10),
            Text(
              AuthErrorMessageMapper.map(actionState.error!),
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: actionState.isLoading
                  ? null
                  : () async {
                      final success = await controller
                          .completeOnboardingRoleSelection(AppUserRole.employer);
                      if (success && context.mounted) {
                        context.go(EmployerHomePage.routePath);
                      }
                    },
              child: actionState.isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Continue as Employer'),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({
    required this.title,
    required this.subtitle,
    required this.color,
  });

  final String title;
  final String subtitle;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          colors: [
            color,
            color.withValues(alpha: 0.75),
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: const TextStyle(color: Colors.white),
          ),
        ],
      ),
    );
  }
}
