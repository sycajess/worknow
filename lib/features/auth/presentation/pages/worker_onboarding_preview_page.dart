import 'dart:async';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/job_taxonomy/job_taxonomy_providers.dart';
import '../../../../core/theme/worknow_banani_palette.dart';
import '../../../../core/ui/worknow_snackbar.dart';
import '../../../../features/onboarding/services/cv_resume_autofill_parser.dart';
import '../../../../features/onboarding/services/cv_resume_text_extractor.dart';
import '../../../../shared/presentation/widgets/banani_onboarding_widgets.dart';
import '../../../../shared/presentation/widgets/banani_responsive_page.dart';
import '../../../../shared/presentation/widgets/onboarding_hospitality_skills_section.dart';
import '../../../../core/cache/worker_profile_memory_cache.dart';
import '../../../worker_profile/data/services/worker_profile_document_upload_service.dart';
import '../../../worker_profile/presentation/pages/worker_profile_setup_preview_page.dart';
import '../../../worker_profile/presentation/providers/worker_onboarding_prefill_provider.dart';
import '../../../worker_profile/presentation/providers/worker_profile_providers.dart';
import '../../../worker_profile/presentation/services/worker_onboarding_profile_persist.dart';
import '../../domain/models/app_user_role.dart';
import '../controllers/auth_action_controller.dart';
import '../providers/auth_providers.dart';
import '../providers/pending_sign_up_name_provider.dart';
import '../utils/auth_error_message_mapper.dart';
import 'role_selection_page.dart';

enum _SetupPath { cv, manual }

enum _WorkerOnboardingStep {
  choice,
  cvReview,
  manualName,
  manualLocation,
  manualSkills,
}

const List<({String label, String value})> _kAvailabilityOptions = [
  (label: 'Full time', value: 'Full-time'),
  (label: 'Part time', value: 'Part-time'),
  (label: 'Casual / Shift', value: 'Casual'),
];

class WorkerOnboardingPreviewPage extends ConsumerStatefulWidget {
  const WorkerOnboardingPreviewPage({super.key});

  static const String routeName = 'worker-onboarding-preview';
  static const String routePath = '/onboarding/worker-preview';

  @override
  ConsumerState<WorkerOnboardingPreviewPage> createState() =>
      _WorkerOnboardingPreviewPageState();
}

