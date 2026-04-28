import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/ui/responsive_content.dart';
import '../controllers/worker_profile_form_controller.dart';
import '../providers/worker_profile_providers.dart';
import '../widgets/worker_basic_info_section.dart';
import '../widgets/worker_media_urls_section.dart';
import '../widgets/worker_skills_interests_section.dart';
import 'worker_profile_summary_page.dart';

class WorkerProfileFormPage extends ConsumerStatefulWidget {
  const WorkerProfileFormPage({super.key});

  static const String routeName = 'worker-profile-form';
  static const String routePath = '/worker/profile/form';

  @override
  ConsumerState<WorkerProfileFormPage> createState() =>
      _WorkerProfileFormPageState();
}

class _WorkerProfileFormPageState extends ConsumerState<WorkerProfileFormPage> {
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final formAsync = ref.watch(workerProfileFormControllerProvider);
    final controller = ref.read(workerProfileFormControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Worker Profile Form')),
      body: formAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Text('Unable to load profile form: $error'),
        ),
        data: (formState) => ResponsiveContent(
          child: Form(
            key: _formKey,
            child: ListView(
              children: [
              Text(
                formState.hasExistingProfile
                    ? 'Edit your worker profile'
                    : 'Create your worker profile',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              if (!formState.hasExistingProfile)
                Text(
                  'No profile exists yet. Fill required fields to create one.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              const SizedBox(height: 12),
              WorkerBasicInfoSection(
                name: formState.name,
                availability: formState.availability,
                location: formState.location,
                onNameChanged: controller.updateName,
                onAvailabilityChanged: controller.updateAvailability,
                onLocationChanged: controller.updateLocation,
              ),
              const SizedBox(height: 12),
              WorkerSkillsInterestsSection(
                roleInterestsInput: formState.roleInterestsInput,
                skillsInput: formState.skillsInput,
                onRoleInterestsChanged: controller.updateRoleInterests,
                onSkillsChanged: controller.updateSkills,
              ),
              const SizedBox(height: 12),
              WorkerMediaUrlsSection(
                photoUrl: formState.photoUrl,
                videoUrl: formState.videoUrl,
                isUploadingPhoto: formState.isUploadingPhoto,
                isUploadingVideo: formState.isUploadingVideo,
                photoUploadProgress: formState.photoUploadProgress,
                videoUploadProgress: formState.videoUploadProgress,
                onPickPhoto: controller.pickAndUploadPhoto,
                onPickVideo: controller.pickAndUploadVideo,
                onRemovePhoto: controller.removePhoto,
                onRemoveVideo: controller.removeVideo,
                errorMessage: formState.mediaErrorMessage,
              ),
              const SizedBox(height: 16),
              LinearProgressIndicator(
                value: formState.completenessScore / 100,
                minHeight: 8,
                borderRadius: BorderRadius.circular(100),
              ),
              const SizedBox(height: 8),
              Text(
                'Profile completeness: ${formState.completenessScore}%',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: formState.canSubmit
                      ? () async {
                    if (!_formKey.currentState!.validate()) {
                      return;
                    }

                    final success = await controller.saveOrUpdate();
                    if (!context.mounted) {
                      return;
                    }
                    final messenger = ScaffoldMessenger.of(context);
                    messenger.showSnackBar(
                      SnackBar(
                        content: Text(
                          success
                              ? (formState.hasExistingProfile
                                  ? 'Worker profile updated.'
                                  : 'Worker profile created.')
                              : 'Unable to save worker profile.',
                        ),
                      ),
                    );
                    if (success) {
                      ref.invalidate(workerProfileByCurrentUserProvider);
                      context.go(WorkerProfileSummaryPage.routePath);
                    }
                  }
                      : null,
                  child: Text(
                    formState.hasExistingProfile
                        ? 'Update profile'
                        : 'Create profile',
                  ),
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
