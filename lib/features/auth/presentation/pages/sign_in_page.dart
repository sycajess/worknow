import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/worknow_banani_palette.dart';
import '../../../../shared/presentation/widgets/banani_auth_widgets.dart';
import '../../../../shared/presentation/widgets/banani_onboarding_widgets.dart';
import '../../../../work_now_landing.dart';
import '../controllers/auth_action_controller.dart';
import '../validation/auth_form_validators.dart';
import '../widgets/auth_error_banner.dart';
import '../widgets/google_sign_in_button.dart';
import 'role_selection_page.dart';
import 'terms_and_conditions_page.dart';

class SignInPage extends ConsumerStatefulWidget {
  const SignInPage({super.key});

  static const String routeName = 'sign-in';
  static const String routePath = '/auth/sign-in';

  @override
  ConsumerState<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends ConsumerState<SignInPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _rememberMe = ValueNotifier<bool>(true);
  bool _obscurePassword = true;

  @override
  void dispose() {
    _rememberMe.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _goBack() {
    if (context.canPop()) {
      context.pop();
      return;
    }
    context.go(WorkNowLandingPage.routePath);
  }

  @override
  Widget build(BuildContext context) {
    final authActionState = ref.watch(authActionControllerProvider);
    final authActionController = ref.read(authActionControllerProvider.notifier);
    final errorMessage = authActionController.errorMessage;

    return BananiAuthScaffold(
      onBack: _goBack,
      body: BananiAuthCenteredBody(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Welcome back! 👋',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: WorkNowBananiPalette.foreground,
                  fontSize: 34,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.6,
                  height: 1.05,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Sign in to resume swiping for hospitality roles or matching candidates.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: WorkNowBananiPalette.mutedForeground,
                  fontSize: 15,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 36),
              if (errorMessage != null) ...[
                AuthErrorBanner(message: errorMessage),
                const SizedBox(height: 14),
              ],
              BananiAuthField(
                label: 'Email Address',
                controller: _emailController,
                hintText: 'yourname@hospitality.com',
                keyboardType: TextInputType.emailAddress,
                validator: AuthFormValidators.email,
                prefixIcon: Icons.mail_outline_rounded,
              ),
              const SizedBox(height: 16),
              BananiAuthField(
                label: 'Password',
                controller: _passwordController,
                hintText: '••••••••••••',
                obscureText: _obscurePassword,
                validator: AuthFormValidators.password,
                prefixIcon: Icons.lock_outline_rounded,
                suffixIcon: _obscurePassword
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                onToggleObscure: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
              ),
              const SizedBox(height: 12),
              ValueListenableBuilder<bool>(
                valueListenable: _rememberMe,
                builder: (context, remember, _) => Row(
                  children: [
                    SizedBox(
                      width: 18,
                      height: 18,
                      child: Checkbox(
                        value: remember,
                        onChanged: (v) => _rememberMe.value = v ?? false,
                        activeColor: WorkNowBananiPalette.primary,
                        checkColor: Colors.white,
                        side: const BorderSide(
                          color: WorkNowBananiPalette.primary,
                        ),
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Remember me',
                      style: TextStyle(
                        color: WorkNowBananiPalette.mutedForeground,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: () {},
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text(
                    'Forgot password?',
                    style: TextStyle(
                      color: WorkNowBananiPalette.mutedForeground,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              BananiPrimaryButton(
                label: 'Sign In',
                fontSize: 15,
                loading: authActionState.isLoading,
                onPressed: _submitSignIn,
              ),
              const SizedBox(height: 14),
              const BananiAuthDivider(label: 'or sign in with'),
              const SizedBox(height: 14),
              GoogleSignInButton(
                isLoading: authActionState.isLoading,
                onPressed: _handleGoogleSignIn,
              ),
              const SizedBox(height: 18),
              BananiAuthLinkRow(
                prompt: "Don't have an account? ",
                actionLabel: 'Create Account',
                onTap: () => context.go(TermsAndConditionsPage.routePath),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submitSignIn() async {
    if (ref.read(authActionControllerProvider).isLoading) {
      return;
    }
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final controller = ref.read(authActionControllerProvider.notifier);
    final success = await controller.signInWithEmailPassword(
      email: _emailController.text.trim(),
      password: _passwordController.text.trim(),
    );
    if (success && mounted) {
      context.go(RoleSelectionPage.routePath);
    }
  }

  Future<void> _handleGoogleSignIn() async {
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
