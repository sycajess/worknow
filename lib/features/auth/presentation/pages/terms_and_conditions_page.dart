import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/worknow_banani_palette.dart';
import '../../../../core/theme/worknow_spacing.dart';
import '../../../../shared/presentation/widgets/banani_auth_widgets.dart';
import '../../../../shared/presentation/widgets/banani_onboarding_widgets.dart';
import '../../../../work_now_landing.dart';
import '../providers/sign_up_terms_accepted_provider.dart';
import 'sign_up_page.dart';

/// Terms must be accepted here before the sign-up form.
class TermsAndConditionsPage extends ConsumerStatefulWidget {
  const TermsAndConditionsPage({super.key});

  static const String routeName = 'terms-and-conditions';
  static const String routePath = '/auth/terms';

  @override
  ConsumerState<TermsAndConditionsPage> createState() =>
      _TermsAndConditionsPageState();
}

class _TermsAndConditionsPageState extends ConsumerState<TermsAndConditionsPage> {
  final _scrollController = ScrollController();
  late bool _accepted;

  @override
  void initState() {
    super.initState();
    _accepted = ref.read(signUpTermsAcceptedProvider);
  }

  @override
  void dispose() {
    _scrollController.dispose();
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
    ref.read(signUpTermsAcceptedProvider.notifier).state = true;
    context.go(SignUpPage.routePath);
  }

  @override
  Widget build(BuildContext context) {
    return BananiAuthScaffold(
      onBack: _goBack,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Terms & Conditions',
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
            'Please read and accept before creating your account.',
            style: TextStyle(
              color: WorkNowBananiPalette.mutedForeground,
              fontSize: 15,
              height: 1.45,
            ),
          ),
          const SizedBox(height: WorkNowSpacing.lg),
          Expanded(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: WorkNowBananiPalette.carbonCard,
                borderRadius: BorderRadius.circular(WorkNowBananiPalette.radiusLg),
                border: Border.all(color: WorkNowBananiPalette.border),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(WorkNowBananiPalette.radiusLg),
                child: Scrollbar(
                  controller: _scrollController,
                  thumbVisibility: true,
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(WorkNowSpacing.md),
                    child: const _TermsBody(),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: WorkNowSpacing.md),
          BananiAuthCheckboxTile(
            value: _accepted,
            onChanged: (v) => setState(() => _accepted = v ?? false),
            child: const Text(
              'I have read and agree to the WorkNow Terms & Conditions, '
              'Privacy Policy, and mandatory pay transparency disclosures.',
              style: TextStyle(
                color: WorkNowBananiPalette.foreground,
                fontSize: 13,
                height: 1.45,
                fontWeight: FontWeight.w500,
              ),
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

class _TermsBody extends StatelessWidget {
  const _TermsBody();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _TermsSection(
          title: '1. Agreement',
          body:
              'By creating a WorkNow account, you agree to these Terms & Conditions '
              'and our policies governing use of the platform. If you do not agree, '
              'you may not register or use the service.',
        ),
        _TermsSection(
          title: '2. Eligibility',
          body:
              'You must be legally able to enter into a binding agreement and meet any '
              'local requirements to work or hire in hospitality. You are responsible for '
              'the accuracy of information you provide.',
        ),
        _TermsSection(
          title: '3. Platform use',
          body:
              'WorkNow connects hospitality workers and employers. We do not guarantee '
              'matches, shifts, or employment outcomes. You agree to use the app lawfully '
              'and respect other users.',
        ),
        _TermsSection(
          title: '4. Pay transparency',
          body:
              'Where applicable, pay and shift information displayed on listings must be '
              'honest and clear. Employers and workers agree to comply with mandatory '
              'pay transparency rules relevant to their jurisdiction.',
        ),
        _TermsSection(
          title: '5. Privacy & data',
          body:
              'We process account and profile data to operate matching, messaging, and '
              'safety features. See our Privacy Policy for how we collect, use, and '
              'protect your information.',
        ),
        _TermsSection(
          title: '6. Updates',
          body:
              'We may update these terms from time to time. Continued use after changes '
              'constitutes acceptance of the revised terms.',
        ),
      ],
    );
  }
}

class _TermsSection extends StatelessWidget {
  const _TermsSection({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: WorkNowSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: WorkNowBananiPalette.primary,
              fontSize: 14,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.2,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            body,
            style: const TextStyle(
              color: WorkNowBananiPalette.foreground,
              fontSize: 14,
              height: 1.5,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}
