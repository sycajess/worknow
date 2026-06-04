import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../widgets/mobile_layout.dart';
import '../widgets/app_button.dart';

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MobileLayout(
      showBackButton: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Progress bar - 1 of 4
            Row(
              children: [
                Expanded(child: _progressBar(true)),
                const SizedBox(width: 6),
                Expanded(child: _progressBar(false)),
                const SizedBox(width: 6),
                Expanded(child: _progressBar(false)),
                const SizedBox(width: 6),
                Expanded(child: _progressBar(false)),
              ],
            ),
            const SizedBox(height: 24),

            Text("Let's get you set up",
                style: GoogleFonts.getFont('Geist',
                    fontSize: 12, fontWeight: FontWeight.w700,
                    color: AppColors.primary, letterSpacing: 1.5)),
            const SizedBox(height: 4),
            Text('What are you here for?',
                style: GoogleFonts.getFont('Geist',
                    fontSize: 26, fontWeight: FontWeight.w900, color: Colors.white, height: 1.0)),
            const SizedBox(height: 8),
            Text('Connecting hospitality talent with opportunity — select your path.',
                style: GoogleFonts.getFont('Geist',
                    fontSize: 12, color: AppColors.mutedForeground, height: 1.5)),

            const SizedBox(height: 32),

            // Worker card (selected)
            Container(
              padding: const EdgeInsets.all(20),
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
                  // Badge
                  Positioned(
                    top: 0, right: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text('TALENT',
                          style: GoogleFonts.getFont('Geist',
                              fontSize: 9, fontWeight: FontWeight.w700, color: Colors.white, letterSpacing: 0.8)),
                    ),
                  ),
                  Row(
                    children: [
                      Container(
                        width: 40, height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.20),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(Icons.auto_awesome, color: AppColors.primary, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Job Seeker / Worker',
                                style: GoogleFonts.getFont('Geist',
                                    fontSize: 14, fontWeight: FontWeight.w800, color: Colors.white)),
                            const SizedBox(height: 6),
                            Text('Discover hospitality jobs that match your skills',
                                style: GoogleFonts.getFont('Geist',
                                    fontSize: 12, color: AppColors.mutedForeground, height: 1.4)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Employer card (unselected)
            Container(
              padding: const EdgeInsets.all(20),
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
                children: [
                  Container(
                    width: 40, height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.muted,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Icons.business, color: AppColors.mutedForeground, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Employer',
                            style: GoogleFonts.getFont('Geist',
                                fontSize: 14, fontWeight: FontWeight.w800, color: Colors.white)),
                        const SizedBox(height: 6),
                        Text('Find and hire trusted hospitality professionals',
                            style: GoogleFonts.getFont('Geist',
                                fontSize: 12, color: AppColors.mutedForeground, height: 1.4)),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const Spacer(),

            const AppButton(label: 'Next Step', variant: ButtonVariant.primary, iconRight: Icons.arrow_forward),
            const SizedBox(height: 8),
            Center(
              child: Text('You can change this profile mode at any time.',
                  style: GoogleFonts.getFont('Geist', fontSize: 10, color: AppColors.mutedForeground)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _progressBar(bool active) {
    return Container(
      height: 6,
      decoration: BoxDecoration(
        color: active ? AppColors.primary : AppColors.muted,
        borderRadius: BorderRadius.circular(3),
      ),
    );
  }
}
