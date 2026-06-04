import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/errors/user_safe_error.dart';
import '../../../../core/ui/responsive_content.dart';
import '../../../../core/ui/worknow_snackbar.dart';
import '../../../../shared/presentation/widgets/banani_onboarding_widgets.dart';
import '../../../auth/presentation/pages/employer_home_page.dart';
import '../../../auth/presentation/pages/employer_onboarding_preview_page.dart';
import '../../../worker_profile/presentation/widgets/profile_photo_source_sheet.dart';
import '../controllers/employer_profile_form_controller.dart';
import '../theme/employer_profile_form_theme.dart';
import '../widgets/employer_company_section.dart';
import '../widgets/employer_contact_section.dart';
import 'employer_profile_setup_preview_page.dart';

class EmployerProfileFormPage extends ConsumerStatefulWidget {
  const EmployerProfileFormPage({super.key});

  static const String routeName = 'employer-profile-form';
  static const String routePath = '/employer/profile/form';

  @override
  ConsumerState<EmployerProfileFormPage> createState() =>
      _EmployerProfileFormPageState();
}

class _EmployerProfileFormPageState
    extends ConsumerState<EmployerProfileFormPage> {
  final _formKey = GlobalKey<FormState>();
  bool _isSaving = false;

  void _closeForm(BuildContext context, {required bool hasExistingProfile}) {
    if (context.canPop()) {
      context.pop();
      return;
    }
    if (hasExistingProfile) {
      context.go(
        EmployerHomePage.routeWithTab(EmployerHomePage.tabCompany),
      );
      return;
    }
    context.go(EmployerOnboardingPreviewPage.routePath);
  }

  Future<void> _pickCompanyLogo(
    EmployerProfileFormController controller,
    String currentLogoUrl,
  ) async {
    final action = await showProfilePhotoSourceSheet(
      context,
      allowRemove: currentLogoUrl.trim().isNotEmpty,
    );
    if (action == null || !mounted) return;
    if (action == ProfilePhotoSheetAction.remove) {
      await controller.removeLogo();
      return;
    }
    final source = imageSourceForAction(action);
    if (source != null) {
      await controller.uploadLogo(source);
    }
  }

  @override
  Widget build(BuildContext context) {
    final formAsync = ref.watch(employerProfileFormControllerProvider);
    final controller = ref.read(employerProfileFormControllerProvider.notifier);

    final hasExistingProfile =
        formAsync.valueOrNull?.hasExistingProfile == true;

    return Scaffold(
      backgroundColor: EmployerProfileFormTheme.pageTop,
      appBar: AppBar(
        backgroundColor: EmployerProfileFormTheme.appBarFill,
        foregroundColor: EmployerProfileFormTheme.title,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  EmployerProfileFormTheme.accentEmerald.withValues(alpha: 0.45),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          tooltip: 'Close',
          onPressed: () => _closeForm(
            context,
            hasExistingProfile: hasExistingProfile,
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              hasExistingProfile
                  ? 'Edit company profile'
                  : 'Set up company profile',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'Shown on listings and to matched workers',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: EmployerProfileFormTheme.subtitle.withValues(alpha: 0.95),
              ),
            ),
          ],
        ),
      ),
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: EmployerProfileFormTheme.pageBackground,
        ),
        child: formAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(
            color: EmployerProfileFormTheme.accentEmerald,
          ),
        ),
        error: (error, stackTrace) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              userSafeErrorMessage(
                fallbackMessage: 'Unable to load employer profile right now.',
                context: 'employer_profile_form_load',
                error: error,
                stackTrace: stackTrace,
              ),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: EmployerProfileFormTheme.subtitle,
                fontSize: 14,
                height: 1.4,
              ),
            ),
          ),
        ),
        data: (form) => ResponsiveContent(
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
              children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: EmployerProfileFormTheme.cardInner.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: EmployerProfileFormTheme.accentEmerald.withValues(alpha: 0.22),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.visibility_outlined,
                      size: 20,
                      color: EmployerProfileFormTheme.accentEmerald.withValues(alpha: 0.95),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Keep your logo and description current — candidates see this when they view your company.',
                        style: TextStyle(
                          color: EmployerProfileFormTheme.subtitle,
                          fontSize: 12,
                          height: 1.35,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              EmployerCompanySection(
                companyName: form.companyName,
                location: form.location,
                description: form.description,
                logoUrl: form.logoUrl,
                isUploadingLogo: form.isUploadingLogo,
                logoUploadProgress: form.logoUploadProgress,
                logoErrorMessage: form.logoErrorMessage,
                onPickLogo: () => _pickCompanyLogo(controller, form.logoUrl),
                onRemoveLogo: controller.removeLogo,
                onCompanyNameChanged: controller.updateCompanyName,
                onLocationChanged: controller.updateLocation,
                onDescriptionChanged: controller.updateDescription,
              ),
              const SizedBox(height: 12),
              EmployerContactSection(
                contactName: form.contactName,
                contactEmail: form.contactEmail,
                contactPhone: form.contactPhone,
                onContactNameChanged: controller.updateContactName,
                onContactEmailChanged: controller.updateContactEmail,
                onContactPhoneChanged: controller.updateContactPhone,
              ),
              const SizedBox(height: 12),
              BananiPrimaryButton(
                label: form.hasExistingProfile
                    ? 'Update profile'
                    : 'Save & continue',
                loading: _isSaving,
                onPressed: _isSaving
                    ? null
                    : () async {
                        if (!_formKey.currentState!.validate()) return;
                        setState(() => _isSaving = true);
                        final success = await controller.saveOrUpdate();
                        if (!context.mounted) return;
                        setState(() => _isSaving = false);
                        if (success) {
                          context.showWorkNowSnackBar(
                            form.hasExistingProfile
                                ? 'Company profile updated.'
                                : 'Company profile saved.',
                            variant: WorkNowSnackBarVariant.success,
                          );
                          if (form.hasExistingProfile) {
                            context.go(
                              EmployerHomePage.routeWithTab(
                                EmployerHomePage.tabCompany,
                              ),
                            );
                          } else {
                            context.go(EmployerProfileSetupPreviewPage.routePath);
                          }
                          return;
                        }
                        context.showWorkNowSnackBar(
                          'Unable to save company profile. Check your connection and try again.',
                          variant: WorkNowSnackBarVariant.error,
                        );
                      },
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

