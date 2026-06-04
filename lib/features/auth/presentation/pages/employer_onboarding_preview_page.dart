import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../employer_profile/presentation/widgets/employer_company_logo_preview.dart';
import '../../../../core/errors/user_safe_error.dart';
import '../../../../core/theme/worknow_banani_palette.dart';
import '../../../../core/ui/worknow_snackbar.dart';
import '../../../../shared/presentation/widgets/banani_auth_widgets.dart';
import '../../../../shared/presentation/widgets/banani_onboarding_widgets.dart';
import '../../../../shared/presentation/widgets/banani_responsive_page.dart';
import '../../../employer_profile/presentation/controllers/employer_profile_form_controller.dart';
import '../../../employer_profile/presentation/models/employer_profile_form_state.dart';
import '../../../employer_profile/presentation/pages/employer_profile_setup_preview_page.dart';
import '../../../employer_profile/presentation/validation/employer_profile_form_validators.dart';
import '../../../worker_profile/presentation/widgets/profile_photo_source_sheet.dart';
import '../../domain/models/app_user_role.dart';
import '../controllers/auth_action_controller.dart';
import '../utils/auth_error_message_mapper.dart';
import 'role_selection_page.dart';

class EmployerOnboardingPreviewPage extends ConsumerStatefulWidget {
  const EmployerOnboardingPreviewPage({super.key});

  static const String routeName = 'employer-onboarding-preview';
  static const String routePath = '/onboarding/employer-preview';

  static const int _stepCount = 2;
  static const int _lastStep = _stepCount - 1;

  @override
  ConsumerState<EmployerOnboardingPreviewPage> createState() =>
      _EmployerOnboardingPreviewPageState();
}

