import 'package:flutter/material.dart';

import '../../../../core/media/network_cover_image.dart';
import '../models/swipe_profile_card_item.dart'
    show SwipeProfileCardItem, SwipeReadyNowBadge;
import '../../../../core/media/listing_image_fallback.dart';
import '../../../../core/media/listing_image_resolver.dart';
import '../utils/swipe_pay_label_formatter.dart';
import 'swipe_profile_card.dart' show SwipeCardOverlayStyle;

/// One job — hero photo + white detail sheet (reference-style discover card).
class SwipeJobDiscoveryView extends StatelessWidget {
  const SwipeJobDiscoveryView({
    required this.item,
    this.onViewReviews,
    this.heroSectionFlex = 11,
    this.detailSectionFlex = 10,
    this.detailBottomPadding = 88,
    this.readyNowBadge = SwipeReadyNowBadge.jobHiring,
    this.onlyShowAvailableFields = false,
    this.heroImageAlignment = Alignment.center,
    super.key,
  });

  final SwipeProfileCardItem item;
  final ValueChanged<SwipeProfileCardItem>? onViewReviews;
  final SwipeReadyNowBadge readyNowBadge;
  /// Employer worker cards: omit About/Details placeholders when data is missing.
  final bool onlyShowAvailableFields;
  final int heroSectionFlex;
  final int detailSectionFlex;
  final double detailBottomPadding;
  final Alignment heroImageAlignment;

  static const _accent = Color(0xFFF5C542);

