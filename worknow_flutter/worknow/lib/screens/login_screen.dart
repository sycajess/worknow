import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../widgets/mobile_layout.dart';
import '../widgets/app_button.dart';
import '../widgets/input_field.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MobileLayout(
      showBackButton: true,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            Text('Welcome Back',
                style: GoogleFonts.getFont('Geist',
                    fontSize: 30, fontWeight: FontWeight.w900, color: Colors.white, height: 1.0)),
            const SizedBox(height: 6),
            Text('Sign in to resume swiping for hospitality roles or matching candidates.',
                style: GoogleFonts.getFont('Geist', fontSize: 12, color: AppColors.mutedForeground)),
            const SizedBox(height: 24),

            // Email
            const InputField(label: 'Email Address', placeholder: 'yourname@hospitality.com', icon: Icons.mail_outline),
            const SizedBox(height: 16),

            // Password
            const InputField(label: 'Password', placeholder: '••••••••••••', icon: Icons.lock_outline, rightIcon: Icons.visibility_outlined),
            const SizedBox(height: 12),

            // Remember me & forgot password
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: 16, height: 16,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.10),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: AppColors.primary),
                      ),
                      child: Icon(Icons.check, size: 10, color: AppColors.primary),
                    ),
                    const SizedBox(width: 8),
                    Text('Remember me',
                        style: GoogleFonts.getFont('Geist',
                            fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.mutedForeground)),
                  ],
                ),
                Text('Forgot password?',
                    style: GoogleFonts.getFont('Geist',
                        fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.mutedForeground)),
              ],
            ),
            const SizedBox(height: 24),

            const AppButton(label: 'Sign In', variant: ButtonVariant.primary),
            const SizedBox(height: 12),

            // Divider
            _divider('or sign in with'),
            const SizedBox(height: 12),

            // Google
            _googleBtn(),
            const SizedBox(height: 20),

            // Sign up link
            Center(
              child: RichText(
                text: TextSpan(
                  style: GoogleFonts.getFont('Geist', fontSize: 12, color: AppColors.mutedForeground),
                  children: [
                    const TextSpan(text: "Don't have an account? "),
                    TextSpan(
                      text: 'Create Account',
                      style: GoogleFonts.getFont('Geist',
                          fontSize: 12, fontWeight: FontWeight.w700,
                          color: AppColors.primary, decoration: TextDecoration.underline),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _divider(String text) {
    return Row(
      children: [
        Expanded(child: Container(height: 1, color: AppColors.border)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(text.toUpperCase(),
              style: GoogleFonts.getFont('Geist',
                  fontSize: 10, fontWeight: FontWeight.w700,
                  color: AppColors.mutedForeground, letterSpacing: 1.0)),
        ),
        Expanded(child: Container(height: 1, color: AppColors.border)),
      ],
    );
  }

  Widget _googleBtn() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.input,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.language, size: 16, color: Colors.red.shade400),
          const SizedBox(width: 10),
          Text('Continue with Google',
              style: GoogleFonts.getFont('Geist',
                  fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white)),
        ],
      ),
    );
  }
}