class _EmployerOnboardingPreviewPageState
    extends ConsumerState<EmployerOnboardingPreviewPage> {
  final _companyNameKey = GlobalKey<FormState>();
  final _locationKey = GlobalKey<FormState>();
  final _descriptionKey = GlobalKey<FormState>();
  final _contactKey = GlobalKey<FormState>();

  final _companyNameController = TextEditingController();
  final _locationController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _contactNameController = TextEditingController();
  final _contactEmailController = TextEditingController();
  final _contactPhoneController = TextEditingController();

  int _step = 0;
  bool _fieldsSynced = false;
  bool _finishing = false;

  @override
  void dispose() {
    _companyNameController.dispose();
    _locationController.dispose();
    _descriptionController.dispose();
    _contactNameController.dispose();
    _contactEmailController.dispose();
    _contactPhoneController.dispose();
    super.dispose();
  }

  void _syncFieldsFromForm(EmployerProfileFormState form) {
    if (_fieldsSynced) {
      return;
    }
    _companyNameController.text = form.companyName;
    _locationController.text = form.location;
    _descriptionController.text = form.description;
    _contactNameController.text = form.contactName;
    _contactEmailController.text = form.contactEmail;
    _contactPhoneController.text = form.contactPhone;
    _fieldsSynced = true;
  }

  void _syncAllToController(EmployerProfileFormController controller) {
    controller.updateCompanyName(_companyNameController.text);
    controller.updateLocation(_locationController.text);
    controller.updateDescription(_descriptionController.text);
    controller.updateContactName(_contactNameController.text);
    controller.updateContactEmail(_contactEmailController.text);
    controller.updateContactPhone(_contactPhoneController.text);
  }

  void _back() {
    if (_step > 0) {
      setState(() => _step -= 1);
      return;
    }
    if (context.canPop()) {
      context.pop();
      return;
    }
    context.go(RoleSelectionPage.routePath);
  }

  Future<void> _pickLogo(EmployerProfileFormController profileController) async {
    final form = ref.read(employerProfileFormControllerProvider).valueOrNull;
    if (form == null) {
      return;
    }
    final action = await showProfilePhotoSourceSheet(
      context,
      allowRemove: form.logoUrl.trim().isNotEmpty,
    );
    if (action == null || !mounted) {
      return;
    }
    if (action == ProfilePhotoSheetAction.remove) {
      await profileController.removeLogo();
      return;
    }
    final source = imageSourceForAction(action);
    if (source != null) {
      await profileController.uploadLogo(source);
    }
  }

  bool _advanceStep(EmployerProfileFormController controller) {
    switch (_step) {
      case 0:
        controller.updateCompanyName(_companyNameController.text);
        controller.updateLocation(_locationController.text);
        controller.updateDescription(_descriptionController.text);
        final nameOk = _companyNameKey.currentState?.validate() ?? false;
        final locationOk = _locationKey.currentState?.validate() ?? false;
        final descriptionOk = _descriptionKey.currentState?.validate() ?? false;
        return nameOk && locationOk && descriptionOk;
      case 1:
        controller.updateContactName(_contactNameController.text);
        controller.updateContactEmail(_contactEmailController.text);
        controller.updateContactPhone(_contactPhoneController.text);
        return _contactKey.currentState?.validate() ?? false;
      default:
        return false;
    }
  }

  Future<void> _onNext(EmployerProfileFormController profileController) async {
    if (_step < EmployerOnboardingPreviewPage._lastStep) {
      if (!_advanceStep(profileController)) {
        return;
      }
      setState(() => _step += 1);
      return;
    }
    await _finish(profileController);
  }

  Future<void> _finish(EmployerProfileFormController profileController) async {
    if (!_advanceStep(profileController)) {
      return;
    }
    _syncAllToController(profileController);

    setState(() => _finishing = true);

    final authController = ref.read(authActionControllerProvider.notifier);
    final roleOk = await authController.completeOnboardingRoleSelection(
      AppUserRole.employer,
    );
    if (!mounted) {
      return;
    }
    if (!roleOk) {
      setState(() => _finishing = false);
      return;
    }

    final saved = await profileController.saveOrUpdate();
    if (!mounted) {
      return;
    }
    setState(() => _finishing = false);

    if (saved) {
      context.go(EmployerProfileSetupPreviewPage.routePath);
      return;
    }
    context.showWorkNowSnackBar(
      'Unable to save company profile. Check your connection and try again.',
      variant: WorkNowSnackBarVariant.error,
    );
  }

  Widget _buildStepContent(
    EmployerProfileFormState form,
    EmployerProfileFormController profileController,
    bool busy,
  ) {
    switch (_step) {
      case 0:
        return ListView(
          children: [
            const BananiPageTitle(
              title: 'Company Profile',
              subtitle:
                  'Let candidates learn about your hospitality establishment.',
            ),
            const SizedBox(height: 24),
            _EmployerFieldLabel('Company logo ○'),
            const SizedBox(height: 8),
            _LogoUploadTile(
              logoUrl: form.logoUrl,
              isUploading: form.isUploadingLogo,
              progress: form.logoUploadProgress,
              errorMessage: form.logoErrorMessage,
              onTap: busy ? null : () => _pickLogo(profileController),
            ),
            const SizedBox(height: 16),
            Form(
              key: _companyNameKey,
              child: BananiAuthField(
                label: 'Company name *',
                controller: _companyNameController,
                hintText: 'Grand Ritz Luxury Hotel',
                prefixIcon: Icons.business_outlined,
                validator: (v) => EmployerProfileFormValidators.requiredField(
                  v,
                  label: 'Company name',
                ),
              ),
            ),
            const SizedBox(height: 14),
            Form(
              key: _locationKey,
              child: BananiAuthField(
                label: 'Location / address *',
                controller: _locationController,
                hintText: 'Mayfair, London',
                prefixIcon: Icons.location_on_outlined,
                validator: (v) => EmployerProfileFormValidators.requiredField(
                  v,
                  label: 'Location',
                ),
              ),
            ),
            const SizedBox(height: 14),
            Form(
              key: _descriptionKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _EmployerFieldLabel('Company description *'),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _descriptionController,
                    maxLines: 5,
                    minLines: 3,
                    style: const TextStyle(
                      color: WorkNowBananiPalette.foreground,
                      fontSize: 14,
                    ),
                    validator: (v) => EmployerProfileFormValidators.requiredField(
                      v,
                      label: 'Company description',
                    ),
                    decoration: InputDecoration(
                      hintText:
                          'High-end luxury resort and hospitality event coordinators based in London.',
                      hintStyle: const TextStyle(
                        color: WorkNowBananiPalette.mutedForeground,
                        fontSize: 14,
                      ),
                      filled: true,
                      fillColor: WorkNowBananiPalette.input,
                      contentPadding: const EdgeInsets.all(14),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(
                          WorkNowBananiPalette.radiusSm,
                        ),
                        borderSide: const BorderSide(
                          color: WorkNowBananiPalette.border,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(
                          WorkNowBananiPalette.radiusSm,
                        ),
                        borderSide: const BorderSide(
                          color: WorkNowBananiPalette.border,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(
                          WorkNowBananiPalette.radiusSm,
                        ),
                        borderSide: const BorderSide(
                          color: WorkNowBananiPalette.primary,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      case 1:
        return Form(
          key: _contactKey,
          child: ListView(
            children: [
              const BananiPageTitle(
                title: 'Contact & Verification',
                subtitle:
                    'Provide hiring details for scheduling matches and verifying accounts.',
              ),
              const SizedBox(height: 24),
              BananiAuthField(
                label: 'Contact person name',
                controller: _contactNameController,
                hintText: 'Alex Johnson',
                prefixIcon: Icons.person_outline,
                validator: (v) => EmployerProfileFormValidators.requiredField(
                  v,
                  label: 'Contact name',
                ),
              ),
              const SizedBox(height: 16),
              BananiAuthField(
                label: 'Contact email',
                controller: _contactEmailController,
                hintText: 'alex.johnson@grandritz.com',
                keyboardType: TextInputType.emailAddress,
                prefixIcon: Icons.mail_outline,
                validator: EmployerProfileFormValidators.email,
              ),
              const SizedBox(height: 16),
              BananiAuthField(
                label: 'Contact phone number *',
                controller: _contactPhoneController,
                hintText: '+44 7123 456789',
                keyboardType: TextInputType.phone,
                prefixIcon: Icons.phone_outlined,
                validator: (v) => EmployerProfileFormValidators.requiredField(
                  v,
                  label: 'Contact phone',
                ),
              ),
            ],
          ),
        );
      default:
        return const SizedBox.shrink();
    }
  }

  @override
  Widget build(BuildContext context) {
    final formAsync = ref.watch(employerProfileFormControllerProvider);
    final profileController =
        ref.read(employerProfileFormControllerProvider.notifier);
    final authState = ref.watch(authActionControllerProvider);
    final busy = _finishing || authState.isLoading;
    final isLastStep = _step == EmployerOnboardingPreviewPage._lastStep;

    return Scaffold(
      backgroundColor: WorkNowBananiPalette.background,
      body: BananiResponsivePage(
        child: formAsync.when(
            loading: () => const Center(
              child: CircularProgressIndicator(
                color: WorkNowBananiPalette.primary,
              ),
            ),
            error: (error, stackTrace) => Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  userSafeErrorMessage(
                    fallbackMessage:
                        'Unable to load employer setup. Please try again.',
                    context: 'employer_onboarding_preview_load',
                    error: error,
                    stackTrace: stackTrace,
                  ),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: WorkNowBananiPalette.mutedForeground,
                  ),
                ),
              ),
            ),
            data: (form) {
              _syncFieldsFromForm(form);
              return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    BananiBackButton(onPressed: busy ? () {} : _back),
                    BananiPartialProgressBar(
                      fraction: (_step + 1) / EmployerOnboardingPreviewPage._stepCount,
                    ),
                    const SizedBox(height: 20),
                    Expanded(
                      child: _buildStepContent(form, profileController, busy),
                    ),
                    if (authState.hasError) ...[
                      Text(
                        AuthErrorMessageMapper.map(authState.error!),
                        style: const TextStyle(
                          color: WorkNowBananiPalette.primary,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                    BananiNextButton(
                      isFinish: isLastStep,
                      loading: busy,
                      onPressed: busy ? null : () => _onNext(profileController),
                    ),
                  ],
              );
            },
          ),
      ),
    );
  }
}

class _EmployerFieldLabel extends StatelessWidget {
  const _EmployerFieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: const TextStyle(
        color: WorkNowBananiPalette.mutedForeground,
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 1,
      ),
    );
  }
}

class _LogoUploadTile extends StatelessWidget {
  const _LogoUploadTile({
    required this.logoUrl,
    required this.isUploading,
    required this.progress,
    this.errorMessage,
    this.onTap,
  });

  final String logoUrl;
  final bool isUploading;
  final double progress;
  final String? errorMessage;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final hasLogo = logoUrl.trim().isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: WorkNowBananiPalette.input,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: WorkNowBananiPalette.border),
                  ),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (hasLogo)
                        EmployerCompanyLogoPreview(
                          logoUrl: logoUrl,
                          borderRadius: BorderRadius.circular(12),
                          fallback: const Center(
                            child: Icon(
                              Icons.business_rounded,
                              color: WorkNowBananiPalette.mutedForeground,
                            ),
                          ),
                        )
                      else if (!isUploading)
                        const Center(
                          child: Icon(
                            Icons.upload_rounded,
                            color: WorkNowBananiPalette.mutedForeground,
                          ),
                        ),
                      if (isUploading)
                        ColoredBox(
                          color: Colors.black.withValues(alpha: 0.45),
                          child: Center(
                            child: SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                value: progress > 0 ? progress : null,
                                strokeWidth: 2,
                                color: WorkNowBananiPalette.primary,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Upload transparent PNG or JPG logo. Looks great on swipe cards.',
                    style: TextStyle(
                      color: WorkNowBananiPalette.mutedForeground,
                      fontSize: 11,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (errorMessage != null) ...[
          const SizedBox(height: 6),
          Text(
            errorMessage!,
            style: const TextStyle(
              color: WorkNowBananiPalette.primary,
              fontSize: 11,
            ),
          ),
        ],
      ],
    );
  }
}
