import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../controllers/auth_action_controller.dart';
import '../validation/auth_form_validators.dart';
import '../widgets/auth_error_banner.dart';
import '../widgets/auth_header.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/google_sign_in_button.dart';
import 'role_selection_page.dart';
import 'sign_in_page.dart';

class SignUpPage extends ConsumerStatefulWidget {
  const SignUpPage({super.key});

  static const String routeName = 'sign-up';
  static const String routePath = '/auth/sign-up';

  @override
  ConsumerState<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends ConsumerState<SignUpPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authActionState = ref.watch(authActionControllerProvider);
    final authActionController = ref.read(authActionControllerProvider.notifier);
    final errorMessage = authActionController.errorMessage;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AuthHeader(
                    title: 'Create your account',
                    subtitle: 'Start matching with jobs and candidates faster.',
                  ),
                  const SizedBox(height: 24),
                  if (errorMessage != null) ...[
                    AuthErrorBanner(message: errorMessage),
                    const SizedBox(height: 16),
                  ],
                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        AuthTextField(
                          controller: _emailController,
                          label: 'Email',
                          hintText: 'you@example.com',
                          keyboardType: TextInputType.emailAddress,
                          validator: AuthFormValidators.email,
                        ),
                        const SizedBox(height: 12),
                        AuthTextField(
                          controller: _passwordController,
                          label: 'Password',
                          obscureText: true,
                          validator: AuthFormValidators.password,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: authActionState.isLoading ? null : _submitSignUp,
                      child: authActionState.isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Create account'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  GoogleSignInButton(
                    isLoading: authActionState.isLoading,
                    onPressed: _handleGoogleSignIn,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('Already have an account? '),
                      TextButton(
                        onPressed: () => context.go(SignInPage.routePath),
                        child: const Text('Sign in'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _submitSignUp() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final authActionController = ref.read(authActionControllerProvider.notifier);
    final success = await authActionController.signUpWithEmailPassword(
      email: _emailController.text.trim(),
      password: _passwordController.text.trim(),
    );

    if (success && mounted) {
      context.go(RoleSelectionPage.routePath);
    }
  }

  Future<void> _handleGoogleSignIn() async {
    final authActionController = ref.read(authActionControllerProvider.notifier);
    final success = await authActionController.signInWithGoogle();
    if (!mounted) {
      return;
    }
    if (success) {
      context.go(RoleSelectionPage.routePath);
    }
  }
}
