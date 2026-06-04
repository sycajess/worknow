import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../widgets/mobile_layout.dart';

class MobileLandingSwipeScreen extends StatefulWidget {
  const MobileLandingSwipeScreen({super.key});

  @override
  State<MobileLandingSwipeScreen> createState() => _MobileLandingSwipeScreenState();
}

class _MobileLandingSwipeScreenState extends State<MobileLandingSwipeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _chevronController;

  @override
  void initState() {
    super.initState();
    _chevronController = AnimationController(vsync: this, duration: const Duration(seconds: 1))
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _chevronController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MobileLayout(
      showBackButton: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(),

            // Logo center
            Column(
              children: [
                Container(
                  width: 64, height: 64,
                  decoration: BoxDecoration(
                    gradient: AppColors.brandGradient,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white.withOpacity(0.10)),
                    boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.3), blurRadius: 20)],
                  ),
                  child: const Icon(Icons.auto_awesome, color: Colors.white, size: 32),
                ),
                const SizedBox(height: 16),
                Text('WorkNow',
                    style: GoogleFonts.getFont('Geist',
                        fontSize: 44, fontWeight: FontWeight.w900, color: Colors.white, height: 1.0)),
                const SizedBox(height: 4),
                Text('Swipe. Match. Work.',
                    style: GoogleFonts.getFont('Geist',
                        fontSize: 12, fontWeight: FontWeight.w700,
                        color: AppColors.primary, letterSpacing: 2.0)),
              ],
            ),

            // Swipe pill
            Container(
              width: 320,
              height: 72,
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                border: Border.all(color: Colors.white.withOpacity(0.20)),
                borderRadius: BorderRadius.circular(40),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Background text
                  Padding(
                    padding: const EdgeInsets.only(left: 48),
                    child: Text('Swipe to Get Started',
                        style: GoogleFonts.getFont('Geist',
                            fontSize: 12, fontWeight: FontWeight.w800,
                            color: Colors.white.withOpacity(0.4), letterSpacing: 1.5)),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Swipe handle
                      AnimatedBuilder(
                        animation: _chevronController,
                        builder: (_, __) => Opacity(
                          opacity: 0.7 + _chevronController.value * 0.3,
                          child: Container(
                            width: 60, height: 60,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF1A6FFF), AppColors.accentTeal],
                              ),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(color: AppColors.primary.withOpacity(0.3), blurRadius: 12),
                              ],
                            ),
                            child: const Icon(Icons.chevron_right, color: Colors.white, size: 28),
                          ),
                        ),
                      ),
                      // Right arrow guide
                      Padding(
                        padding: const EdgeInsets.only(right: 4),
                        child: Icon(Icons.arrow_forward,
                            size: 20, color: AppColors.accentTeal.withOpacity(0.4)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
