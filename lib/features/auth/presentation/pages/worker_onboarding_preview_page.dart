import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/models/app_user_role.dart';
import '../controllers/auth_action_controller.dart';
import '../utils/auth_error_message_mapper.dart';
import '../providers/onboarding_role_provider.dart';
import 'worker_home_page.dart';

class WorkerOnboardingPreviewPage extends ConsumerWidget {
  const WorkerOnboardingPreviewPage({super.key});

  static const String routeName = 'worker-onboarding-preview';
  static const String routePath = '/onboarding/worker-preview';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedRole = ref.watch(onboardingSelectedRoleProvider);
    final actionState = ref.watch(authActionControllerProvider);
    final controller = ref.read(authActionControllerProvider.notifier);

    const skills = <String>[
      'Barista',
      'Warehouse',
      'Customer Service',
      'Care Assistant',
      'Retail',
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Worker onboarding')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _HeroCard(
            title: 'Build your profile in minutes',
            subtitle:
                'Add your skills, location, and availability so employers can match faster.',
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 16),
          _SectionCard(
            title: 'Suggested skills',
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: skills.map((skill) => Chip(label: Text(skill))).toList(),
            ),
          ),
          const SizedBox(height: 12),
          const _SectionCard(
            title: 'Dummy profile preview',
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(child: Icon(Icons.person_outline)),
              title: Text('Ama Boateng'),
              subtitle: Text('Available evenings • Accra • 3 years exp'),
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
                          .completeOnboardingRoleSelection(AppUserRole.worker);
                      if (success && context.mounted) {
                        context.go(WorkerHomePage.routePath);
                      }
                    },
              child: actionState.isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Continue as Worker'),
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

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.child,
  });

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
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
            Text(
              title,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            child,
          ],
        ),
      ),
    );
  }
}
