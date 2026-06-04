import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../widgets/mobile_layout.dart';
import '../widgets/app_button.dart';
import '../widgets/input_field.dart';

class OnboardingEmployerStep1Screen extends StatelessWidget {
  const OnboardingEmployerStep1Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return MobileLayout(
      showBackButton: true,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Progress - 1 of 2
            Row(
              children: [
                Expanded(child: _pBar(true)),
                const SizedBox(width: 6),
                Expanded(child: _pBar(false)),
              ],
            ),
            const SizedBox(height: 24),

            Text('Step 1 of 2',
                style: GoogleFonts.getFont('Geist',
                    fontSize: 12, fontWeight: FontWeight.w700,
                    color: AppColors.primary, letterSpacing: 1.5)),
            const SizedBox(height: 4),
            Text('Company Profile',
                style: GoogleFonts.getFont('Geist',
                    fontSize: 26, fontWeight: FontWeight.w900, color: Colors.white, height: 1.0)),
            const SizedBox(height: 6),
            Text('Let candidates learn about your hospitality establishment.',
                style: GoogleFonts.getFont('Geist', fontSize: 12, color: AppColors.mutedForeground)),
            const SizedBox(height: 24),

            // Logo upload
            Text('COMPANY LOGO (OPTIONAL)',
                style: GoogleFonts.getFont('Geist',
                    fontSize: 11, fontWeight: FontWeight.w700,
                    color: AppColors.mutedForeground, letterSpacing: 0.8)),
            const SizedBox(height: 8),
            Row(
              children: [
                Container(
                  width: 56, height: 56,
                  decoration: BoxDecoration(
                    color: AppColors.input,
                    border: Border.all(color: AppColors.border),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.upload_outlined, color: AppColors.mutedForeground, size: 20),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    'Upload transparent PNG or JPG logo. Looks great on swipe cards.',
                    style: GoogleFonts.getFont('Geist',
                        fontSize: 11, color: AppColors.mutedForeground, height: 1.5),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            const InputField(
              label: 'Company Name (Required)',
              value: 'Grand Ritz Luxury Hotel',
              icon: Icons.business_outlined,
            ),
            const SizedBox(height: 14),

            const InputField(
              label: 'Location / Address (Required)',
              value: 'Mayfair, London',
              icon: Icons.location_on_outlined,
            ),
            const SizedBox(height: 14),

            // Company description
            Text('COMPANY DESCRIPTION (REQUIRED)',
                style: GoogleFonts.getFont('Geist',
                    fontSize: 11, fontWeight: FontWeight.w700,
                    color: AppColors.mutedForeground, letterSpacing: 0.8)),
            const SizedBox(height: 6),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              constraints: const BoxConstraints(minHeight: 70),
              decoration: BoxDecoration(
                color: AppColors.input,
                border: Border.all(color: AppColors.border),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'High-end luxury resort and hospitality event coordinators based in London.',
                style: GoogleFonts.getFont('Geist', fontSize: 14, color: AppColors.foreground),
              ),
            ),
            const SizedBox(height: 24),

            const AppButton(label: 'Continue to Contacts', variant: ButtonVariant.primary, iconRight: Icons.arrow_forward),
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
