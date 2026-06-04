import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/errors/user_safe_error.dart';
import '../../../auth/presentation/pages/employer_home_page.dart';
import '../../../../core/ui/responsive_content.dart';
import '../../../../core/ui/worknow_snackbar.dart';
import '../../domain/models/job_posting_status.dart';
import '../../../worker_profile/presentation/widgets/profile_photo_source_sheet.dart';
import '../controllers/job_posting_form_controller.dart';
import '../widgets/job_posting_form_actions.dart';
import '../widgets/job_posting_form_theme.dart';
import '../widgets/job_posting_image_section.dart';
import '../widgets/job_posting_required_fields_section.dart';

class JobPostingFormPage extends ConsumerStatefulWidget {
  const JobPostingFormPage({this.jobId, super.key});

  static const String routeName = 'job-posting-form';
  static const String routePath = '/employer/jobs/form';
  static const String editRoutePath = '/employer/jobs/form/:jobId';

  final String? jobId;

  @override
  ConsumerState<JobPostingFormPage> createState() => _JobPostingFormPageState();
}

class _JobPostingFormPageState extends ConsumerState<JobPostingFormPage> {
  final _formKey = GlobalKey<FormState>();

  Future<void> _pickJobImage(
    JobPostingFormController controller,
    String currentImageUrl,
  ) async {
    final action = await showProfilePhotoSourceSheet(
      context,
      allowRemove: currentImageUrl.trim().isNotEmpty,
    );
    if (action == null || !mounted) return;
    if (action == ProfilePhotoSheetAction.remove) {
      await controller.removeJobImage();
      return;
    }
    final source = imageSourceForAction(action);
    if (source != null) {
      await controller.uploadJobImage(source);
    }
  }

  Future<void> _submitJobPosting({
    required JobPostingFormController controller,
    required bool wasExisting,
  }) async {
    if (!_formKey.currentState!.validate()) return;
    final success = await controller.save();
    if (!context.mounted) return;
    if (!success) {
      context.showWorkNowSnackBar(
        'Unable to save job posting.',
        variant: WorkNowSnackBarVariant.error,
      );
      return;
    }
    context.go(
      EmployerHomePage.routeWithTab(
        EmployerHomePage.tabJobs,
      ),
    );
    context.showWorkNowSnackBar(
      wasExisting ? 'Job posting updated ✨' : 'Job posted — talent can swipe now 🎉',
      variant: WorkNowSnackBarVariant.success,
    );
  }

  @override
  Widget build(BuildContext context) {
    final formAsync = ref.watch(jobPostingFormControllerProvider(widget.jobId));
    final controller = ref.read(
      jobPostingFormControllerProvider(widget.jobId).notifier,
    );

    return Scaffold(
      backgroundColor: JobPostingFormTheme.background,
      appBar: AppBar(
        backgroundColor: JobPostingFormTheme.card,
        foregroundColor: JobPostingFormTheme.foreground,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          tooltip: 'Close',
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(
                EmployerHomePage.routeWithTab(EmployerHomePage.tabJobs),
              );
            }
          },
        ),
        title: Text(
          widget.jobId == null ? 'Post a Job' : 'Edit job',
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
        ),
      ),
      body: formAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: JobPostingFormTheme.accent),
        ),
        error: (error, stackTrace) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              userSafeErrorMessage(
                fallbackMessage: 'Unable to load job posting right now.',
                context: 'job_posting_form_load',
                error: error,
                stackTrace: stackTrace,
              ),
              textAlign: TextAlign.center,
              style: const TextStyle(color: JobPostingFormTheme.muted),
            ),
          ),
        ),
        data: (form) => ResponsiveContent(
          child: Form(
            key: _formKey,
            child: ListView(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                  child: Column(
                    children: [
                      JobPostingImageSection(
                        imageUrl: form.imageUrl,
                        jobTitle: form.title,
                        isUploadingImage: form.isUploadingImage,
                        imageUploadProgress: form.imageUploadProgress,
                        imageErrorMessage: form.imageErrorMessage,
                        onPickImage: () => _pickJobImage(controller, form.imageUrl),
                        onRemoveImage: controller.removeJobImage,
                      ),
                      const SizedBox(height: 12),
                      JobPostingRequiredFieldsSection(
                        title: form.title,
                        role: form.role,
                        pay: form.pay,
                        schedule: form.schedule,
                        location: form.location,
                        description: form.description,
                        requiredSkills: form.requiredSkills,
                        onTitleChanged: controller.updateTitle,
                        onRoleChanged: controller.updateRole,
                        onPayChanged: controller.updatePay,
                        onScheduleChanged: controller.updateSchedule,
                        onLocationChanged: controller.updateLocation,
                        onDescriptionChanged: controller.updateDescription,
                        onRequiredSkillsChanged: controller.updateRequiredSkills,
                      ),
                      const SizedBox(height: 20),
                      JobPostingPrimaryButton(
                        label: form.isExisting ? 'Save changes' : 'Publish job',
                        icon: Icons.rocket_launch_rounded,
                        isLoading: form.isSaving,
                        onPressed: form.isSaving
                            ? null
                            : () => _submitJobPosting(
                                  controller: controller,
                                  wasExisting: form.isExisting,
                                ),
                      ),
                      if (form.isExisting) ...[
                        const SizedBox(height: 10),
                        JobPostingSecondaryButton(
                          label: form.status == JobPostingStatus.active
                              ? 'Archive posting 📦'
                              : 'Mark active again 🟢',
                          onPressed: () async {
                            final success = form.status == JobPostingStatus.active
                                ? await controller.archive()
                                : await controller.unarchive();
                            if (!context.mounted) return;
                            context.showWorkNowSnackBar(
                              success
                                  ? (form.status == JobPostingStatus.active
                                        ? 'Posting archived.'
                                        : 'Posting is live again 🟢')
                                  : 'Unable to change posting status.',
                              variant: success
                                  ? WorkNowSnackBarVariant.success
                                  : WorkNowSnackBarVariant.error,
                            );
                          },
                        ),
                      ],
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
