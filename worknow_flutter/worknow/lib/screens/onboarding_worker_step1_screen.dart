import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../widgets/mobile_layout.dart';
import '../widgets/app_button.dart';
import '../widgets/input_field.dart';

class OnboardingWorkerStep1Screen extends StatelessWidget {
  const OnboardingWorkerStep1Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return MobileLayout(
      showBackButton: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Progress - step 1 of 3
            Row(
              children: [
                Expanded(child: _pBar(true, pulse: true)),
                const SizedBox(width: 6),
                Expanded(child: _pBar(false)),
                const SizedBox(width: 6),
                Expanded(child: _pBar(false)),
              ],
            ),
            const SizedBox(height: 24),

            Text('Step 1 of 3 (Details Setup)',
                style: GoogleFonts.getFont('Geist',
                    fontSize: 12, fontWeight: FontWeight.w700,
                    color: AppColors.primary, letterSpacing: 1.5)),
            const SizedBox(height: 4),
            Text("What's your legal name?",
                style: GoogleFonts.getFont('Geist',
                    fontSize: 26, fontWeight: FontWeight.w900, color: Colors.white, height: 1.0)),
            const SizedBox(height: 8),
            Text('Pre-filled from your signup information. Feel free to edit.',
                style: GoogleFonts.getFont('Geist', fontSize: 12, color: AppColors.mutedForeground)),

            const Spacer(),

            const InputField(label: 'First Name', value: 'Alex', icon: Icons.person_outline),
            const SizedBox(height: 16),
            const InputField(label: 'Middle Name (Optional)', placeholder: 'Enter middle name', icon: Icons.person_outline),
            const SizedBox(height: 16),
            const InputField(label: 'Last Name', value: 'Johnson', icon: Icons.person_outline),

            const Spacer(),

            const AppButton(label: 'Continue to Location', variant: ButtonVariant.primary, iconRight: Icons.arrow_forward),
          ],
        ),
      ),
    );
  }

  Widget _pBar(bool active, {bool pulse = false}) {
    return Container(
      height: 6,
      decoration: BoxDecoration(
        color: active ? AppColors.primary : AppColors.muted,
        borderRadius: BorderRadius.circular(3),
      ),
    );
  }
}
