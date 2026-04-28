import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/ui/responsive_content.dart';
import '../providers/worker_profile_providers.dart';
import '../widgets/worker_profile_section_card.dart';
import 'worker_profile_form_page.dart';

class WorkerProfileSummaryPage extends ConsumerWidget {
  const WorkerProfileSummaryPage({super.key});

  static const String routeName = 'worker-profile-summary';
  static const String routePath = '/worker/profile';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(workerProfileByCurrentUserProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Worker Profile'),
        actions: [
          TextButton(
            onPressed: () => context.go(WorkerProfileFormPage.routePath),
            child: const Text('Edit'),
          ),
        ],
      ),
      body: profileAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Text('Unable to load profile right now: $error'),
          ),
        ),
        data: (profile) {
          if (profile == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('No worker profile yet.'),
                    const SizedBox(height: 10),
                    ElevatedButton(
                      onPressed: () => context.go(WorkerProfileFormPage.routePath),
                      child: const Text('Create worker profile'),
                    ),
                  ],
                ),
              ),
            );
          }

          return ResponsiveContent(
            child: ListView(
              children: [
              WorkerProfileSectionCard(
                title: 'Basic information',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _InfoRow(label: 'Name', value: profile.name),
                    _InfoRow(label: 'Availability', value: profile.availability),
                    _InfoRow(label: 'Location', value: profile.location),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              WorkerProfileSectionCard(
                title: 'Interests and skills',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _InfoRow(
                      label: 'Role interests',
                      value: profile.roleInterests.join(', '),
                    ),
                    _InfoRow(
                      label: 'Skills',
                      value: profile.skills.join(', '),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              WorkerProfileSectionCard(
                title: 'Media',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _InfoRow(
                      label: 'Photo URL',
                      value: profile.photoUrl ?? 'Not set',
                    ),
                    _InfoRow(
                      label: 'Video URL',
                      value: profile.videoUrl ?? 'Not set',
                    ),
                  ],
                ),
              ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: RichText(
        text: TextSpan(
          style: Theme.of(context).textTheme.bodyMedium,
          children: [
            TextSpan(
              text: '$label: ',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            TextSpan(text: value.isEmpty ? 'Not set' : value),
          ],
        ),
      ),
    );
  }
}
