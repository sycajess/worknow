import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../widgets/mobile_layout.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _bounceController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(vsync: this, duration: const Duration(seconds: 1))..repeat(reverse: true);
    _bounceController = AnimationController(vsync: this, duration: const Duration(milliseconds: 600))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _bounceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MobileLayout(
      showBackButton: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 48),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(),

            // Brand center
            Column(
              children: [
                // Logo with pulse
                AnimatedBuilder(
                  animation: _pulseController,
                  builder: (_, child) => Stack(
                    alignment: Alignment.center,
                    children: [
                      // Outer glow
                      Container(
                        width: 100 * (1 + _pulseController.value * 0.25),
                        height: 100 * (1 + _pulseController.value * 0.25),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.3 * (1 - _pulseController.value * 0.3)),
                          borderRadius: BorderRadius.circular(28),
                        ),
                      ),
                      // Teal glow
                      Container(
                        width: 90 * (1 + _pulseController.value * 0.15),
                        height: 90 * (1 + _pulseController.value * 0.15),
                        decoration: BoxDecoration(
                          color: AppColors.accentTeal.withOpacity(0.2 * (1 - _pulseController.value * 0.2)),
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                      // Logo container
                      Container(
                        width: 80, height: 80,
                        decoration: BoxDecoration(
                          gradient: AppColors.brandGradient,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: Colors.white.withOpacity(0.2)),
                          boxShadow: [
                            BoxShadow(color: AppColors.primary.withOpacity(0.4), blurRadius: 24, spreadRadius: 4),
                          ],
                        ),
                        child: const Icon(Icons.auto_awesome, color: Colors.white, size: 40),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Text('WorkNow',
                    style: GoogleFonts.getFont('Geist',
                        fontSize: 44, fontWeight: FontWeight.w900, color: Colors.white, height: 1.0)),
                const SizedBox(height: 8),
                Text('Swipe • Match • Work',
                    style: GoogleFonts.getFont('Geist',
                        fontSize: 12, fontWeight: FontWeight.w800,
                        color: AppColors.accentTeal, letterSpacing: 2.0)),
              ],
            ),

            // Loading dots
            Column(
              children: [
                AnimatedBuilder(
                  animation: _bounceController,
                  builder: (_, __) => Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _bounceDot(AppColors.primary, 0),
                      const SizedBox(width: 6),
                      _bounceDot(AppColors.accentTeal, 0.3),
                      const SizedBox(width: 6),
                      _bounceDot(AppColors.primary, 0.6),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text('Initializing secure connection...',
                    style: GoogleFonts.getFont('Geist',
                        fontSize: 12, fontWeight: FontWeight.w600,
                        color: AppColors.mutedForeground, letterSpacing: 1.0)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _bounceDot(Color color, double delay) {
    final offset = ((_bounceController.value + delay) % 1.0);
    final dy = offset < 0.5 ? -offset * 2 : (offset - 1) * 2;
    return Transform.translate(
      offset: Offset(0, dy * 8),
      child: Container(
        width: 10, height: 10,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
    );
  }
}
