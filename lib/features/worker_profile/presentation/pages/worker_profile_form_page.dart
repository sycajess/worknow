import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/errors/user_safe_error.dart';
import '../../../../core/profile_documents/profile_documents_section.dart';
import '../../../../core/ui/responsive_content.dart';
import '../../../../core/ui/worknow_snackbar.dart';
import '../controllers/worker_profile_form_controller.dart';
import '../providers/worker_onboarding_prefill_provider.dart';
import '../providers/worker_profile_providers.dart';
import '../theme/worker_profile_summary_theme.dart';
import '../widgets/profile_photo_source_sheet.dart';
import '../widgets/worker_basic_info_section.dart';
import '../widgets/worker_media_urls_section.dart';
import '../widgets/worker_profile_section_card.dart';
import '../widgets/worker_skills_interests_section.dart';
import 'worker_profile_summary_page.dart';
import '../../../../features/onboarding/presentation/pages/worker_job_preferences_page.dart';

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

  void _close(BuildContext context) {
    if (context.canPop()) {
      context.pop();
      return;
    }
    context.go(WorkerProfileSummaryPage.routePath);
  }

  Future<void> _pickProfilePhoto(
    BuildContext context,
    WorkerProfileFormController controller,
    String photoUrl,
  ) async {
    final hasPhoto = photoUrl.trim().isNotEmpty;
    final action = await showProfilePhotoSourceSheet(
      context,
      allowRemove: hasPhoto,
    );
    if (action == null || !mounted) return;
    if (action == ProfilePhotoSheetAction.remove) {
      await controller.removePhoto();
      return;
    }
    final source = imageSourceForAction(action);
    if (source != null) {
      await controller.pickAndUploadPhoto(source: source);
    }
  }

  @override
  Widget build(BuildContext context) {
    final formAsync = ref.watch(workerProfileFormControllerProvider);
    final controller = ref.read(workerProfileFormControllerProvider.notifier);
    return Scaffold(
      backgroundColor: WorkerProfileDarkTheme.bgMid,
      appBar: AppBar(
        backgroundColor: WorkerProfileDarkTheme.bgMid,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.close_rounded,
            color: WorkerProfileDarkTheme.textPrimary,
          ),
          tooltip: 'Close',
          onPressed: () => _close(context),
        ),
        title: formAsync.maybeWhen(
          data: (formState) => Text(
            formState.hasExistingProfile ? 'Edit Profile' : 'Create Profile',
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: WorkerProfileDarkTheme.textPrimary,
            ),
          ),
          orElse: () => const Text(
            'Profile',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: WorkerProfileDarkTheme.textPrimary,
            ),
          ),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: WorkerProfileDarkTheme.pageBackground,
        ),
        child: formAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(
            color: WorkerProfileDarkTheme.accentBlue,
          ),
        ),
        error: (error, stackTrace) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
            userSafeErrorMessage(
              fallbackMessage: 'Unable to load profile form right now.',
              context: 'worker_profile_form_load',
              error: error,
              stackTrace: stackTrace,
            ),
            style: const TextStyle(color: WorkerProfileDarkTheme.textSecondary),
            textAlign: TextAlign.center,
          ),
          ),
        ),
        data: (formState) => ResponsiveContent(
          expandChild: true,
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                Text(
                  formState.hasExistingProfile
                      ? 'Update your details'
                      : 'Create your worker profile',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: WorkerProfileDarkTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                if (!formState.hasExistingProfile)
                  const Text(
                    'No profile exists yet. Fill required fields to create one.',
                    style: TextStyle(
                      fontSize: 13,
                      color: WorkerProfileDarkTheme.textMuted,
                      height: 1.4,
                    ),
                  ),
                if (formState.hasOnboardingPrefill) ...[
                  const SizedBox(height: 8),
                  const Text(
                    'Some fields were prefilled from onboarding. You can edit anything before saving.',
                    style: TextStyle(
                      fontSize: 13,
                      color: WorkerProfileDarkTheme.textMuted,
                      height: 1.4,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                WorkerBasicInfoSection(
                  firstName: formState.firstName,
                  middleName: formState.middleName,
                  lastName: formState.lastName,
                  availability: formState.availability,
                  location: formState.location,
                  onFirstNameChanged: controller.updateFirstName,
                  onMiddleNameChanged: controller.updateMiddleName,
                  onLastNameChanged: controller.updateLastName,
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
                WorkerProfileSectionCard(
                  title: 'Documents',
                  child: ProfileDocumentsSection(
                    title: 'Resume / Documents',
                    documents: formState.documents,
                    onPickDocument: controller.pickAndUploadDocument,
                    onRemoveDocument: controller.removeDocument,
                    isUploading: formState.isUploadingDocument,
                    uploadProgress: formState.documentUploadProgress,
                    errorMessage: formState.mediaErrorMessage,
                    emptyHint:
                        'Upload your CV, certifications, or references (PDF, DOC, image).',
                  ),
                ),
                const SizedBox(height: 12),
                WorkerMediaUrlsSection(
                  photoUrl: formState.photoUrl,
                  videoUrl: formState.videoUrl,
                  isUploadingPhoto: formState.isUploadingPhoto,
                  isUploadingVideo: formState.isUploadingVideo,
                  photoUploadProgress: formState.photoUploadProgress,
                  videoUploadProgress: formState.videoUploadProgress,
                  onPickPhoto: () => _pickProfilePhoto(context, controller, formState.photoUrl),
                  onPickVideo: controller.pickAndUploadVideo,
                  onRemovePhoto: controller.removePhoto,
                  onRemoveVideo: controller.removeVideo,
                  errorMessage: formState.mediaErrorMessage,
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: formState.canSubmit
                        ? () async {
                            if (!_formKey.currentState!.validate()) {
                              return;
                            }

                            final success = await controller.saveOrUpdate();
                            if (!context.mounted) {
                              return;
                            }
                            ScaffoldMessenger.of(context).showWorkNowSnackBar(
                              success
                                  ? (formState.hasExistingProfile
                                        ? 'Worker profile updated.'
                                        : 'Worker profile created.')
                                  : 'Unable to save worker profile.',
                              variant: success
                                  ? WorkNowSnackBarVariant.success
                                  : WorkNowSnackBarVariant.error,
                            );
                            if (success) {
                              ref.invalidate(workerProfileByCurrentUserProvider);
                              ref.read(workerOnboardingPrefillProvider.notifier).state =
                                  null;
                              final isNewProfile = !formState.hasExistingProfile;
                              context.go(
                                isNewProfile
                                    ? WorkerJobPreferencesPage.routePath
                                    : WorkerProfileSummaryPage.routePath,
                              );
                            }
                          }
                        : null,
                    style: FilledButton.styleFrom(
                      backgroundColor: WorkerProfileDarkTheme.accentBlue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      formState.hasExistingProfile
                          ? 'Save changes'
                          : 'Create profile',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      ),
    );
  }
}
