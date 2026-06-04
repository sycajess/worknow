import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

class SwipeCard extends StatelessWidget {
  final String type;
  final String name;
  final String role;
  final String pay;
  final String distanceValue;
  final String distanceSub;
  final String matchScore;
  final String experience;
  final bool readyNow;
  final bool videoBadge;
  final List<String> tags;

  const SwipeCard({
    super.key,
    this.type = 'worker',
    this.name = 'Sienna Davis',
    this.role = 'Premium Event Mixologist',
    this.pay = '\$32 / hr',
    this.distanceValue = '1.2 miles',
    this.distanceSub = 'away',
    this.matchScore = '98%',
    this.experience = '4 years exp • 5.0 ★',
    this.readyNow = true,
    this.videoBadge = true,
    this.tags = const ['Flair', 'VIP Banquets', 'Mixology'],
  });

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 3 / 4,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Background image
            Image.network(
              'https://firebasestorage.googleapis.com/v0/b/banani-prod.appspot.com/o/reference-images%2F9b50e78a-72fc-455a-bd18-ad83fc1435d6?alt=media&token=5d13b83b-5d87-4104-b0be-78c6a26f058b',
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(color: AppColors.carbonCard),
            ),

            // Dark vignette
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.4),
                    Colors.transparent,
                    Colors.black,
                  ],
                  stops: const [0.0, 0.4, 1.0],
                ),
              ),
            ),

            // Header badges
            Positioned(
              top: 16,
              left: 16,
              right: 16,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (readyNow)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white.withOpacity(0.05)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 8, height: 8,
                            decoration: BoxDecoration(
                              color: AppColors.accentTeal,
                              shape: BoxShape.circle,
                              boxShadow: [BoxShadow(color: AppColors.accentTeal.withOpacity(0.5), blurRadius: 6)],
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text('READY TO WORK NOW',
                              style: GoogleFonts.getFont('Geist',
                                  fontSize: 9, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 1.2)),
                        ],
                      ),
                    ),
                  if (videoBadge)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.6),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white.withOpacity(0.10)),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.videocam, size: 10, color: AppColors.primary),
                          const SizedBox(width: 6),
                          Text('0:15 Intro',
                              style: GoogleFonts.getFont('Geist',
                                  fontSize: 10, fontWeight: FontWeight.w700, color: Colors.white)),
                        ],
                      ),
                    ),
                ],
              ),
            ),

            // Bottom info
            Positioned(
              bottom: 0, left: 0, right: 0,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Name & verified
                    Row(
                      children: [
                        Flexible(
                          child: Text(name,
                              style: GoogleFonts.getFont('Geist',
                                  fontSize: 24, fontWeight: FontWeight.w900, color: Colors.white, height: 1.0)),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          width: 18, height: 18,
                          decoration: const BoxDecoration(color: AppColors.accentTeal, shape: BoxShape.circle),
                          child: const Icon(Icons.check, size: 11, color: Colors.black),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(role,
                        style: GoogleFonts.getFont('Geist',
                            fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.mutedForeground)),
                    const SizedBox(height: 12),

                    // Stats bar
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.white.withOpacity(0.10)),
                      ),
                      child: Row(
                        children: [
                          Expanded(child: _statCell('PAY', pay, AppColors.accentTeal)),
                          Container(width: 1, height: 36, color: Colors.white.withOpacity(0.10)),
                          Expanded(
                            child: Column(
                              children: [
                                Text('DISTANCE',
                                    style: GoogleFonts.getFont('Geist',
                                        fontSize: 9, fontWeight: FontWeight.w800,
                                        color: AppColors.mutedForeground, letterSpacing: 0.8)),
                                const SizedBox(height: 2),
                                Text(distanceValue,
                                    style: GoogleFonts.getFont('Geist',
                                        fontSize: 12, fontWeight: FontWeight.w900, color: Colors.white)),
                                Text(distanceSub,
                                    style: GoogleFonts.getFont('Geist',
                                        fontSize: 9, fontWeight: FontWeight.w600,
                                        color: AppColors.mutedForeground.withOpacity(0.8))),
                              ],
                            ),
                          ),
                          Container(width: 1, height: 36, color: Colors.white.withOpacity(0.10)),
                          Expanded(child: _statCell('MATCH SCORE', matchScore, AppColors.primary)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Tags
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: tags.map((tag) => Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.4),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white.withOpacity(0.10)),
                        ),
                        child: Text(tag,
                            style: GoogleFonts.getFont('Geist',
                                fontSize: 10, fontWeight: FontWeight.w700,
                                color: Colors.white.withOpacity(0.9))),
                      )).toList(),
                    ),
                    const SizedBox(height: 10),

                    // Footer
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.star, size: 13, color: Colors.yellow[400]),
                              const SizedBox(width: 6),
                              Text(experience,
                                  style: GoogleFonts.getFont('Geist',
                                      fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white)),
                            ],
                          ),
                          Text(type == 'worker' ? 'CANDIDATE' : 'JOB',
                              style: GoogleFonts.getFont('Geist',
                                  fontSize: 10, fontWeight: FontWeight.w900,
                                  color: AppColors.primary, letterSpacing: 1.0)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statCell(String label, String value, Color valueColor) {
    return Column(
      children: [
        Text(label,
            style: GoogleFonts.getFont('Geist',
                fontSize: 9, fontWeight: FontWeight.w800, color: AppColors.mutedForeground, letterSpacing: 0.8)),
        const SizedBox(height: 2),
        Text(value,
            style: GoogleFonts.getFont('Geist', fontSize: 14, fontWeight: FontWeight.w900, color: valueColor)),
      ],
    );
  }
}
