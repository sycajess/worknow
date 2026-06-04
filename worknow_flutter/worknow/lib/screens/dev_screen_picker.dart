import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

class DevScreenPicker extends StatelessWidget {
  const DevScreenPicker({super.key});

  static const _screens = [
    ('Splash Screen', '/splash'),
    ('Mobile Landing – Swipe', '/landing-swipe'),
    ('Mobile Landing – Unfolded', '/landing-unfold'),
    ('Sign In', '/login'),
    ('Sign Up', '/signup'),
    ('Role Selection', '/role-selection'),
    ('Worker Onboarding: Welcome Choice', '/onboarding/start'),
    ('Worker Onboarding: CV Extracted', '/onboarding/cv'),
    ('Worker Manual Step 1 (Name)', '/onboarding/step1'),
    ('Worker Manual Step 2 (Location)', '/onboarding/step2'),
    ('Worker Manual Step 3 (Skills)', '/onboarding/step3'),
    ('Employer Onboarding Step 1', '/onboarding/employer/step1'),
    ('Employer Onboarding Step 2', '/onboarding/employer/step2'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.carbonCard,
        title: Row(
          children: [
            Container(
              width: 28, height: 28,
              decoration: BoxDecoration(
                gradient: AppColors.brandGradient,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.auto_awesome, color: Colors.white, size: 14),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('WorkNow',
                    style: GoogleFonts.getFont('Geist',
                        fontSize: 16, fontWeight: FontWeight.w900, color: Colors.white)),
                Text('Screen Navigator',
                    style: GoogleFonts.getFont('Geist',
                        fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.mutedForeground)),
              ],
            ),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.border),
        ),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _screens.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, i) {
          final (name, route) = _screens[i];
          return GestureDetector(
            onTap: () => Navigator.pushNamed(context, route),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: AppColors.carbonCard,
                border: Border.all(color: AppColors.border),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name,
                            style: GoogleFonts.getFont('Geist',
                                fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white)),
                        Text(route,
                            style: GoogleFonts.getFont('Geist',
                                fontSize: 11, color: AppColors.mutedForeground)),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right, color: AppColors.mutedForeground, size: 20),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
