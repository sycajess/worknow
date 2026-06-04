import 'package:flutter/material.dart';

import '../theme/worker_profile_summary_theme.dart';

class WorkerProfileSectionCard extends StatelessWidget {
  const WorkerProfileSectionCard({
    required this.title,
    required this.child,
    super.key,
  });

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: WorkerProfileDarkTheme.cardBorderGradient,
        boxShadow: WorkerProfileDarkTheme.cardShadow(
          WorkerProfileDarkTheme.accentBlue,
        ),
      ),
      child: Container(
        margin: const EdgeInsets.all(1.2),
        decoration: BoxDecoration(
          color: WorkerProfileDarkTheme.cardSurface,
          borderRadius: BorderRadius.circular(18.8),
        ),
        child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: WorkerProfileDarkTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
        ),
      ),
    );
  }
}
