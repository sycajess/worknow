import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/errors/user_safe_error.dart';
import '../providers/job_posting_providers.dart';

class JobPostingDetailPage extends ConsumerWidget {
  const JobPostingDetailPage({
    required this.jobId,
    super.key,
  });

  static const String routeName = 'job-posting-detail';
  static const String routePath = '/employer/jobs/:jobId';

  final String jobId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final postingAsync = ref.watch(jobPostingByIdProvider(jobId));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Job posting details'),
        actions: [
          IconButton(
            onPressed: () => context.go('/employer/jobs/form/$jobId'),
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit',
          ),
        ],
      ),
      body: postingAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(
          child: Text(
            userSafeErrorMessage(
              fallbackMessage: 'Unable to load posting right now.',
              context: 'job_posting_detail_load',
              error: error,
              stackTrace: stackTrace,
            ),
          ),
        ),
        data: (posting) {
          if (posting == null) {
            return const Center(child: Text('Posting not found.'));
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _row('Title', posting.title),
              _row('Role', posting.role),
              _row('Pay', posting.pay),
              _row('Schedule', posting.schedule),
              _row('Location', posting.location),
              _row('Status', posting.status.name.toUpperCase()),
              _row('Description', posting.description),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => context.go('/employer/jobs/form/${posting.id}'),
                child: const Text('Edit posting'),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text('$label: ${value.isEmpty ? 'Not set' : value}'),
    );
  }
}

