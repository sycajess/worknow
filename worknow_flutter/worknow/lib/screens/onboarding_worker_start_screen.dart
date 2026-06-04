import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../widgets/mobile_layout.dart';
import '../widgets/app_button.dart';

class OnboardingWorkerStartScreen extends StatelessWidget {
  const OnboardingWorkerStartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MobileLayout(
      showBackButton: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Progress bar ~15%
            Row(
              children: [
                Container(
                  width: MediaQuery.of(context).size.width * 0.12,
                  height: 6,
                  decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(3)),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Container(
                    height: 6,
                    decoration: BoxDecoration(color: AppColors.muted, borderRadius: BorderRadius.circular(3)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            Text('Step 3 of 3',
                style: GoogleFonts.getFont('Geist',
                    fontSize: 12, fontWeight: FontWeight.w700,
                    color: AppColors.primary, letterSpacing: 1.5)),
            const SizedBox(height: 4),
            Text('How would you like to set up?',
                style: GoogleFonts.getFont('Geist',
                    fontSize: 26, fontWeight: FontWeight.w900, color: Colors.white, height: 1.0)),
            const SizedBox(height: 8),
            Text('Choose a path to configure your swipe-ready hospitality card.',
                style: GoogleFonts.getFont('Geist', fontSize: 12, color: AppColors.mutedForeground, height: 1.4)),

            const Spacer(),

            // Upload CV card (selected)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.carbonCard, AppColors.primary.withOpacity(0.10)],
                ),
                border: Border.all(color: AppColors.primary, width: 2),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Stack(
                children: [
                  Positioned(
                    top: 0, right: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text('Recommended',
                          style: GoogleFonts.getFont('Geist',
                              fontSize: 9, fontWeight: FontWeight.w700, color: Colors.white)),
                    ),
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 48, height: 48,
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.20),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(Icons.description_outlined, color: AppColors.primary, size: 24),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Upload CV / Resume',
                                style: GoogleFonts.getFont('Geist',
                                    fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white)),
                            const SizedBox(height: 6),
                            Text(
                              'Upload your PDF, DOCX, or TXT file. We will automatically extract and pre-fill your location, availability, and skills instantly.',
                              style: GoogleFonts.getFont('Geist',
                                  fontSize: 12, color: AppColors.mutedForeground, height: 1.5),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Manual fill card
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.carbonCard, AppColors.background],
                ),
                border: Border.all(color: AppColors.border),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 48, height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.muted,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.edit_outlined, color: AppColors.mutedForeground, size: 24),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Fill Details Manually',
                            style: GoogleFonts.getFont('Geist',
                                fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white)),
                        const SizedBox(height: 6),
                        Text(
                          'Enter your details step-by-step through our modern guides. It takes less than 3 minutes to start.',
                          style: GoogleFonts.getFont('Geist',
                              fontSize: 12, color: AppColors.mutedForeground, height: 1.5),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const Spacer(),

            const AppButton(label: 'Continue', variant: ButtonVariant.primary, iconRight: Icons.arrow_forward),
            const SizedBox(height: 8),
            Center(
              child: Text('All information can be edited before your card goes live.',
                  style: GoogleFonts.getFont('Geist', fontSize: 10, color: AppColors.mutedForeground)),
            ),
          ],
        ),
      ),
    );
  }
}
