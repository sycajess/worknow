import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/worknow_banani_palette.dart';
import '../../../../shared/presentation/widgets/banani_onboarding_widgets.dart';
import '../../../../shared/presentation/widgets/banani_responsive_page.dart';
import '../../../auth/presentation/pages/employer_home_page.dart';
import '../../domain/models/employer_profile.dart';
import '../providers/employer_profile_providers.dart';
import '../widgets/employer_company_logo_preview.dart';
import 'employer_profile_form_page.dart';

/// Read-only review after company profile setup, before entering the app.
class EmployerProfileSetupPreviewPage extends ConsumerStatefulWidget {
  const EmployerProfileSetupPreviewPage({super.key});

  static const String routeName = 'employer-profile-setup-preview';
  static const String routePath = '/employer/profile/setup-preview';

  @override
  ConsumerState<EmployerProfileSetupPreviewPage> createState() =>
      _EmployerProfileSetupPreviewPageState();
}

class _EmployerProfileSetupPreviewPageState
    extends ConsumerState<EmployerProfileSetupPreviewPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animCtrl;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
    _fade = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _animCtrl.forward();
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  String _initials(String companyName) {
    final trimmed = companyName.trim();
    if (trimmed.isEmpty) return '?';
    final words = trimmed.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    if (words.length >= 2) {
      return '${words.first[0]}${words[1][0]}'.toUpperCase();
    }
    return trimmed[0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(employerProfileByCurrentUserProvider);

    return Scaffold(
      backgroundColor: WorkNowBananiPalette.background,
      body: BananiResponsivePage(
        child: profileAsync.when(
          loading: () => const Center(
            child: CircularProgressIndicator(color: WorkNowBananiPalette.primary),
          ),
          error: (_, _) => _EmptyState(
            onEdit: () => context.go(EmployerProfileFormPage.routePath),
          ),
          data: (profile) {
            if (profile == null) {
              return _EmptyState(
                onEdit: () => context.go(EmployerProfileFormPage.routePath),
              );
            }
            return _buildBody(profile);
          },
        ),
      ),
    );
  }

  Widget _buildBody(EmployerProfile profile) {
    final companyName = profile.companyName.trim().isNotEmpty
        ? profile.companyName.trim()
        : 'Your company';
    final logoUrl = profile.logoUrl?.trim() ?? '';
    final hasLogo = logoUrl.isNotEmpty;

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
                    onPressed: () => context.go(EmployerProfileFormPage.routePath),
                  ),
                  const Expanded(
                    child: Text(
                      'Company profile',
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
                  const BananiStepLabel(label: 'Setup complete'),
                  const SizedBox(height: 8),
                  const BananiPageTitle(
                    title: 'You\'re ready to hire',
                  ),
                  const SizedBox(height: 20),
                  _CompanyHeroCard(
                    companyName: companyName,
                    initials: _initials(companyName),
                    logoUrl: hasLogo ? logoUrl : null,
                  ),
                  const SizedBox(height: 16),
                  if (profile.location.trim().isNotEmpty)
                    _InfoTile(
                      icon: Icons.place_outlined,
                      label: 'Location',
                      value: profile.location.trim(),
                    ),
                  if (profile.description.trim().isNotEmpty) ...[
                    const SizedBox(height: 10),
                    _InfoTile(
                      icon: Icons.info_outline_rounded,
                      label: 'About',
                      value: profile.description.trim(),
                      maxLines: 4,
                    ),
                  ],
                  if (profile.contactName.trim().isNotEmpty ||
                      profile.contactEmail.trim().isNotEmpty ||
                      profile.contactPhone.trim().isNotEmpty) ...[
                    const SizedBox(height: 16),
                    const Text(
                      'CONTACT',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1,
                        color: WorkNowBananiPalette.mutedForeground,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (profile.contactName.trim().isNotEmpty)
                      _InfoTile(
                        icon: Icons.person_outline_rounded,
                        label: 'Name',
                        value: profile.contactName.trim(),
                      ),
                    if (profile.contactEmail.trim().isNotEmpty) ...[
                      const SizedBox(height: 10),
                      _InfoTile(
                        icon: Icons.email_outlined,
                        label: 'Email',
                        value: profile.contactEmail.trim(),
                      ),
                    ],
                    if (profile.contactPhone.trim().isNotEmpty) ...[
                      const SizedBox(height: 10),
                      _InfoTile(
                        icon: Icons.phone_outlined,
                        label: 'Phone',
                        value: profile.contactPhone.trim(),
                      ),
                    ],
                  ],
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
                    onPressed: () => context.go(
                      EmployerHomePage.routeWithTab(EmployerHomePage.tabJobs),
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

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onEdit});

  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'No company profile found yet.',
              textAlign: TextAlign.center,
              style: TextStyle(color: WorkNowBananiPalette.mutedForeground),
            ),
            const SizedBox(height: 16),
            BananiPrimaryButton(label: 'Set up company profile', onPressed: onEdit),
          ],
        ),
      ),
    );
  }
}

class _CompanyHeroCard extends StatelessWidget {
  const _CompanyHeroCard({
    required this.companyName,
    required this.initials,
    this.logoUrl,
  });

  final String companyName;
  final String initials;
  final String? logoUrl;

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
            clipBehavior: Clip.antiAlias,
            child: logoUrl != null
                ? EmployerCompanyLogoPreview(
                    logoUrl: logoUrl!,
                    fallback: Center(
                      child: Text(
                        initials,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  )
                : Center(
                    child: Text(
                      initials,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  companyName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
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
    this.maxLines = 2,
  });

  final IconData icon;
  final String label;
  final String value;
  final int maxLines;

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
                  maxLines: maxLines,
                  overflow: TextOverflow.ellipsis,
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
