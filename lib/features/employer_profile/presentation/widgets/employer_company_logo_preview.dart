import 'package:flutter/material.dart';

import '../../../../core/media/network_cover_image.dart';

/// Firebase-backed company logo thumbnail (setup form + onboarding).
class EmployerCompanyLogoPreview extends StatelessWidget {
  const EmployerCompanyLogoPreview({
    required this.logoUrl,
    required this.fallback,
    this.borderRadius = BorderRadius.zero,
    super.key,
  });

  final String logoUrl;
  final Widget fallback;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    final url = logoUrl.trim();
    if (url.isEmpty) {
      return fallback;
    }

    return ClipRRect(
      borderRadius: borderRadius,
      child: NetworkCoverImage(
        url: url,
        alignment: Alignment.center,
        errorPlaceholder: fallback,
      ),
    );
  }
}
