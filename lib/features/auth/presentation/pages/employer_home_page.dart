import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/ui/responsive_content.dart';
import '../../../employer_profile/presentation/providers/employer_profile_providers.dart';
import '../../../employer_profile/presentation/pages/employer_profile_form_page.dart';
import '../../../job_posting/domain/models/job_posting.dart';
import '../../../job_posting/domain/models/job_posting_status.dart';
import '../../../job_posting/presentation/providers/job_posting_providers.dart';
import '../../../job_posting/presentation/pages/job_posting_form_page.dart';
import '../controllers/auth_action_controller.dart';
import 'sign_in_page.dart';

class EmployerHomePage extends ConsumerWidget {
  const EmployerHomePage({super.key});

  static const String routeName = 'employer-home';
  static const String routePath = '/employer/home';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authActionControllerProvider);
    final profileAsync = ref.watch(employerProfileByCurrentUserProvider);
    final postingsAsync = ref.watch(employerJobPostingsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Employer Home'),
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
      body: ResponsiveContent(
        maxWidth: 980,
        child: ListView(
          children: [
          _ProfileStateCard(
            profileAsync: profileAsync,
            onOpenProfile: () => context.go(EmployerProfileFormPage.routePath),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => context.go(JobPostingFormPage.routePath),
                  icon: const Icon(Icons.add),
                  label: const Text('New posting'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          postingsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => _StateCard(
              title: 'Posting error',
              message: 'Unable to load postings: $error',
              actionLabel: 'Retry',
              onAction: () => ref.invalidate(employerJobPostingsProvider),
            ),
            data: (postings) {
              if (postings.isEmpty) {
                return _StateCard(
                  title: 'No job postings yet',
                  message: 'Create your first posting to start receiving matches.',
                  actionLabel: 'Create posting',
                  onAction: () => context.go(JobPostingFormPage.routePath),
                );
              }

              final active = postings
                  .where((p) => p.status == JobPostingStatus.active)
                  .toList(growable: false);
              final archived = postings
                  .where((p) => p.status == JobPostingStatus.archived)
                  .toList(growable: false);

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _PostingGroup(
                    title: 'Active postings',
                    postings: active,
                    onEdit: (jobId) => context.go('/employer/jobs/form/$jobId'),
                    onView: (jobId) => context.go('/employer/jobs/$jobId'),
                    onToggleArchive: (posting) async {
                      try {
                        if (posting.status == JobPostingStatus.active) {
                          await ref.read(jobPostingServiceProvider).archive(posting.id);
                        } else {
                          await ref.read(jobPostingServiceProvider).unarchive(posting.id);
                        }
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              posting.status == JobPostingStatus.active
                                  ? 'Posting archived.'
                                  : 'Posting moved to active.',
                            ),
                          ),
                        );
                      } catch (error) {
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Unable to update posting status: $error'),
                          ),
                        );
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  _PostingGroup(
                    title: 'Archived postings',
                    postings: archived,
                    onEdit: (jobId) => context.go('/employer/jobs/form/$jobId'),
                    onView: (jobId) => context.go('/employer/jobs/$jobId'),
                    onToggleArchive: (posting) async {
                      try {
                        if (posting.status == JobPostingStatus.active) {
                          await ref.read(jobPostingServiceProvider).archive(posting.id);
                        } else {
                          await ref.read(jobPostingServiceProvider).unarchive(posting.id);
                        }
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              posting.status == JobPostingStatus.active
                                  ? 'Posting archived.'
                                  : 'Posting moved to active.',
                            ),
                          ),
                        );
                      } catch (error) {
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Unable to update posting status: $error'),
                          ),
                        );
                      }
                    },
                  ),
                ],
              );
            },
          ),
          ],
        ),
      ),
    );
  }
}

class _ProfileStateCard extends StatelessWidget {
  const _ProfileStateCard({
    required this.profileAsync,
    required this.onOpenProfile,
  });

  final AsyncValue<dynamic> profileAsync;
  final VoidCallback onOpenProfile;

  @override
  Widget build(BuildContext context) {
    return profileAsync.when(
      loading: () => const _StateCard(
        title: 'Profile status',
        message: 'Loading employer profile...',
      ),
      error: (error, _) => _StateCard(
        title: 'Profile error',
        message: 'Unable to load profile: $error',
        actionLabel: 'Open profile form',
        onAction: onOpenProfile,
      ),
      data: (profile) => _StateCard(
        title: profile == null ? 'Profile incomplete' : 'Profile ready',
        message: profile == null
            ? 'Complete employer profile to improve posting trust.'
            : 'Company profile is up to date.',
        actionLabel: 'Open profile form',
        onAction: onOpenProfile,
      ),
    );
  }
}

class _StateCard extends StatelessWidget {
  const _StateCard({
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text(message),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 8),
              TextButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}

class _PostingGroup extends StatelessWidget {
  const _PostingGroup({
    required this.title,
    required this.postings,
    required this.onEdit,
    required this.onView,
    required this.onToggleArchive,
  });

  final String title;
  final List<JobPosting> postings;
  final ValueChanged<String> onEdit;
  final ValueChanged<String> onView;
  final Future<void> Function(JobPosting posting) onToggleArchive;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        if (postings.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(12),
              child: Text('No postings in this group.'),
            ),
          )
        else
          ...postings.map(
            (posting) => Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(posting.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text('${posting.role} • ${posting.pay} • ${posting.location}'),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        OutlinedButton(
                          onPressed: () => onEdit(posting.id),
                          child: const Text('Edit'),
                        ),
                        OutlinedButton(
                          onPressed: () => onView(posting.id),
                          child: const Text('View details'),
                        ),
                        OutlinedButton(
                          onPressed: () => onToggleArchive(posting),
                          child: Text(
                            posting.status == JobPostingStatus.active
                                ? 'Archive'
                                : 'Unarchive',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
