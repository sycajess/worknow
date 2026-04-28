import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/ui/responsive_content.dart';
import '../../domain/models/job_posting_status.dart';
import '../controllers/job_posting_form_controller.dart';
import '../widgets/job_posting_required_fields_section.dart';

class JobPostingFormPage extends ConsumerStatefulWidget {
  const JobPostingFormPage({
    this.jobId,
    super.key,
  });

  static const String routeName = 'job-posting-form';
  static const String routePath = '/employer/jobs/form';
  static const String editRoutePath = '/employer/jobs/form/:jobId';

  final String? jobId;

  @override
  ConsumerState<JobPostingFormPage> createState() => _JobPostingFormPageState();
}

class _JobPostingFormPageState extends ConsumerState<JobPostingFormPage> {
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final formAsync = ref.watch(jobPostingFormControllerProvider(widget.jobId));
    final controller =
        ref.read(jobPostingFormControllerProvider(widget.jobId).notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Job Posting')),
      body: formAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Unable to load job posting: $error')),
        data: (form) => ResponsiveContent(
          child: Form(
            key: _formKey,
            child: ListView(
              children: [
              if (form.isExisting) ...[
                Text(
                  'Status: ${form.status.name.toUpperCase()}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 8),
              ],
              JobPostingRequiredFieldsSection(
                title: form.title,
                role: form.role,
                pay: form.pay,
                schedule: form.schedule,
                location: form.location,
                description: form.description,
                onTitleChanged: controller.updateTitle,
                onRoleChanged: controller.updateRole,
                onPayChanged: controller.updatePay,
                onScheduleChanged: controller.updateSchedule,
                onLocationChanged: controller.updateLocation,
                onDescriptionChanged: controller.updateDescription,
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    if (!_formKey.currentState!.validate()) return;
                    final success = await controller.save();
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          success
                              ? (form.isExisting
                                  ? 'Job posting updated.'
                                  : 'Job posting created.')
                              : 'Unable to save job posting.',
                        ),
                      ),
                    );
                    if (success) {
                      context.go('/employer/home');
                    }
                  },
                  child: Text(form.isExisting ? 'Update posting' : 'Create posting'),
                ),
              ),
              if (form.isExisting) ...[
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () async {
                      final success = form.status == JobPostingStatus.active
                          ? await controller.archive()
                          : await controller.unarchive();
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            success
                                ? (form.status == JobPostingStatus.active
                                    ? 'Posting archived.'
                                    : 'Posting moved back to active.')
                                : 'Unable to change posting status.',
                          ),
                        ),
                      );
                    },
                    child: Text(
                      form.status == JobPostingStatus.active ? 'Archive posting' : 'Mark active',
                    ),
                  ),
                ),
              ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
