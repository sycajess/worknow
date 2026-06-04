import 'package:flutter/material.dart';

import '../../domain/models/job_posting_status.dart';
import 'job_posting_form_theme.dart';

class JobPostingFormHero extends StatelessWidget {
  const JobPostingFormHero({
    required this.isEditing,
    this.status,
    super.key,
  });

  final bool isEditing;
  final JobPostingStatus? status;

  @override
  Widget build(BuildContext context) {
    final title = isEditing ? 'Edit your listing ✏️' : 'Post a hospitality job 🎉';
    final subtitle = isEditing
        ? 'Update pay, schedule, and details so talent keeps swiping right 💚'
        : 'Workers discover you on swipe cards — make this listing shine ✨';

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: JobPostingFormTheme.heroGradient,
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
              ),
              child: Text(
                isEditing ? 'Employer · Edit job' : 'Employer · New job',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.6,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.w900,
                height: 1.15,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.9),
                fontSize: 13,
                height: 1.45,
              ),
            ),
            if (isEditing && status != null) ...[
              const SizedBox(height: 14),
              _StatusPill(status: status!),
            ],
          ],
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.status});
  final JobPostingStatus status;

  @override
  Widget build(BuildContext context) {
    final label = switch (status) {
      JobPostingStatus.active => 'Live on swipe feed 🟢',
      JobPostingStatus.archived => 'Closed — hidden from workers 📦',
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
