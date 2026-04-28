import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../controllers/auth_action_controller.dart';
import 'sign_in_page.dart';

class SignedInHomePage extends ConsumerWidget {
  const SignedInHomePage({super.key});

  static const String routeName = 'signed-in-home';
  static const String routePath = '/home';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authActionControllerProvider);
    final isLoading = authState.isLoading;

    return Scaffold(
      appBar: AppBar(
        title: const Text('WorkNow'),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            onPressed: isLoading
                ? null
                : () async {
                    await ref.read(authActionControllerProvider.notifier).signOut();
                    if (context.mounted) {
                      context.go(SignInPage.routePath);
                    }
                  },
            icon: isLoading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.logout),
          ),
        ],
      ),
      body: const Center(
        child: Text('Signed in successfully'),
      ),
    );
  }
}
