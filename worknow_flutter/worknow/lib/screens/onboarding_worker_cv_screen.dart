import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../widgets/mobile_layout.dart';
import '../widgets/app_button.dart';
import '../widgets/input_field.dart';

class OnboardingWorkerCVScreen extends StatelessWidget {
  const OnboardingWorkerCVScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MobileLayout(
      showBackButton: true,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Progress bar 90%
            Row(
              children: [
                Expanded(
                  flex: 9,
                  child: Container(
                    height: 6,
                    decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(3)),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  flex: 1,
                  child: Container(
                    height: 6,
                    decoration: BoxDecoration(color: AppColors.muted, borderRadius: BorderRadius.circular(3)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // CV card
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primary.withOpacity(0.10), AppColors.accentTeal.withOpacity(0.10)],
                ),
                border: Border.all(color: AppColors.primary.withOpacity(0.20)),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Container(
                    width: 32, height: 32,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.20),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Icon(Icons.description_outlined, color: AppColors.primary, size: 16),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Alex_Johnson_Resume.pdf',
                            style: GoogleFonts.getFont('Geist',
                                fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white),
                            overflow: TextOverflow.ellipsis),
                        Text('Auto-parsed 6 fields successfully',
                            style: GoogleFonts.getFont('Geist',
                                fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.accentTeal)),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      border: Border.all(color: Colors.white.withOpacity(0.05)),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.refresh, size: 10, color: AppColors.primary),
                        const SizedBox(width: 4),
                        Text('Change',
                            style: GoogleFonts.getFont('Geist',
                                fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primary)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            Text('Review Extracted Details',
                style: GoogleFonts.getFont('Geist',
                    fontSize: 18, fontWeight: FontWeight.w900, color: Colors.white, height: 1.0)),
            const SizedBox(height: 4),
            Text('Verify or edit the extracted details from your resume below.',
                style: GoogleFonts.getFont('Geist', fontSize: 11, color: AppColors.mutedForeground)),
            const SizedBox(height: 16),

            // First + Middle name
            Row(
              children: const [
                Expanded(child: InputField(label: 'First Name', value: 'Alex', icon: Icons.person_outline)),
                SizedBox(width: 12),
                Expanded(child: InputField(label: 'Middle Name (Optional)', placeholder: 'Enter middle name', icon: Icons.person_outline)),
              ],
            ),
            const SizedBox(height: 14),

            const InputField(label: 'Last Name', value: 'Johnson', icon: Icons.person_outline),
            const SizedBox(height: 14),

            const InputField(label: 'Location', value: 'Soho, London', icon: Icons.location_on_outlined),
            const SizedBox(height: 14),

            // Availability
            Text('AVAILABILITY',
                style: GoogleFonts.getFont('Geist',
                    fontSize: 11, fontWeight: FontWeight.w700,
                    color: AppColors.mutedForeground, letterSpacing: 0.8)),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(child: _availBtn('Full Time', false)),
                const SizedBox(width: 8),
                Expanded(child: _availBtn('Part Time', true)),
                const SizedBox(width: 8),
                Expanded(child: _availBtn('Casual', true)),
              ],
            ),
            const SizedBox(height: 14),

            // Skills
            Text('HOSPITALITY SKILLS',
                style: GoogleFonts.getFont('Geist',
                    fontSize: 11, fontWeight: FontWeight.w700,
                    color: AppColors.mutedForeground, letterSpacing: 0.8)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: ['Barista', 'Mixology', 'Event Host'].map((s) => _skillChip(s)).toList(),
            ),
            const SizedBox(height: 14),

            const InputField(
              label: 'Matching Preferences',
              value: 'Cocktail Bars & Boutique Hotels',
              icon: Icons.tune_outlined,
              rightIcon: Icons.chevron_right,
            ),
            const SizedBox(height: 24),

            const AppButton(label: 'Confirm Profile & Start Swiping', variant: ButtonVariant.primary, iconRight: Icons.auto_awesome),
          ],
        ),
      ),
    );
  }

  Widget _availBtn(String label, bool selected) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: selected ? AppColors.primary.withOpacity(0.20) : AppColors.input,
        border: Border.all(color: selected ? AppColors.primary : AppColors.border),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Center(
        child: Text(label,
            style: GoogleFonts.getFont('Geist',
                fontSize: 12, fontWeight: FontWeight.w700,
                color: selected ? AppColors.primary : AppColors.mutedForeground)),
      ),
    );
  }

  Widget _skillChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(8)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label,
              style: GoogleFonts.getFont('Geist',
                  fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white)),
          const SizedBox(width: 4),
          const Icon(Icons.close, size: 10, color: Colors.white),
        ],
      ),
    );
  }
}
