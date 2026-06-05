import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/worknow_banani_palette.dart';
import '../../../../core/ui/worknow_snackbar.dart';
import '../../../../shared/presentation/widgets/banani_auth_widgets.dart';
import '../../../../shared/presentation/widgets/banani_onboarding_widgets.dart';
import '../controllers/auth_action_controller.dart';
import '../providers/pending_sign_up_name_provider.dart';
import '../providers/sign_up_terms_accepted_provider.dart';
import '../validation/auth_form_validators.dart';
import '../widgets/auth_error_banner.dart';
import '../widgets/google_sign_in_button.dart';
import 'role_selection_page.dart';
import 'sign_in_page.dart';
import 'terms_and_conditions_page.dart';

class SignUpPage extends ConsumerStatefulWidget {
  const SignUpPage({super.key});

  static const String routeName = 'sign-up';
  static const String routePath = '/auth/sign-up';

  @override
  ConsumerState<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends ConsumerState<SignUpPage> {
  final _formKey = GlobalKey<FormState>();
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;
  final _scrollController = ScrollController();
  final _firstNameController = TextEditingController();
  final _middleNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _ensureTermsAccepted());
  }

  void _ensureTermsAccepted() {
    if (!mounted) return;
    if (ref.read(signUpLegalAcceptanceProvider) == null) {
      context.go(TermsAndConditionsPage.routePath);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _firstNameController.dispose();
    _middleNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _goBack() {
    context.go(TermsAndConditionsPage.routePath);
  }

  @override
  Widget build(BuildContext context) {
    final authActionState = ref.watch(authActionControllerProvider);
    final authActionController = ref.read(authActionControllerProvider.notifier);
    final errorMessage = authActionController.errorMessage;

    return BananiAuthScaffold(
      onBack: _goBack,
      body: BananiAuthCenteredBody(
        scrollController: _scrollController,
        child: Form(
          key: _formKey,
          autovalidateMode: _autovalidateMode,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Create Your Profile',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: WorkNowBananiPalette.foreground,
                  fontSize: 34,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                  height: 1.05,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Join the fastest matching hospitality platform today.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: WorkNowBananiPalette.mutedForeground,
                  fontSize: 15,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 32),
              if (errorMessage != null) ...[
                AuthErrorBanner(message: errorMessage),
                const SizedBox(height: 14),
              ],
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: BananiAuthField(
                      label: 'First Name',
                      controller: _firstNameController,
                      hintText: 'Alex',
                      prefixIcon: Icons.person_outline_rounded,
                      validator: (value) {
                        final t = value?.trim() ?? '';
                        if (t.isEmpty) {
                          return 'First name is required.';
                        }
                        if (t.length < 2) {
                          return 'First name is too short.';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: BananiAuthField(
                      label: 'Middle Name',
                      controller: _middleNameController,
                      hintText: 'Lee',
                      prefixIcon: Icons.person_outline_rounded,
                      validator: (value) {
                        final t = value?.trim() ?? '';
                        if (t.isEmpty) {
                          return null;
                        }
                        if (t.length < 2) {
                          return 'Middle name is too short.';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              BananiAuthField(
                label: 'Last Name',
                controller: _lastNameController,
                hintText: 'Johnson',
                prefixIcon: Icons.person_outline_rounded,
                validator: (value) {
                  final t = value?.trim() ?? '';
                  if (t.isEmpty) {
                    return 'Last name is required.';
                  }
                  if (t.length < 2) {
                    return 'Last name is too short.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              BananiAuthField(
                label: 'Email address',
                controller: _emailController,
                hintText: 'alex@example.com',
                keyboardType: TextInputType.emailAddress,
                validator: AuthFormValidators.email,
                prefixIcon: Icons.mail_outline_rounded,
              ),
              const SizedBox(height: 14),
              BananiAuthField(
                label: 'Password',
                controller: _passwordController,
                hintText: 'Min 8 characters',
                obscureText: _obscurePassword,
                validator: AuthFormValidators.password,
                prefixIcon: Icons.lock_outline_rounded,
                suffixIcon: _obscurePassword
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                onToggleObscure: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
              ),
              const SizedBox(height: 14),
              BananiPrimaryButton(
                label: 'Create Account',
                fontSize: 15,
                icon: Icons.arrow_forward_rounded,
                loading: authActionState.isLoading,
                onPressed: _submitSignUp,
              ),
              const SizedBox(height: 14),
              const BananiAuthDivider(label: 'or register with'),
              const SizedBox(height: 14),
              GoogleSignInButton(
                isLoading: authActionState.isLoading,
                onPressed: _handleGoogleSignIn,
              ),
              const SizedBox(height: 18),
              BananiAuthLinkRow(
                prompt: 'Already registered? ',
                actionLabel: 'Log In',
                onTap: () => context.go(SignInPage.routePath),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submitSignUp() async {
    if (ref.read(authActionControllerProvider).isLoading) {
      return;
    }

    final formState = _formKey.currentState;
    if (formState == null) {
      return;
    }

    if (!formState.validate()) {
      setState(() {
        _autovalidateMode = AutovalidateMode.onUserInteraction;
      });
      await _scrollToTop();
      if (mounted) {
        context.showWorkNowSnackBar(
          'Please fix the highlighted fields to continue.',
          variant: WorkNowSnackBarVariant.warning,
        );
      }
      return;
    }

    final nameParts = PendingSignUpNameParts(
      firstName: _firstNameController.text.trim(),
      middleName: _middleNameController.text.trim(),
      lastName: _lastNameController.text.trim(),
    );

    final controller = ref.read(authActionControllerProvider.notifier);
    final success = await controller.signUpWithEmailPassword(
      email: _emailController.text.trim(),
      password: _passwordController.text.trim(),
      displayName: nameParts.fullDisplayName,
    );
    if (!mounted) {
      return;
    }
    if (success) {
      ref.read(pendingSignUpNamePartsProvider.notifier).state = nameParts;
      context.go(RoleSelectionPage.routePath);
    }
  }

  Future<void> _scrollToTop() async {
    if (!_scrollController.hasClients) {
      return;
    }
    await _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _handleGoogleSignIn() async {
    if (ref.read(signUpLegalAcceptanceProvider) == null) {
      context.go(TermsAndConditionsPage.routePath);
      return;
    }
    final controller = ref.read(authActionControllerProvider.notifier);
    final success = await controller.signInWithGoogle();
    if (!mounted) {
      return;
    }
    if (success) {
      context.go(RoleSelectionPage.routePath);
    }
  }
}
