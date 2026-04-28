import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/ui/responsive_content.dart';
import '../../../geolocation/presentation/pages/location_setup_page.dart';
import '../../../swipe/presentation/pages/swipe_demo_page.dart';
import '../../../worker_profile/presentation/pages/worker_profile_summary_page.dart';
import '../controllers/auth_action_controller.dart';
import 'sign_in_page.dart';

class WorkerHomePage extends ConsumerWidget {
  const WorkerHomePage({super.key});

  static const String routeName = 'worker-home';
  static const String routePath = '/worker/home';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authActionControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Worker Home'),
        actions: [
          IconButton(
            onPressed: authState.isLoading
                ? null
                : () async {
                    await ref.read(authActionControllerProvider.notifier).signOut();
                    if (context.mounted) {
                      context.go(SignInPage.routePath);
                    }
                  },
            icon: const Icon(Icons.logout),
            tooltip: 'Sign out',
          ),
        ],
      ),
      body: const ResponsiveContent(
        maxWidth: 560,
        child: _WorkerHomeActions(),
      ),
    );
  }
}

class _WorkerHomeActions extends StatelessWidget {
  const _WorkerHomeActions();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Worker dashboard (role-protected)',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        ElevatedButton(
          onPressed: () => context.go(WorkerProfileSummaryPage.routePath),
          child: const Text('Open worker profile'),
        ),
        const SizedBox(height: 10),
        ElevatedButton(
          onPressed: () => context.go(LocationSetupPage.routePath),
          child: const Text('Set up location access'),
        ),
        const SizedBox(height: 10),
        ElevatedButton(
          onPressed: () => context.go(SwipeDemoPage.routePath),
          child: const Text('Open swipe demo'),
        ),
      ],
    );
  }
}
