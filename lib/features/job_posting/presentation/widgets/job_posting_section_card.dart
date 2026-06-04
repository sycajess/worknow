import 'package:flutter/material.dart';

import '../../../../core/theme/worknow_banani_palette.dart';
import 'job_posting_form_theme.dart';

class JobPostingSectionCard extends StatelessWidget {
  const JobPostingSectionCard({
    required this.title,
    required this.child,
    this.subtitle,
    this.icon,
    this.iconColor = WorkNowBananiPalette.primary,
    this.iconBg = const Color(0x1AFF416C),
    super.key,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final Color iconColor;
  final Color iconBg;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: JobPostingFormTheme.sectionCardDecoration,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: JobPostingFormTheme.foreground,
                        letterSpacing: -0.2,
                      ),
                    ),
                    if (subtitle != null && subtitle!.trim().isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        subtitle!,
                        style: const TextStyle(
                          fontSize: 12,
                          height: 1.4,
                          color: JobPostingFormTheme.muted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}
