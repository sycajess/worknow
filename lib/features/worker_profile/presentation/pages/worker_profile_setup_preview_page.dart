import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/worknow_banani_palette.dart';
import '../../../../shared/presentation/widgets/banani_onboarding_widgets.dart';
import '../../../../shared/presentation/widgets/banani_responsive_page.dart';
import '../../../auth/presentation/pages/worker_home_page.dart';
import '../../../onboarding/presentation/pages/worker_job_preferences_page.dart';
import '../../domain/models/worker_profile.dart';
import '../providers/worker_onboarding_prefill_provider.dart';
import '../providers/worker_profile_providers.dart';
import '../services/worker_onboarding_profile_persist.dart';
import 'worker_profile_form_page.dart';

/// Read-only review of onboarding data before continuing to job preferences.
class WorkerProfileSetupPreviewPage extends ConsumerStatefulWidget {
  const WorkerProfileSetupPreviewPage({super.key});

  static const String routeName = 'worker-profile-setup-preview';
  static const String routePath = '/onboarding/worker-profile-preview';

  @override
  ConsumerState<WorkerProfileSetupPreviewPage> createState() =>
      _WorkerProfileSetupPreviewPageState();
}

class _WorkerProfileSetupPreviewPageState
    extends ConsumerState<WorkerProfileSetupPreviewPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animCtrl;
  late final Animation<double> _fade;
  bool _isContinuing = false;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
    _fade = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _animCtrl.forward();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      persistWorkerOnboardingDraft(ref, snackbarContext: context);
    });
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  String _displayName(_PreviewData data) {
    final parts = [
      data.firstName,
      if (data.middleName.trim().isNotEmpty) data.middleName.trim(),
      data.lastName,
    ].where((p) => p.trim().isNotEmpty);
    final joined = parts.join(' ').trim();
    return joined.isEmpty ? 'Your profile' : joined;
  }

  String _initials(_PreviewData data) {
    final name = _displayName(data);
    if (name == 'Your profile') return '?';
    final bits = name.split(' ').where((w) => w.isNotEmpty).toList();
    if (bits.isEmpty) return '?';
    if (bits.length == 1) return bits.first[0].toUpperCase();
    return '${bits.first[0]}${bits.last[0]}'.toUpperCase();
  }

  Future<void> _onContinue() async {
    if (_isContinuing) return;
    setState(() => _isContinuing = true);
    await persistWorkerOnboardingDraft(ref, snackbarContext: context);
    ref.read(workerOnboardingPrefillProvider.notifier).state = null;
    if (!mounted) return;
    setState(() => _isContinuing = false);
    context.go(WorkerJobPreferencesPage.routePath);
  }

  _PreviewData _dataFromProfile(WorkerProfile? profile, WorkerOnboardingPrefill? prefill) {
    if (profile != null) {
      return _PreviewData(
        firstName: profile.firstName,
        middleName: profile.middleName,
        lastName: profile.lastName,
        location: profile.location,
        availability: profile.availability,
        skills: profile.skills.isNotEmpty
            ? profile.skills
            : profile.roleInterests,
      );
    }
    if (prefill != null) {
      final skills = prefill.skillsInput
          .split(',')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();
      return _PreviewData(
        firstName: prefill.firstName,
        middleName: prefill.middleName,
        lastName: prefill.lastName,
        location: prefill.location,
        availability: prefill.availability,
        skills: skills,
      );
    }
    return const _PreviewData();
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(workerProfileByCurrentUserProvider);
    final prefill = ref.watch(workerOnboardingPrefillProvider);

    return Scaffold(
      backgroundColor: WorkNowBananiPalette.background,
      body: BananiResponsivePage(
        child: profileAsync.when(
          loading: () => const Center(
            child: CircularProgressIndicator(color: WorkNowBananiPalette.primary),
          ),
          error: (_, _) => _buildBody(_dataFromProfile(null, prefill)),
          data: (profile) => _buildBody(_dataFromProfile(profile, prefill)),
        ),
      ),
    );
  }

  Widget _buildBody(_PreviewData data) {
    final name = _displayName(data);
    final initials = _initials(data);

    return FadeTransition(
      opacity: _fade,
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
              child: Row(
                children: [
                  BananiBackButton(
                    onPressed: _isContinuing
                        ? () {}
                        : () {
                            if (context.canPop()) {
                              context.pop();
                            } else {
                              context.go(WorkerHomePage.routePath);
                            }
                          },
                  ),
                  const Expanded(
                    child: Text(
                      'Your profile',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: WorkNowBananiPalette.foreground,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  const BananiPageTitle(
                    title: 'Review your profile',
                    subtitle: 'Review before you start swiping',
                  ),
                  const SizedBox(height: 20),
                  _ProfileHeroCard(name: name, initials: initials),
                  const SizedBox(height: 16),
                  if (data.location.trim().isNotEmpty)
                    _InfoTile(
                      icon: Icons.place_outlined,
                      label: 'Location',
                      value: data.location.trim(),
                    ),
                  if (data.availability.trim().isNotEmpty) ...[
                    const SizedBox(height: 10),
                    _InfoTile(
                      icon: Icons.schedule_outlined,
                      label: 'Availability',
                      value: data.availability.trim(),
                    ),
                  ],
                  if (data.skills.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    const Text(
                      'SKILLS',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1,
                        color: WorkNowBananiPalette.mutedForeground,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final skill in data.skills)
                          Chip(
                            label: Text(skill),
                            backgroundColor: WorkNowBananiPalette.primary
                                .withValues(alpha: 0.12),
                            side: BorderSide(
                              color: WorkNowBananiPalette.primary
                                  .withValues(alpha: 0.35),
                            ),
                            labelStyle: const TextStyle(
                              color: WorkNowBananiPalette.foreground,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: WorkNowBananiPalette.input.withValues(alpha: 0.5),
                      borderRadius:
                          BorderRadius.circular(WorkNowBananiPalette.radiusMd),
                      border: Border.all(color: WorkNowBananiPalette.border),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.visibility_outlined,
                          color: WorkNowBananiPalette.primary,
                          size: 22,
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'This is how employers will see you on job cards. You can add a photo and more details anytime from Profile.',
                            style: TextStyle(
                              fontSize: 12,
                              height: 1.4,
                              color: WorkNowBananiPalette.mutedForeground,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  BananiPrimaryButton(
                    label: 'Continue',
                    icon: Icons.arrow_forward_rounded,
                    loading: _isContinuing,
                    onPressed: _isContinuing ? null : _onContinue,
                  ),
                  const SizedBox(height: 10),
                  TextButton(
                    onPressed: _isContinuing
                        ? null
                        : () => context.go(WorkerProfileFormPage.routePath),
                    child: const Text(
                      'Edit details',
                      style: TextStyle(
                        color: WorkNowBananiPalette.mutedForeground,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PreviewData {
  const _PreviewData({
    this.firstName = '',
    this.middleName = '',
    this.lastName = '',
    this.location = '',
    this.availability = '',
    this.skills = const [],
  });

  final String firstName;
  final String middleName;
  final String lastName;
  final String location;
  final String availability;
  final List<String> skills;
}

class _ProfileHeroCard extends StatelessWidget {
  const _ProfileHeroCard({required this.name, required this.initials});

  final String name;
  final String initials;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: WorkNowBananiPalette.primaryButton,
        borderRadius: BorderRadius.circular(WorkNowBananiPalette.radiusXl),
        boxShadow: [
          BoxShadow(
            color: WorkNowBananiPalette.primary.withValues(alpha: 0.35),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.2),
              border: Border.all(color: Colors.white, width: 3),
            ),
            alignment: Alignment.center,
            child: Text(
              initials,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                const Text(
                  'Worker profile',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: WorkNowBananiPalette.carbonCard,
        borderRadius: BorderRadius.circular(WorkNowBananiPalette.radiusLg),
        border: Border.all(color: WorkNowBananiPalette.carbonBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: WorkNowBananiPalette.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              icon,
              color: WorkNowBananiPalette.primary,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: WorkNowBananiPalette.mutedForeground,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: WorkNowBananiPalette.foreground,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
