import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/theme/worknow_banani_palette.dart';
import '../../../../core/theme/worknow_spacing.dart';
import '../../../../shared/presentation/widgets/banani_auth_widgets.dart';
import '../../../../shared/presentation/widgets/banani_onboarding_widgets.dart';
import '../../../../work_now_landing.dart';
import '../../domain/legal/worknow_legal_documents.dart';
import '../../domain/models/legal_acceptance.dart';
import '../providers/sign_up_terms_accepted_provider.dart';
import 'sign_up_page.dart';

/// Terms and privacy must be accepted here before the sign-up form.
class TermsAndConditionsPage extends ConsumerStatefulWidget {
  const TermsAndConditionsPage({super.key});

  static const String routeName = 'terms-and-conditions';
  static const String routePath = '/auth/terms';

  @override
  ConsumerState<TermsAndConditionsPage> createState() =>
      _TermsAndConditionsPageState();
}

class _TermsAndConditionsPageState extends ConsumerState<TermsAndConditionsPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  late bool _accepted;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _accepted = ref.read(signUpLegalAcceptanceProvider) != null;
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _goBack() {
    if (context.canPop()) {
      context.pop();
      return;
    }
    context.go(WorkNowLandingPage.routePath);
  }

  void _continue() {
    if (!_accepted) return;
    ref.read(signUpLegalAcceptanceProvider.notifier).state = LegalAcceptance(
      termsVersion: WorkNowLegalDocuments.termsVersion,
      privacyVersion: WorkNowLegalDocuments.privacyVersion,
      acceptedAt: DateTime.now(),
    );
    context.go(SignUpPage.routePath);
  }

  Future<void> _openUrl(String url) async {
    final uri = Uri.parse(url);
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open link.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BananiAuthScaffold(
      onBack: _goBack,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Terms & Privacy',
            style: TextStyle(
              color: WorkNowBananiPalette.foreground,
              fontSize: 32,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
              height: 1.1,
            ),
          ),
          const SizedBox(height: WorkNowSpacing.sm),
          const Text(
            'Review the summary below, then continue to create your account.',
            style: TextStyle(
              color: WorkNowBananiPalette.mutedForeground,
              fontSize: 15,
              height: 1.45,
            ),
          ),
          const SizedBox(height: WorkNowSpacing.md),
          TabBar(
            controller: _tabController,
            labelColor: WorkNowBananiPalette.primary,
            unselectedLabelColor: WorkNowBananiPalette.mutedForeground,
            labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
            unselectedLabelStyle:
                const TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
            indicatorColor: WorkNowBananiPalette.primary,
            indicatorWeight: 3,
            indicatorSize: TabBarIndicatorSize.label,
            tabs: [
              Tab(text: 'Terms v${WorkNowLegalDocuments.termsVersion}'),
              Tab(text: 'Privacy v${WorkNowLegalDocuments.privacyVersion}'),
            ],
          ),
          const SizedBox(height: WorkNowSpacing.sm),
          Expanded(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: WorkNowBananiPalette.carbonCard,
                borderRadius:
                    BorderRadius.circular(WorkNowBananiPalette.radiusLg),
                border: Border.all(color: WorkNowBananiPalette.border),
              ),
              child: ClipRRect(
                borderRadius:
                    BorderRadius.circular(WorkNowBananiPalette.radiusLg),
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _LegalSummaryPanel(
                      summary: WorkNowLegalDocuments.termsSummary,
                      fullDocumentLabel: 'Read full Terms & Conditions',
                      fullDocumentUrl: WorkNowLegalDocuments.fullTermsUrl,
                      onOpenUrl: _openUrl,
                    ),
                    _LegalSummaryPanel(
                      summary: WorkNowLegalDocuments.privacySummary,
                      fullDocumentLabel: 'Read full Privacy Policy',
                      fullDocumentUrl: WorkNowLegalDocuments.fullPrivacyUrl,
                      onOpenUrl: _openUrl,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: WorkNowSpacing.md),
          BananiAuthCheckboxTile(
            value: _accepted,
            onChanged: (v) => setState(() => _accepted = v ?? false),
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Text(
                  'By continuing, I agree to the ',
                  style: TextStyle(
                    color: WorkNowBananiPalette.foreground,
                    fontSize: 13,
                    height: 1.45,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                _LegalInlineLink(
                  label: 'Terms & Conditions',
                  onTap: () => _openUrl(WorkNowLegalDocuments.fullTermsUrl),
                ),
                const Text(
                  ' and ',
                  style: TextStyle(
                    color: WorkNowBananiPalette.foreground,
                    fontSize: 13,
                    height: 1.45,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                _LegalInlineLink(
                  label: 'Privacy Policy',
                  onTap: () => _openUrl(WorkNowLegalDocuments.fullPrivacyUrl),
                ),
                const Text(
                  '.',
                  style: TextStyle(
                    color: WorkNowBananiPalette.foreground,
                    fontSize: 13,
                    height: 1.45,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: WorkNowSpacing.md),
          BananiPrimaryButton(
            label: 'Continue',
            fontSize: 15,
            icon: Icons.arrow_forward_rounded,
            onPressed: _accepted ? _continue : null,
          ),
        ],
      ),
    );
  }
}

class _LegalSummaryPanel extends StatefulWidget {
  const _LegalSummaryPanel({
    required this.summary,
    required this.fullDocumentLabel,
    required this.fullDocumentUrl,
    required this.onOpenUrl,
  });

  final List<String> summary;
  final String fullDocumentLabel;
  final String fullDocumentUrl;
  final Future<void> Function(String url) onOpenUrl;

  @override
  State<_LegalSummaryPanel> createState() => _LegalSummaryPanelState();
}

class _LegalSummaryPanelState extends State<_LegalSummaryPanel> {
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scrollbar(
      controller: _scrollController,
      thumbVisibility: true,
      child: SingleChildScrollView(
        controller: _scrollController,
        padding: const EdgeInsets.all(WorkNowSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final paragraph in widget.summary) ...[
              Text(
                paragraph,
                style: const TextStyle(
                  color: WorkNowBananiPalette.foreground,
                  fontSize: 14,
                  height: 1.5,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: WorkNowSpacing.sm),
            ],
            TextButton(
              onPressed: () => widget.onOpenUrl(widget.fullDocumentUrl),
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                widget.fullDocumentLabel,
                style: const TextStyle(
                  color: WorkNowBananiPalette.primary,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LegalInlineLink extends StatelessWidget {
  const _LegalInlineLink({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Text(
        label,
        style: const TextStyle(
          color: WorkNowBananiPalette.primary,
          fontSize: 13,
          height: 1.45,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
