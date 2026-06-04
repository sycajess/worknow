import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../widgets/mobile_layout.dart';
import '../widgets/swipe_card.dart';

class MobileLandingUnfoldScreen extends StatelessWidget {
  const MobileLandingUnfoldScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MobileLayout(
      showBackButton: false,
      child: Stack(
        children: [
          // Wave background top portion
          Positioned(
            top: 0, left: 0, right: 0,
            height: MediaQuery.of(context).size.height * 0.35,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.primary.withOpacity(0.15),
                    AppColors.accentTeal.withOpacity(0.10),
                  ],
                ),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Top logo
                Column(
                  children: [
                    Container(
                      width: 36, height: 36,
                      decoration: BoxDecoration(
                        gradient: AppColors.brandGradient,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.white.withOpacity(0.10)),
                        boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.2), blurRadius: 12)],
                      ),
                      child: const Icon(Icons.auto_awesome, color: Colors.white, size: 18),
                    ),
                    const SizedBox(height: 4),
                    Text('WorkNow',
                        style: GoogleFonts.getFont('Geist',
                            fontSize: 18, fontWeight: FontWeight.w900, color: Colors.white, height: 1.0)),
                    const SizedBox(height: 2),
                    Text('Swipe • Match • Work',
                        style: GoogleFonts.getFont('Geist',
                            fontSize: 10, fontWeight: FontWeight.w800,
                            color: AppColors.accentTeal, letterSpacing: 2.0)),
                  ],
                ),

                // Card area
                Expanded(
                  child: Center(
                    child: SizedBox(
                      width: 260,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          // Glow behind card
                          Positioned.fill(
                            child: Container(
                              margin: const EdgeInsets.all(-8),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    AppColors.primary.withOpacity(0.2),
                                    AppColors.accentTeal.withOpacity(0.2),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(32),
                              ),
                            ),
                          ),
                          // Card scaled
                          Transform.scale(
                            scale: 0.88,
                            child: const SwipeCard(),
                          ),
                          // Action buttons
                          Positioned(
                            bottom: -12,
                            left: 0, right: 0,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                _actionBtn(Icons.close, Colors.red.shade400, 36),
                                const SizedBox(width: 14),
                                _heartBtn(),
                                const SizedBox(width: 14),
                                _actionBtn(Icons.star, AppColors.accentTeal, 36),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Bottom CTA
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Column(
                    children: [
                      Text('Welcome!',
                          style: GoogleFonts.getFont('Geist',
                              fontSize: 14, fontWeight: FontWeight.w800, color: Colors.white)),
                      const SizedBox(height: 4),
                      Text('Connecting hospitality talent with opportunity.',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.getFont('Geist',
                              fontSize: 10, color: AppColors.mutedForeground)),
                      const SizedBox(height: 12),
                      // Create Account pill
                      Container(
                        width: double.infinity,
                        height: 50,
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          borderRadius: BorderRadius.circular(30),
                          boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.25), blurRadius: 12)],
                        ),
                        child: Center(
                          child: Text('Create Account',
                              style: GoogleFonts.getFont('Geist',
                                  fontSize: 12, fontWeight: FontWeight.w800,
                                  color: Colors.white, letterSpacing: 1.5)),
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Login pill
                      Container(
                        width: double.infinity,
                        height: 46,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(color: AppColors.primary, width: 2),
                        ),
                        child: Center(
                          child: Text('Login',
                              style: GoogleFonts.getFont('Geist',
                                  fontSize: 12, fontWeight: FontWeight.w800,
                                  color: AppColors.primary, letterSpacing: 1.5)),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text('By signing in you agree with our Terms of Service',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.getFont('Geist',
                              fontSize: 9, color: AppColors.mutedForeground)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionBtn(IconData icon, Color color, double size) {
    return Container(
      width: size, height: size,
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.9),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withOpacity(0.10)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.4), blurRadius: 8)],
      ),
      child: Icon(icon, size: 14, color: color),
    );
  }

  Widget _heartBtn() {
    return Container(
      width: 44, height: 44,
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withOpacity(0.10)),
        boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.4), blurRadius: 12)],
      ),
      child: const Icon(Icons.favorite, size: 18, color: Colors.white),
    );
  }
}