  @override
  Widget build(BuildContext context) {
    final payDisplay = SwipePayLabelFormatter.forDisplay(item.payLabel);
    final imageUrl = ListingImageResolver.resolve(jobImageUrl: item.imageUrl);
    final company = item.companyName?.trim();
    final fallbackLabel = (company != null && company.isNotEmpty)
        ? company
        : item.title;
    final hasRating =
        item.ratingLabel != null &&
        item.ratingLabel!.trim().isNotEmpty &&
        item.ratingCount > 0;
    final skills = item.skillsLabel
        .split(RegExp(r'[,·•]'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    final bio = item.bio?.trim();
    final hasBio = bio != null && bio.isNotEmpty;
    final showPay = !onlyShowAvailableFields || !_isMissingPayLabel(payDisplay);
    final showAvailability = !onlyShowAvailableFields ||
        !_isMissingAvailabilityLabel(item.availabilityLabel);

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: heroSectionFlex,
            child: Stack(
              fit: StackFit.expand,
              children: [
                imageUrl != null
                    ? NetworkCoverImage(
                        url: imageUrl,
                        alignment: heroImageAlignment,
                        errorPlaceholder: ListingImageFallback(
                          label: fallbackLabel,
                        ),
                      )
                    : ListingImageFallback(label: fallbackLabel),
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: const [0.0, 0.5, 1.0],
                        colors: [
                          Colors.black.withValues(alpha: 0.2),
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.82),
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: _DistanceBadge(label: item.distanceLabel),
                ),
                Positioned(
                  left: 18,
                  right: 18,
                  bottom: 16,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (item.isReadyNow) ...[
                        _ReadyNowBadge(kind: readyNowBadge),
                        const SizedBox(height: 8),
                      ],
                      Text(
                        item.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          height: 1.08,
                          letterSpacing: -0.4,
                          shadows: SwipeCardOverlayStyle.textShadows,
                        ),
                      ),
                      if (company != null && company.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          company.toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.1,
                            color: Colors.white.withValues(alpha: 0.9),
                            shadows: SwipeCardOverlayStyle.textShadows,
                          ),
                        ),
                      ],
                      const SizedBox(height: 4),
                      Text(
                        item.role,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Colors.white.withValues(alpha: 0.92),
                          shadows: SwipeCardOverlayStyle.textShadows,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: detailSectionFlex,
            child: Container(
              color: Colors.white,
              child: ListView(
                padding: EdgeInsets.fromLTRB(20, 18, 20, detailBottomPadding),
                children: _buildDetailSections(
                  bio: hasBio ? bio : null,
                  payDisplay: payDisplay,
                  showPay: showPay,
                  showAvailability: showAvailability,
                  skills: skills,
                  hasRating: hasRating,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildDetailSections({
    required String? bio,
    required String payDisplay,
    required bool showPay,
    required bool showAvailability,
    required List<String> skills,
    required bool hasRating,
  }) {
    final sections = <Widget>[
      Center(
        child: Container(
          width: 40,
          height: 4,
          decoration: BoxDecoration(
            color: const Color(0xFFE2E8F0),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ),
      const SizedBox(height: 16),
    ];

    if (bio != null) {
      sections.addAll([
        const _SectionTitle('About'),
        const SizedBox(height: 8),
        Text(
          bio,
          style: const TextStyle(
            fontSize: 14,
            height: 1.5,
            color: Color(0xFF64748B),
          ),
        ),
        const SizedBox(height: 20),
      ]);
    } else if (!onlyShowAvailableFields) {
      sections.addAll([
        const _SectionTitle('About'),
        const SizedBox(height: 8),
        const Text(
          'No description yet. Swipe right if the role and pay look good for you.',
          style: TextStyle(
            fontSize: 14,
            height: 1.5,
            color: Color(0xFF64748B),
          ),
        ),
        const SizedBox(height: 20),
      ]);
    }

    final detailRows = <Widget>[];
    if (showPay) {
      detailRows.add(
        _DetailRow(
          icon: Icons.payments_rounded,
          label: payDisplay,
          valueColor: const Color(0xFF16A34A),
        ),
      );
    }
    if (showAvailability) {
      detailRows.add(
        _DetailRow(
          icon: Icons.schedule_rounded,
          label: item.availabilityLabel,
        ),
      );
    }
    if (hasRating) {
      detailRows.add(
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onViewReviews == null ? null : () => onViewReviews!(item),
            borderRadius: BorderRadius.circular(12),
            child: _DetailRow(
              icon: Icons.star_rounded,
              label: '${item.ratingLabel} · ${item.ratingCount} reviews',
              valueColor: const Color(0xFFF59E0B),
            ),
          ),
        ),
      );
    }

    if (detailRows.isNotEmpty) {
      sections.add(const _SectionTitle('Details'));
      sections.add(const SizedBox(height: 10));
      for (var i = 0; i < detailRows.length; i++) {
        if (i > 0) sections.add(const SizedBox(height: 8));
        sections.add(detailRows[i]);
      }
    }

    if (skills.isNotEmpty) {
      sections.addAll([
        const SizedBox(height: 20),
        const _SectionTitle('Skills'),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: skills
              .map(
                (s) => Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Text(
                    s,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF334155),
                    ),
                  ),
                ),
              )
              .toList(),
        ),
      ]);
    }

    if (item.isVerified) {
      sections.addAll([
        const SizedBox(height: 16),
        Row(
          children: [
            Icon(Icons.verified_rounded, size: 18, color: _accent),
            const SizedBox(width: 6),
            Text(
              onlyShowAvailableFields ? 'Verified worker' : 'Verified employer',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Color(0xFF334155),
              ),
            ),
          ],
        ),
      ]);
    }

    return sections;
  }

  static bool _isMissingPayLabel(String label) {
    final n = label.trim().toLowerCase();
    return n.isEmpty ||
        n == 'pay not listed' ||
        n == 'pay not set' ||
        n == 'pay negotiable';
  }

  static bool _isMissingAvailabilityLabel(String label) {
    final n = label.trim().toLowerCase();
    return n.isEmpty ||
        n == 'availability not set' ||
        n == 'schedule not set';
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w800,
        color: Color(0xFFEC4899),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    this.valueColor,
  });

  final IconData icon;
  final String label;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: const Color(0xFF94A3B8)),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: valueColor ?? const Color(0xFF334155),
            ),
          ),
        ),
      ],
    );
  }
}

class _DistanceBadge extends StatelessWidget {
  const _DistanceBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFFEC4899),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.near_me_rounded, size: 14, color: Colors.white),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReadyNowBadge extends StatelessWidget {
  const _ReadyNowBadge({required this.kind});

  final SwipeReadyNowBadge kind;

  String get _label => switch (kind) {
        SwipeReadyNowBadge.jobHiring => 'Hiring now',
        SwipeReadyNowBadge.workerAvailable => 'Available now',
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFF22C55E),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        _label,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: Colors.white,
        ),
      ),
    );
  }
}