class _WorkerOnboardingPreviewPageState
    extends ConsumerState<WorkerOnboardingPreviewPage> {
  _WorkerOnboardingStep _step = _WorkerOnboardingStep.choice;
  _SetupPath? _setupPath;

  final _firstNameController = TextEditingController();
  final _middleNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _locationController = TextEditingController();
  final Set<String> _selectedAvailability = {};
  final Set<String> _selectedSkills = {};
  final List<String> _customSkills = [];

  String? _selectedCvFileName;
  Map<String, dynamic>? _resumeDocument;
  int _parsedFieldCount = 0;
  bool _cvAutofillBusy = false;
  double? _cvUploadProgress;
  bool _locationDetectBusy = false;
  double _minHourlyPay = 25;
  double _maxDistanceMiles = 5;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _seedFromProviders());
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _middleNameController.dispose();
    _lastNameController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  void _seedFromProviders() {
    final prefill = ref.read(workerOnboardingPrefillProvider);
    if (prefill != null) {
      _applyPrefill(prefill);
      return;
    }
    final pending = ref.read(pendingSignUpNamePartsProvider);
    if (pending == null) return;
    _firstNameController.text = pending.firstName;
    _middleNameController.text = pending.middleName;
    _lastNameController.text = pending.lastName;
  }

  void _applyPrefill(WorkerOnboardingPrefill prefill) {
    _firstNameController.text = prefill.firstName;
    _middleNameController.text = prefill.middleName;
    _lastNameController.text = prefill.lastName;
    _locationController.text = prefill.location;
    _syncAvailabilityFromString(prefill.availability);
    _selectedSkills
      ..clear()
      ..addAll(
        prefill.skillsInput
            .split(',')
            .map((s) => s.trim())
            .where((s) => s.isNotEmpty),
      );
  }

  void _syncAvailabilityFromString(String? raw) {
    _selectedAvailability.clear();
    if (raw == null || raw.trim().isEmpty) return;
    final lower = raw.toLowerCase();
    for (final opt in _kAvailabilityOptions) {
      if (lower.contains(opt.value.toLowerCase()) ||
          lower.contains(opt.label.toLowerCase())) {
        _selectedAvailability.add(opt.value);
      }
    }
  }

  void _applyCvAutofill(CvResumeAutofillResult result) {
    if (result.firstName != null) {
      _firstNameController.text = result.firstName!;
    }
    if (result.middleName != null) {
      _middleNameController.text = result.middleName!;
    }
    if (result.lastName != null) {
      _lastNameController.text = result.lastName!;
    }
    if (result.location != null) {
      _locationController.text = result.location!;
    }
    _syncAvailabilityFromString(result.availability);
    _selectedSkills
      ..clear()
      ..addAll(result.matchedSuggestedSkills);
    _customSkills
      ..clear()
      ..addAll(result.extraSkillPhrases);
    for (final skill in _customSkills) {
      _selectedSkills.add(skill);
    }
  }

  int _countParsedFields(CvResumeAutofillResult result) {
    var count = 0;
    if (result.firstName != null && result.firstName!.trim().isNotEmpty) count++;
    if (result.middleName != null && result.middleName!.trim().isNotEmpty) count++;
    if (result.lastName != null && result.lastName!.trim().isNotEmpty) count++;
    if (result.location != null && result.location!.trim().isNotEmpty) count++;
    if (result.availability != null && result.availability!.trim().isNotEmpty) {
      count++;
    }
    count += result.matchedSuggestedSkills.length;
    count += result.extraSkillPhrases.length;
    return count;
  }

  List<String> _suggestedSkillsForParser() {
    return ref
        .read(hospitalitySkillsProvider)
        .map((skill) => skill.label)
        .toList(growable: false);
  }

  void _commitPrefill() {
    final skills = <String>{
      ..._selectedSkills,
      ..._customSkills,
    }.join(', ');
    ref.read(workerOnboardingPrefillProvider.notifier).state =
        WorkerOnboardingPrefill(
      firstName: _firstNameController.text.trim(),
      middleName: _middleNameController.text.trim(),
      lastName: _lastNameController.text.trim(),
      skillsInput: skills,
      roleInterestsInput: '',
      availability: _selectedAvailability.join(', '),
      location: _locationController.text.trim(),
      documents: _resumeDocument != null
          ? <Map<String, dynamic>>[_resumeDocument!]
          : const <Map<String, dynamic>>[],
    );
  }

  Future<void> _uploadResumeAfterParse({
    required Uint8List bytes,
    required String fileName,
  }) async {
    final user = ref.read(authRepositoryProvider).getCurrentUser();
    if (user == null) {
      return;
    }

    setState(() => _cvUploadProgress = 0.05);
    try {
      final uploadService =
          ref.read(workerProfileDocumentUploadServiceProvider);
      if (_resumeDocument != null) {
        await uploadService.deleteStorageUrlIfPresent(
          _resumeDocument!['url'] as String?,
        );
      }
      final entry = await uploadService.uploadDocument(
        uid: user.uid,
        bytes: bytes,
        fileName: fileName,
        onProgress: (p) {
          if (mounted) {
            setState(() => _cvUploadProgress = 0.05 + p * 0.95);
          }
        },
      );
      if (!mounted) return;
      setState(() {
        _resumeDocument = entry;
        _cvUploadProgress = null;
      });
      await _mergeResumeIntoProfileCache(user.uid, entry);
    } on WorkerProfileDocumentTooLargeException {
      if (mounted) {
        setState(() => _cvUploadProgress = null);
        context.showWorkNowSnackBar(
          'Resume file is too large to save. Parsed details are still applied.',
          variant: WorkNowSnackBarVariant.warning,
        );
      }
    } catch (_) {
      if (mounted) {
        setState(() => _cvUploadProgress = null);
        context.showWorkNowSnackBar(
          'Could not save resume to your profile. You can upload it again from Profile.',
          variant: WorkNowSnackBarVariant.warning,
        );
      }
    }
  }

  Future<void> _mergeResumeIntoProfileCache(
    String uid,
    Map<String, dynamic> entry,
  ) async {
    final repo = ref.read(workerProfileRepositoryProvider);
    final now = DateTime.now();
    var existing = WorkerProfileMemoryCache.instance.get(uid);
    existing ??= await repo.fetchByUid(uid);
    if (existing == null) {
      return;
    }
    final updated = existing.copyWith(
      documents: [entry],
      updatedAt: now,
    );
    WorkerProfileMemoryCache.instance.put(uid, updated);
    ref.invalidate(workerProfileByCurrentUserProvider);
    try {
      await repo.upsert(updated);
    } catch (_) {
      // Profile tab still shows cache; full onboarding save retries later.
    }
  }

  Future<void> _completeWorkerRoleAndGo(String nextRoute) async {
    _commitPrefill();
    seedWorkerProfileCacheFromPrefill(ref);

    final controller = ref.read(authActionControllerProvider.notifier);
    final success = await controller.completeOnboardingRoleSelection(
      AppUserRole.worker,
    );
    if (!mounted) return;
    if (!success) return;

    await persistWorkerOnboardingDraft(ref, snackbarContext: context);
    if (!mounted) return;

    ref.read(pendingSignUpNamePartsProvider.notifier).state = null;
    context.go(nextRoute);
  }

  Future<void> _pickAndParseCv() async {
    if (_cvAutofillBusy) return;
    setState(() => _cvAutofillBusy = true);

    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['pdf', 'doc', 'docx', 'txt'],
        withData: true,
      );
      if (result == null || result.files.isEmpty) {
        return;
      }

      final picked = result.files.single;
      final bytes = picked.bytes;
      if (bytes == null || bytes.isEmpty) {
        if (mounted) {
          context.showWorkNowSnackBar(
            'Could not read that file. Try PDF, DOCX, or TXT.',
            variant: WorkNowSnackBarVariant.error,
          );
        }
        return;
      }
      if (bytes.length > kCvResumeMaxExtractBytes) {
        if (mounted) {
          context.showWorkNowSnackBar(
            'File is too large. Maximum size is 8 MB.',
            variant: WorkNowSnackBarVariant.warning,
          );
        }
        return;
      }

      final text = await CvResumeTextExtractor.extractPlainText(
        bytes: bytes,
        fileName: picked.name,
      );
      if (text == null || text.trim().isEmpty) {
        if (mounted) {
          context.showWorkNowSnackBar(
            'No readable text found. Try another file or fill details manually.',
            variant: WorkNowSnackBarVariant.warning,
          );
        }
        return;
      }

      final parsed = CvResumeAutofillParser.parse(
        text,
        suggestedSkills: _suggestedSkillsForParser(),
      );

      if (!mounted) return;
      setState(() {
        _setupPath = _SetupPath.cv;
        _selectedCvFileName = picked.name;
        _parsedFieldCount = _countParsedFields(parsed);
        _applyCvAutofill(parsed);
        _step = _WorkerOnboardingStep.cvReview;
      });
      await _uploadResumeAfterParse(bytes: bytes, fileName: picked.name);
    } catch (_) {
      if (mounted) {
        context.showWorkNowSnackBar(
          'Could not process that file. Try again or enter details manually.',
          variant: WorkNowSnackBarVariant.error,
        );
      }
    } finally {
      if (mounted) setState(() => _cvAutofillBusy = false);
    }
  }

  Future<void> _detectLocation() async {
    if (_locationDetectBusy) return;
    setState(() => _locationDetectBusy = true);
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        if (mounted) {
          context.showWorkNowSnackBar(
            'Location permission is required to detect your position.',
            variant: WorkNowSnackBarVariant.warning,
          );
        }
        return;
      }
      final position = await Geolocator.getCurrentPosition();
      if (!mounted) return;
      setState(() {
        _locationController.text =
            '${position.latitude.toStringAsFixed(4)}, ${position.longitude.toStringAsFixed(4)}';
      });
      context.showWorkNowSnackBar(
        'Current location applied.',
        variant: WorkNowSnackBarVariant.success,
      );
    } catch (_) {
      if (mounted) {
        context.showWorkNowSnackBar(
          'Could not detect location. Enter it manually.',
          variant: WorkNowSnackBarVariant.error,
        );
      }
    } finally {
      if (mounted) setState(() => _locationDetectBusy = false);
    }
  }

  void _addSkillFromPanel(String skill) {
    final trimmed = skill.trim();
    if (trimmed.isEmpty) return;

    final catalog = ref.read(hospitalitySkillsCatalogProvider);
    final canonical = catalog
        .where((s) => s.label.toLowerCase() == trimmed.toLowerCase())
        .map((s) => s.label)
        .firstOrNull;

    final label = canonical ?? trimmed;

    setState(() {
      _selectedSkills.add(label);
      if (canonical == null && !_customSkills.contains(label)) {
        _customSkills.add(label);
      }
    });
  }

  void _toggleAvailability(String value) {
    setState(() {
      if (_selectedAvailability.contains(value)) {
        _selectedAvailability.remove(value);
      } else {
        _selectedAvailability.add(value);
      }
    });
  }

  void _toggleSkill(String skill) {
    setState(() {
      if (_selectedSkills.contains(skill)) {
        _selectedSkills.remove(skill);
      } else {
        _selectedSkills.add(skill);
      }
    });
  }

  void _back() {
    switch (_step) {
      case _WorkerOnboardingStep.choice:
        if (context.canPop()) {
          context.pop();
        } else {
          context.go(RoleSelectionPage.routePath);
        }
      case _WorkerOnboardingStep.cvReview:
        setState(() => _step = _WorkerOnboardingStep.choice);
      case _WorkerOnboardingStep.manualName:
        setState(() => _step = _WorkerOnboardingStep.choice);
      case _WorkerOnboardingStep.manualLocation:
        setState(() => _step = _WorkerOnboardingStep.manualName);
      case _WorkerOnboardingStep.manualSkills:
        setState(() => _step = _WorkerOnboardingStep.manualLocation);
    }
  }

  void _selectCvPath() {
    if (_cvAutofillBusy) {
      return;
    }
    if (_selectedCvFileName != null) {
      setState(() {
        _setupPath = _SetupPath.cv;
        _step = _WorkerOnboardingStep.cvReview;
      });
      return;
    }
    setState(() => _setupPath = _SetupPath.cv);
    unawaited(_pickAndParseCv());
  }

  void _selectManualPath() {
    if (_cvAutofillBusy) {
      return;
    }
    setState(() {
      _setupPath = _SetupPath.manual;
      _step = _WorkerOnboardingStep.manualName;
    });
  }

  double _onboardingProgressFraction() {
    switch (_step) {
      case _WorkerOnboardingStep.choice:
        return 0.28;
      case _WorkerOnboardingStep.manualName:
        return 0.42;
      case _WorkerOnboardingStep.manualLocation:
        return 0.58;
      case _WorkerOnboardingStep.manualSkills:
        return 0.74;
      case _WorkerOnboardingStep.cvReview:
        return 0.88;
    }
  }

  @override
  Widget build(BuildContext context) {
    final actionState = ref.watch(authActionControllerProvider);
    final loading = actionState.isLoading || _cvAutofillBusy;

    return Scaffold(
      backgroundColor: WorkNowBananiPalette.background,
      body: BananiResponsivePage(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            BananiBackButton(onPressed: loading ? () {} : _back),
            BananiPartialProgressBar(fraction: _onboardingProgressFraction()),
            const SizedBox(height: 20),
            Expanded(child: _buildStepBody()),
            if (actionState.hasError) ...[
              Text(
                AuthErrorMessageMapper.map(actionState.error!),
                style: const TextStyle(
                  color: WorkNowBananiPalette.primary,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 8),
            ],
            ..._buildStepActions(actionState),
          ],
        ),
      ),
    );
  }

  Widget _buildStepBody() {
    return switch (_step) {
      _WorkerOnboardingStep.choice => _buildChoiceStep(),
      _WorkerOnboardingStep.cvReview => _buildCvReviewStep(),
      _WorkerOnboardingStep.manualName => _buildManualNameStep(),
      _WorkerOnboardingStep.manualLocation => _buildManualLocationStep(),
      _WorkerOnboardingStep.manualSkills => _buildManualSkillsStep(),
    };
  }

  List<Widget> _buildStepActions(AsyncValue<void> actionState) {
    final loading = actionState.isLoading || _cvAutofillBusy;

    return switch (_step) {
      _WorkerOnboardingStep.choice => const [],
      _WorkerOnboardingStep.cvReview => [
        BananiPrimaryButton(
          label: 'Confirm Profile & Start Swiping',
          icon: Icons.auto_awesome_rounded,
          loading: loading,
          onPressed: loading
              ? null
              : () => _completeWorkerRoleAndGo(
                    WorkerProfileSetupPreviewPage.routePath,
                  ),
        ),
      ],
      _WorkerOnboardingStep.manualName => [
        BananiNextButton(
          onPressed: () => setState(() => _step = _WorkerOnboardingStep.manualLocation),
        ),
      ],
      _WorkerOnboardingStep.manualLocation => [
        BananiNextButton(
          onPressed: () => setState(() => _step = _WorkerOnboardingStep.manualSkills),
        ),
      ],
      _WorkerOnboardingStep.manualSkills => [
        BananiNextButton(
          isFinish: true,
          loading: loading,
          onPressed: loading
              ? null
              : () => _completeWorkerRoleAndGo(
                    WorkerProfileSetupPreviewPage.routePath,
                  ),
        ),
      ],
    };
  }

  Widget _buildChoiceStep() {
    return ListView(
      children: [
        const BananiPageTitle(
          title: 'How would you like to set up?',
          subtitle: 'Choose a way to create your hospitality card.',
        ),
        const SizedBox(height: 20),
        _WorkerPathCard(
          title: 'Upload CV / Resume',
          description:
              'Upload your file. We’ll auto-fill your details.',
          icon: Icons.description_outlined,
          recommended: true,
          selected: _setupPath == _SetupPath.cv,
          onTap: _selectCvPath,
        ),
        const SizedBox(height: 14),
        _WorkerPathCard(
          title: 'Fill Details Manually',
          description:
              'Enter your info step by step. Takes less than 3 minutes.',
          icon: Icons.edit_outlined,
          selected: _setupPath == _SetupPath.manual,
          onTap: _selectManualPath,
        ),
        if (_cvAutofillBusy) ...[
          const SizedBox(height: 20),
          const Center(
            child: SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: WorkNowBananiPalette.primary,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildCvReviewStep() {
    return ListView(
      children: [
        if (_selectedCvFileName != null) ...[
          _CvUploadedBanner(
            fileName: _selectedCvFileName!,
            parsedCount: _parsedFieldCount,
            onChange: _pickAndParseCv,
            busy: _cvAutofillBusy,
            uploadProgress: _cvUploadProgress,
            savedToProfile: _resumeDocument != null,
          ),
          const SizedBox(height: 16),
        ],
        const BananiPageTitle(
          title: 'Review Extracted Details',
          subtitle: 'Verify or edit the extracted details from your resume below.',
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _BananiTextField(
                label: 'First Name',
                controller: _firstNameController,
                icon: Icons.person_outline,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _BananiTextField(
                label: 'Middle Name ○',
                controller: _middleNameController,
                icon: Icons.person_outline,
                hint: 'Enter middle name',
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _BananiTextField(
          label: 'Last Name',
          controller: _lastNameController,
          icon: Icons.person_outline,
        ),
        const SizedBox(height: 12),
        _BananiTextField(
          label: 'Location',
          controller: _locationController,
          icon: Icons.place_outlined,
          hint: 'Enter address, city or postcode',
        ),
        const SizedBox(height: 14),
        const _BananiFieldLabel('Availability'),
        const SizedBox(height: 8),
        _OnboardingAvailabilityPicker(
          selected: _selectedAvailability,
          onToggle: _toggleAvailability,
        ),
        const SizedBox(height: 14),
        const _BananiFieldLabel('Hospitality Skills'),
        const SizedBox(height: 8),
        OnboardingHospitalitySkillsSection(
          mode: OnboardingSkillsDisplayMode.extractedOnly,
          selected: _selectedSkills,
          onToggle: _toggleSkill,
          onSkillAdded: _addSkillFromPanel,
          accentColor: WorkNowBananiPalette.primary,
          chipBackgroundColor: WorkNowBananiPalette.input,
          selectedFillColor: WorkNowBananiPalette.primary.withValues(alpha: 0.2),
        ),
      ],
    );
  }

  Widget _buildManualNameStep() {
    return ListView(
      children: [
        const BananiPageTitle(
          title: 'Tell us your name',
          subtitle:
              'Pre-filled from your signup information. Feel free to edit.',
        ),
        const SizedBox(height: 20),
        _BananiTextField(
          label: 'First Name',
          controller: _firstNameController,
          icon: Icons.person_outline,
          hint: 'Alex',
        ),
        const SizedBox(height: 12),
        _BananiTextField(
          label: 'Middle Name ○',
          controller: _middleNameController,
          icon: Icons.person_outline,
          hint: 'Enter middle name',
        ),
        const SizedBox(height: 12),
        _BananiTextField(
          label: 'Last Name',
          controller: _lastNameController,
          icon: Icons.person_outline,
          hint: 'Johnson',
        ),
      ],
    );
  }

  Widget _buildManualLocationStep() {
    return ListView(
      children: [
        const BananiPageTitle(
          title: 'Location & Availability',
          subtitle: 'We use this to surface nearby opportunities instantly.',
        ),
        const SizedBox(height: 20),
        _BananiTextField(
          label: 'Your Location',
          controller: _locationController,
          icon: Icons.place_outlined,
          hint: 'Enter address, city or postcode',
        ),
        const SizedBox(height: 10),
        _DetectLocationButton(
          busy: _locationDetectBusy,
          onPressed: _detectLocation,
        ),
        const SizedBox(height: 18),
        const _BananiFieldLabel('Available contract types (select multiple)'),
        const SizedBox(height: 8),
        _OnboardingAvailabilityPicker(
          selected: _selectedAvailability,
          onToggle: _toggleAvailability,
          stacked: true,
        ),
      ],
    );
  }

  Widget _buildManualSkillsStep() {
    return ListView(
      children: [
        const BananiPageTitle(
          title: 'Hospitality Skills',
          subtitle:
              'Pick from popular roles or tap + to search and add more.',
        ),
        const SizedBox(height: 16),
        const _BananiFieldLabel('Select hospitality specialties'),
        const SizedBox(height: 8),
        OnboardingHospitalitySkillsSection(
          mode: OnboardingSkillsDisplayMode.manualStarters,
          selected: _selectedSkills,
          onToggle: _toggleSkill,
          onSkillAdded: _addSkillFromPanel,
          accentColor: WorkNowBananiPalette.primary,
          chipBackgroundColor: WorkNowBananiPalette.input,
          selectedFillColor: WorkNowBananiPalette.primary.withValues(alpha: 0.2),
        ),
        const SizedBox(height: 20),
        const _BananiFieldLabel('Matching preferences (max distance & rates)'),
        const SizedBox(height: 8),
        BananiMatchingPreferencesPanel(
          minHourlyPay: _minHourlyPay,
          maxDistanceMiles: _maxDistanceMiles,
          onMinPayChanged: (v) => setState(() => _minHourlyPay = v),
          onDistanceChanged: (v) => setState(() => _maxDistanceMiles = v),
        ),
      ],
    );
  }
}

class _CvUploadedBanner extends StatelessWidget {
  const _CvUploadedBanner({
    required this.fileName,
    required this.parsedCount,
    required this.onChange,
    required this.busy,
    this.uploadProgress,
    this.savedToProfile = false,
  });

  final String fileName;
  final int parsedCount;
  final VoidCallback onChange;
  final bool busy;
  final double? uploadProgress;
  final bool savedToProfile;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            WorkNowBananiPalette.primary.withValues(alpha: 0.1),
            WorkNowBananiPalette.primary.withValues(alpha: 0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(WorkNowBananiPalette.radiusMd),
        border: Border.all(
          color: WorkNowBananiPalette.primary.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: WorkNowBananiPalette.primary.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.description_outlined,
              color: WorkNowBananiPalette.primary,
              size: 16,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  fileName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: WorkNowBananiPalette.foreground,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  _statusLine(),
                  style: TextStyle(
                    color: uploadProgress != null
                        ? WorkNowBananiPalette.mutedForeground
                        : WorkNowBananiPalette.primary,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (uploadProgress != null) ...[
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: uploadProgress,
                      minHeight: 4,
                      backgroundColor: WorkNowBananiPalette.border,
                      color: WorkNowBananiPalette.primary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          TextButton(
            onPressed: busy ? null : onChange,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (busy)
                  const SizedBox(
                    width: 12,
                    height: 12,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                else
                  const Icon(
                    Icons.refresh_rounded,
                    size: 12,
                    color: WorkNowBananiPalette.primary,
                  ),
                const SizedBox(width: 4),
                const Text(
                  'Change',
                  style: TextStyle(
                    color: WorkNowBananiPalette.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _statusLine() {
    if (uploadProgress != null) {
      final pct = (uploadProgress! * 100).round();
      return pct > 0
          ? 'Saving resume to your profile… $pct%'
          : 'Saving resume to your profile…';
    }
    if (savedToProfile) {
      return parsedCount > 0
          ? 'Saved to profile · parsed $parsedCount fields'
          : 'Saved to your profile';
    }
    if (parsedCount > 0) {
      return 'Auto-parsed $parsedCount fields successfully';
    }
    return 'Review and complete any missing fields';
  }
}

class _BananiFieldLabel extends StatelessWidget {
  const _BananiFieldLabel(this.text);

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

class _BananiTextField extends StatelessWidget {
  const _BananiTextField({
    required this.label,
    required this.controller,
    required this.icon,
    this.hint,
  });

  final String label;
  final TextEditingController controller;
  final IconData icon;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _BananiFieldLabel(label),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: WorkNowBananiPalette.input,
            borderRadius: BorderRadius.circular(WorkNowBananiPalette.radiusSm),
            border: Border.all(color: WorkNowBananiPalette.border),
          ),
          child: TextField(
            controller: controller,
            style: const TextStyle(
              color: WorkNowBananiPalette.foreground,
              fontSize: 14,
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(
                color: WorkNowBananiPalette.mutedForeground.withValues(alpha: 0.62),
              ),
              prefixIcon: Icon(
                icon,
                size: 16,
                color: WorkNowBananiPalette.mutedForeground,
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 14,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _DetectLocationButton extends StatelessWidget {
  const _DetectLocationButton({
    required this.busy,
    required this.onPressed,
  });

  final bool busy;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: busy ? null : onPressed,
        icon: busy
            ? const SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(
                Icons.navigation_outlined,
                size: 14,
                color: WorkNowBananiPalette.primary,
              ),
        label: const Text(
          'Detect My Current Location',
          style: TextStyle(
            color: WorkNowBananiPalette.primary,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
        style: OutlinedButton.styleFrom(
          backgroundColor: WorkNowBananiPalette.input,
          side: const BorderSide(color: WorkNowBananiPalette.border),
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(WorkNowBananiPalette.radiusSm),
          ),
        ),
      ),
    );
  }
}

/// Full time / part time / casual — tap to select (multi-select).
class _OnboardingAvailabilityPicker extends StatelessWidget {
  const _OnboardingAvailabilityPicker({
    required this.selected,
    required this.onToggle,
    this.stacked = false,
  });

  final Set<String> selected;
  final ValueChanged<String> onToggle;
  final bool stacked;

  @override
  Widget build(BuildContext context) {
    final tiles = _kAvailabilityOptions
        .map(
          (opt) => _AvailabilityTile(
            label: opt.label,
            value: opt.value,
            selected: selected.contains(opt.value),
            onTap: () => onToggle(opt.value),
            stacked: stacked,
          ),
        )
        .toList();

    if (stacked) {
      return Column(
        children: [
          for (var i = 0; i < tiles.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            tiles[i],
          ],
        ],
      );
    }

    return Row(
      children: [
        for (var i = 0; i < tiles.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(child: tiles[i]),
        ],
      ],
    );
  }
}

class _AvailabilityTile extends StatelessWidget {
  const _AvailabilityTile({
    required this.label,
    required this.value,
    required this.selected,
    required this.onTap,
    required this.stacked,
  });

  final String label;
  final String value;
  final bool selected;
  final VoidCallback onTap;
  final bool stacked;

  @override
  Widget build(BuildContext context) {
    if (stacked) {
      return Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(WorkNowBananiPalette.radiusSm),
          child: Ink(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: selected
                  ? WorkNowBananiPalette.primary.withValues(alpha: 0.1)
                  : WorkNowBananiPalette.input,
              borderRadius: BorderRadius.circular(WorkNowBananiPalette.radiusSm),
              border: Border.all(
                color: selected
                    ? WorkNowBananiPalette.primary
                    : WorkNowBananiPalette.border,
                width: selected ? 2 : 1,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      color: selected
                          ? WorkNowBananiPalette.primary
                          : WorkNowBananiPalette.foreground,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: selected
                        ? WorkNowBananiPalette.primary
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(
                      color: selected
                          ? WorkNowBananiPalette.primary
                          : WorkNowBananiPalette.mutedForeground,
                    ),
                  ),
                  child: selected
                      ? const Icon(Icons.check, size: 12, color: Colors.white)
                      : null,
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(WorkNowBananiPalette.radiusSm),
        child: Ink(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          decoration: BoxDecoration(
            color: selected
                ? WorkNowBananiPalette.primary.withValues(alpha: 0.2)
                : WorkNowBananiPalette.input,
            borderRadius: BorderRadius.circular(WorkNowBananiPalette.radiusSm),
            border: Border.all(
              color: selected
                  ? WorkNowBananiPalette.primary
                  : WorkNowBananiPalette.border,
            ),
          ),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 1,
                style: TextStyle(
                  color: selected
                      ? WorkNowBananiPalette.primary
                      : WorkNowBananiPalette.mutedForeground,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WorkerPathCard extends StatelessWidget {
  const _WorkerPathCard({
    required this.title,
    required this.description,
    required this.icon,
    required this.selected,
    required this.onTap,
    this.recommended = false,
  });

  final String title;
  final String description;
  final IconData icon;
  final bool selected;
  final bool recommended;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(WorkNowBananiPalette.radiusLg),
        child: Ink(
          decoration: WorkNowBananiPalette.cardDecoration(selected: selected),
          padding: const EdgeInsets.all(20),
          child: Stack(
            children: [
              if (recommended && selected)
                Positioned(
                  top: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: WorkNowBananiPalette.primary,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Text(
                      'RECOMMENDED',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: selected
                          ? WorkNowBananiPalette.primary.withValues(alpha: 0.2)
                          : WorkNowBananiPalette.muted,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      icon,
                      color: selected
                          ? WorkNowBananiPalette.primary
                          : WorkNowBananiPalette.mutedForeground,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            color: WorkNowBananiPalette.foreground,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          description,
                          style: const TextStyle(
                            color: WorkNowBananiPalette.mutedForeground,
                            fontSize: 12,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
