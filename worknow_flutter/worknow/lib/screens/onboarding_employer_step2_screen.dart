import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../widgets/mobile_layout.dart';
import '../widgets/app_button.dart';
import '../widgets/input_field.dart';

class OnboardingEmployerStep2Screen extends StatelessWidget {
  const OnboardingEmployerStep2Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return MobileLayout(
      showBackButton: true,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Progress - both active
            Row(
              children: [
                Expanded(child: _pBar(true)),
                const SizedBox(width: 6),
                Expanded(child: _pBar(true)),
              ],
            ),
            const SizedBox(height: 24),

            Text('Step 2 of 2',
                style: GoogleFonts.getFont('Geist',
                    fontSize: 12, fontWeight: FontWeight.w700,
                    color: AppColors.primary, letterSpacing: 1.5)),
            const SizedBox(height: 4),
            Text('Contact & Verification',
                style: GoogleFonts.getFont('Geist',
                    fontSize: 26, fontWeight: FontWeight.w900, color: Colors.white, height: 1.0)),
            const SizedBox(height: 6),
            Text('Provide hiring details for scheduling matches and verifying accounts.',
                style: GoogleFonts.getFont('Geist', fontSize: 12, color: AppColors.mutedForeground)),
            const SizedBox(height: 24),

            const InputField(
              label: 'Contact Person Name (Prefilled)',
              value: 'Alex Johnson',
              icon: Icons.person_outline,
            ),
            const SizedBox(height: 16),

            const InputField(
              label: 'Contact Email (Prefilled)',
              value: 'alex.johnson@grandritz.com',
              icon: Icons.mail_outline,
            ),
            const SizedBox(height: 16),

            const InputField(
              label: 'Contact Phone Number (Required)',
              placeholder: '+44 7123 456789',
              icon: Icons.phone_outlined,
            ),
            const SizedBox(height: 20),

            // Verification docs
            Text('COMPANY DOCUMENTS (OPTIONAL)',
                style: GoogleFonts.getFont('Geist',
                    fontSize: 11, fontWeight: FontWeight.w700,
                    color: AppColors.mutedForeground, letterSpacing: 0.8)),
            const SizedBox(height: 8),

            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.input.withOpacity(0.5),
                border: Border.all(color: AppColors.border),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Icon(Icons.shield_outlined, color: AppColors.mutedForeground, size: 22),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Account Verification',
                            style: GoogleFonts.getFont('Geist',
                                fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white)),
                        Text('Business License or Liability Insurance',
                            style: GoogleFonts.getFont('Geist',
                                fontSize: 10, color: AppColors.mutedForeground)),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.10),
                      border: Border.all(color: AppColors.primary.withOpacity(0.20)),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text('Upload',
                        style: GoogleFonts.getFont('Geist',
                            fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primary)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            const AppButton(label: 'Finish Setup & Start Hiring', variant: ButtonVariant.primary, iconRight: Icons.auto_awesome),
          ],
        ),
      ),
    );
  }

  Widget _pBar(bool active) {
    return Container(
      height: 6,
      decoration: BoxDecoration(
        color: active ? AppColors.primary : AppColors.muted,
        borderRadius: BorderRadius.circular(3),
      ),
    );
  }
}
