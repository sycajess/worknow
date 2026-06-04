import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../widgets/mobile_layout.dart';
import '../widgets/app_button.dart';
import '../widgets/input_field.dart';

class SignUpScreen extends StatelessWidget {
  const SignUpScreen({super.key});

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
            Text('Get Started',
                style: GoogleFonts.getFont('Geist',
                    fontSize: 12, fontWeight: FontWeight.w700,
                    color: AppColors.accentTeal, letterSpacing: 1.5)),
            const SizedBox(height: 4),
            Text('Create Your Profile',
                style: GoogleFonts.getFont('Geist',
                    fontSize: 26, fontWeight: FontWeight.w900, color: Colors.white, height: 1.0)),
            const SizedBox(height: 4),
            Text('Join the fastest matching hospitality platform today.',
                style: GoogleFonts.getFont('Geist', fontSize: 12, color: AppColors.mutedForeground)),
            const SizedBox(height: 20),

            // First + Middle name row
            Row(
              children: const [
                Expanded(child: InputField(label: 'First Name', placeholder: 'Alex', icon: Icons.person_outline)),
                SizedBox(width: 12),
                Expanded(child: InputField(label: 'Middle Name (Optional)', placeholder: 'Lee', icon: Icons.person_outline)),
              ],
            ),
            const SizedBox(height: 14),

            const InputField(label: 'Last Name', placeholder: 'Johnson', icon: Icons.person_outline),
            const SizedBox(height: 14),

            const InputField(label: 'Email address', placeholder: 'alex@example.com', icon: Icons.mail_outline),
            const SizedBox(height: 14),

            const InputField(label: 'Password', placeholder: 'Min 8 characters', icon: Icons.lock_outline, rightIcon: Icons.visibility_outlined),
            const SizedBox(height: 14),

            // Terms checkbox
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.input.withOpacity(0.3),
                border: Border.all(color: AppColors.border.withOpacity(0.4)),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 16, height: 16,
                    margin: const EdgeInsets.only(top: 2),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.10),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: AppColors.primary),
                    ),
                    child: Icon(Icons.check, size: 10, color: AppColors.primary),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'I agree to the WorkNow terms of service, cookies policies, and mandatory pay transparent disclosures.',
                      style: GoogleFonts.getFont('Geist', fontSize: 10, color: AppColors.mutedForeground, height: 1.5),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            const AppButton(label: 'Create Account', variant: ButtonVariant.primary, iconRight: Icons.arrow_forward),
            const SizedBox(height: 12),

            _divider('or register with'),
            const SizedBox(height: 12),

            _googleBtn(),
            const SizedBox(height: 20),

            Center(
              child: RichText(
                text: TextSpan(
                  style: GoogleFonts.getFont('Geist', fontSize: 12, color: AppColors.mutedForeground),
                  children: [
                    const TextSpan(text: 'Already registered? '),
                    TextSpan(
                      text: 'Log In',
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
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.input,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.language, size: 14, color: Colors.red.shade400),
          const SizedBox(width: 8),
          Text('Sign Up with Google',
              style: GoogleFonts.getFont('Geist',
                  fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white)),
        ],
      ),
    );
  }
}
