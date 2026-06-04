import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../widgets/mobile_layout.dart';
import '../widgets/app_button.dart';
import '../widgets/input_field.dart';

class OnboardingWorkerStep2Screen extends StatelessWidget {
  const OnboardingWorkerStep2Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return MobileLayout(
      showBackButton: true,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Progress - step 2 of 3
            Row(
              children: [
                Expanded(child: _pBar(true)),
                const SizedBox(width: 6),
                Expanded(child: _pBar(true)),
                const SizedBox(width: 6),
                Expanded(child: _pBar(false)),
              ],
            ),
            const SizedBox(height: 24),

            Text('Step 2 of 3 (Location & Shifts)',
                style: GoogleFonts.getFont('Geist',
                    fontSize: 12, fontWeight: FontWeight.w700,
                    color: AppColors.primary, letterSpacing: 1.5)),
            const SizedBox(height: 4),
            Text('Location & Availability',
                style: GoogleFonts.getFont('Geist',
                    fontSize: 26, fontWeight: FontWeight.w900, color: Colors.white, height: 1.0)),
            const SizedBox(height: 8),
            Text('We use this to surface nearby opportunities instantly.',
                style: GoogleFonts.getFont('Geist', fontSize: 12, color: AppColors.mutedForeground)),
            const SizedBox(height: 32),

            // Location
            const InputField(
              label: 'Your Location',
              placeholder: 'Enter address, city or postcode',
              value: 'Soho, London',
              icon: Icons.location_on_outlined,
            ),
            const SizedBox(height: 8),
            // Detect location button
            Container(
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
                  Icon(Icons.navigation_outlined, size: 14, color: AppColors.accentTeal),
                  const SizedBox(width: 8),
                  Text('Detect My Current Location',
                      style: GoogleFonts.getFont('Geist',
                          fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.accentTeal)),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Availability
            Text('AVAILABLE CONTRACT TYPES (SELECT MULTIPLE)',
                style: GoogleFonts.getFont('Geist',
                    fontSize: 11, fontWeight: FontWeight.w700,
                    color: AppColors.mutedForeground, letterSpacing: 0.8)),
            const SizedBox(height: 8),

            _availRow('Full Time', false),
            const SizedBox(height: 10),
            _availRow('Part Time', true),
            const SizedBox(height: 10),
            _availRow('Casual / Shift', true),
            const SizedBox(height: 32),

            const AppButton(label: 'Continue to Skills', variant: ButtonVariant.primary, iconRight: Icons.arrow_forward),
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

  Widget _availRow(String label, bool selected) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: selected ? AppColors.primary.withOpacity(0.10) : AppColors.input,
        border: Border.all(
          color: selected ? AppColors.primary : AppColors.border,
          width: selected ? 2 : 1,
        ),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: GoogleFonts.getFont('Geist',
                  fontSize: 14, fontWeight: FontWeight.w700,
                  color: selected ? AppColors.primary : Colors.white)),
          Container(
            width: 20, height: 20,
            decoration: BoxDecoration(
              color: selected ? AppColors.primary : Colors.transparent,
              borderRadius: BorderRadius.circular(4),
              border: selected ? null : Border.all(color: AppColors.mutedForeground),
            ),
            child: selected
                ? const Icon(Icons.check, size: 12, color: Colors.white)
                : null,
          ),
        ],
      ),
    );
  }
}
