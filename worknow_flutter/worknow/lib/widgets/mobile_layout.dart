import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

class MobileLayout extends StatelessWidget {
  final Widget child;
  final String title;
  final bool showBackButton;
  final Widget? rightAction;

  const MobileLayout({
    super.key,
    required this.child,
    this.title = '',
    this.showBackButton = true,
    this.rightAction,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          // iOS-style status bar
          Container(
            color: AppColors.background,
            padding: const EdgeInsets.fromLTRB(24, 48, 24, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('9:41',
                    style: GoogleFonts.getFont('Geist',
                        fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white.withOpacity(0.8))),
                Row(
                  children: [
                    Icon(Icons.signal_cellular_alt, size: 12, color: Colors.white.withOpacity(0.8)),
                    const SizedBox(width: 4),
                    Text('5G',
                        style: GoogleFonts.getFont('Geist',
                            fontSize: 10, fontWeight: FontWeight.w600, color: Colors.white.withOpacity(0.8))),
                    const SizedBox(width: 4),
                    Icon(Icons.battery_full, size: 14, color: AppColors.primary),
                  ],
                ),
              ],
            ),
          ),

          // Screen header (only if title set)
          if (title.isNotEmpty)
            Container(
              decoration: BoxDecoration(
                color: AppColors.background,
                border: Border(bottom: BorderSide(color: AppColors.border)),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  if (showBackButton)
                    GestureDetector(
                      onTap: () => Navigator.maybePop(context),
                      child: Icon(Icons.chevron_left, size: 24, color: AppColors.mutedForeground),
                    )
                  else
                    const SizedBox(width: 32),
                  Expanded(
                    child: Text(title,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.getFont('Geist',
                            fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
                  ),
                  rightAction ?? const SizedBox(width: 32),
                ],
              ),
            ),

          // Back button row (when no title but back button needed)
          if (title.isEmpty && showBackButton)
            Container(
              color: AppColors.background,
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 0),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.maybePop(context),
                    icon: Icon(Icons.chevron_left, size: 24, color: AppColors.mutedForeground),
                  ),
                ],
              ),
            ),

          // Main content
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [AppColors.background, AppColors.carbonCard],
                ),
              ),
              child: child,
            ),
          ),

          // Bottom home indicator
          Container(
            color: AppColors.carbonCard,
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Center(
              child: Container(
                width: 128,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.mutedForeground.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
