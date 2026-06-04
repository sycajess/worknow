import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../widgets/mobile_layout.dart';
import '../widgets/app_button.dart';
import '../widgets/input_field.dart';

class OnboardingWorkerStep3Screen extends StatelessWidget {
  const OnboardingWorkerStep3Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return MobileLayout(
      showBackButton: true,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Progress - all 3 active
            Row(
              children: [
                Expanded(child: _pBar(true)),
                const SizedBox(width: 6),
                Expanded(child: _pBar(true)),
                const SizedBox(width: 6),
                Expanded(child: _pBar(true)),
              ],
            ),
            const SizedBox(height: 24),

            Text('Step 3 of 3 (Skills & Preferences)',
                style: GoogleFonts.getFont('Geist',
                    fontSize: 12, fontWeight: FontWeight.w700,
                    color: AppColors.primary, letterSpacing: 1.5)),
            const SizedBox(height: 4),
            Text('Hospitality Skills',
                style: GoogleFonts.getFont('Geist',
                    fontSize: 26, fontWeight: FontWeight.w900, color: Colors.white, height: 1.0)),
            const SizedBox(height: 8),
            Text('Choose matching roles. Add your own custom skills below if not listed.',
                style: GoogleFonts.getFont('Geist', fontSize: 12, color: AppColors.mutedForeground)),
            const SizedBox(height: 24),

            // Skills label
            Text('SELECT HOSPITALITY SPECIALTIES',
                style: GoogleFonts.getFont('Geist',
                    fontSize: 11, fontWeight: FontWeight.w700,
                    color: AppColors.mutedForeground, letterSpacing: 0.8)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _skillChip('Mixology', true),
                _skillChip('Barista', true),
                _skillChip('Event Hostess', false),
                _skillChip('Fine Dining Waiter', false),
                _skillChip('Kitchen Prep', false),
              ],
            ),
            const SizedBox(height: 20),

            const InputField(
              label: 'Add Your Own Custom Skill',
              placeholder: 'e.g. Sommelier Certificate',
              icon: Icons.add,
            ),
            const SizedBox(height: 20),

            // Matching preferences slider section
            Text('MATCHING PREFERENCES (MAX DISTANCE & RATES)',
                style: GoogleFonts.getFont('Geist',
                    fontSize: 11, fontWeight: FontWeight.w700,
                    color: AppColors.mutedForeground, letterSpacing: 0.8)),
            const SizedBox(height: 8),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.input.withOpacity(0.6),
                border: Border.all(color: AppColors.border),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  // Hourly pay
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Minimum Hourly Pay',
                          style: GoogleFonts.getFont('Geist', fontSize: 12, color: Colors.white)),
                      Text('\$25/hr',
                          style: GoogleFonts.getFont('Geist',
                              fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.accentTeal)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _sliderTrack(0.75),
                  const SizedBox(height: 16),

                  // Distance
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Maximum Distance',
                          style: GoogleFonts.getFont('Geist', fontSize: 12, color: Colors.white)),
                      Text('5 miles',
                          style: GoogleFonts.getFont('Geist',
                              fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.accentTeal)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _sliderTrack(0.5),
                ],
              ),
            ),
            const SizedBox(height: 24),

            const AppButton(label: 'Finish & Start Swiping', variant: ButtonVariant.primary, iconRight: Icons.auto_awesome),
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

  Widget _skillChip(String label, bool selected) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: selected ? AppColors.primary : AppColors.input,
        border: selected ? null : Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label,
              style: GoogleFonts.getFont('Geist',
                  fontSize: 12, fontWeight: FontWeight.w700,
                  color: Colors.white)),
          if (selected) ...[
            const SizedBox(width: 6),
            const Icon(Icons.check, size: 12, color: Colors.white),
          ],
        ],
      ),
    );
  }

  Widget _sliderTrack(double fraction) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final total = constraints.maxWidth;
        final filled = total * fraction;
        return SizedBox(
          height: 16,
          child: Stack(
            alignment: Alignment.centerLeft,
            children: [
              // Track bg
              Container(
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              // Filled
              Container(
                width: filled,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              // Thumb
              Positioned(
                left: filled - 8,
                child: Container(
                  width: 16, height: 16,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 4)],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
