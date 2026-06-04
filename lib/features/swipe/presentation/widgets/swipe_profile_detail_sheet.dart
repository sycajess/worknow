import 'package:flutter/material.dart';

import '../../../../core/ui/banani_responsive.dart';
import '../../../../core/media/listing_image_fallback.dart';
import '../../../../core/media/listing_image_resolver.dart';
import '../../../../core/media/network_cover_image.dart';
import '../../../../shared/presentation/widgets/banani_swipe_hire_theme.dart';
import '../models/swipe_profile_card_item.dart';
import '../utils/swipe_pay_label_formatter.dart';

/// Banani-style detail sheet opened from the swipe card info button.
abstract final class SwipeProfileDetailSheet {
  static Future<void> show(
    BuildContext context, {
    required SwipeProfileCardItem item,
    required bool isEmployerFlow,
    VoidCallback? onViewReviews,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _SwipeProfileDetailSheetBody(
        item: item,
        isEmployerFlow: isEmployerFlow,
        onViewReviews: onViewReviews,
      ),
    );
  }
}

class _SwipeProfileDetailSheetBody extends StatelessWidget {
  const _SwipeProfileDetailSheetBody({
    required this.item,
    required this.isEmployerFlow,
    this.onViewReviews,
  });

  final SwipeProfileCardItem item;
  final bool isEmployerFlow;
  final VoidCallback? onViewReviews;

  Color get _accent =>
      isEmployerFlow ? BananiSwipeHireTheme.green : BananiSwipeHireTheme.gold;

  @override
  Widget build(BuildContext context) {
    final payDisplay = SwipePayLabelFormatter.forDisplay(item.payLabel);
    final imageUrl = ListingImageResolver.resolve(jobImageUrl: item.imageUrl);
    final skills = item.skillsLabel
        .split(RegExp(r'[,·•]'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    final bio = item.bio?.trim();
    final company = item.companyName?.trim();
    final hasRating =
        item.ratingLabel != null &&
        item.ratingLabel!.trim().isNotEmpty &&
        item.ratingCount > 0;

    return DraggableScrollableSheet(
      initialChildSize: 0.72,
      minChildSize: 0.45,
      maxChildSize: 0.92,
      builder: (_, controller) {
        return Container(
          decoration: const BoxDecoration(
            color: BananiSwipeHireTheme.card,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            border: Border(
              top: BorderSide(color: BananiSwipeHireTheme.border),
            ),
          ),
          child: ListView(
            controller: controller,
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: BananiSwipeHireTheme.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 40),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (!isEmployerFlow) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: _accent,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'Job details',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: BananiSwipeHireTheme.goldForeground,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                        ],
                        Text(
                          item.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: BananiBreakpoints.compactFontSize(context, 22),
                            fontWeight: FontWeight.w900,
                            color: BananiSwipeHireTheme.foreground,
                            height: 1.15,
                          ),
                        ),
                        if (item.role.trim().isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            item.role,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: BananiBreakpoints.compactFontSize(context, 14),
                              fontWeight: FontWeight.w600,
                              color: BananiSwipeHireTheme.mutedForeground,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Positioned(
                    top: 0,
                    right: 0,
                    child: IconButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                      padding: EdgeInsets.zero,
                      visualDensity: VisualDensity.compact,
                      constraints: const BoxConstraints(
                        minWidth: 32,
                        minHeight: 32,
                      ),
                      icon: const Icon(
                        Icons.close_rounded,
                        color: BananiSwipeHireTheme.mutedForeground,
                      ),
                    ),
                  ),
                ],
              ),
              if (imageUrl != null) ...[
                const SizedBox(height: 16),
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: SizedBox(
                    height: 160,
                    width: double.infinity,
                    child: NetworkCoverImage(
                      url: imageUrl,
                      errorPlaceholder: ListingImageFallback(label: item.title),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 20),
              if (bio != null && bio.isNotEmpty) ...[
                _SectionTitle('About', accent: _accent),
                const SizedBox(height: 8),
                Text(
                  bio,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.5,
                    color: BananiSwipeHireTheme.mutedForeground,
                  ),
                ),
                const SizedBox(height: 20),
              ],
              _SectionTitle('Details', accent: _accent),
              const SizedBox(height: 10),
              if (company != null && company.isNotEmpty)
                _DetailRow(
                  icon: Icons.business_rounded,
                  label: company,
                ),
              if (payDisplay.isNotEmpty)
                _DetailRow(
                  icon: Icons.payments_rounded,
                  label: payDisplay,
                  valueColor: _accent,
                ),
              if (item.distanceLabel.trim().isNotEmpty)
                _DetailRow(
                  icon: Icons.place_outlined,
                  label: item.distanceLabel,
                ),
              if (item.availabilityLabel.trim().isNotEmpty &&
                  !_isMissingAvailability(item.availabilityLabel))
                _DetailRow(
                  icon: Icons.schedule_rounded,
                  label: item.availabilityLabel,
                ),
              if (hasRating)
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: onViewReviews,
                    borderRadius: BorderRadius.circular(12),
                    child: _DetailRow(
                      icon: Icons.star_rounded,
                      label:
                          '${item.ratingLabel} · ${item.ratingCount} reviews',
                      valueColor: const Color(0xFFF59E0B),
                    ),
                  ),
                ),
              if (item.isReadyNow) ...[
                const SizedBox(height: 8),
                _DetailRow(
                  icon: Icons.bolt_rounded,
                  label: isEmployerFlow ? 'Available now' : 'Hiring now',
                  valueColor: BananiSwipeHireTheme.green,
                ),
              ],
              if (skills.isNotEmpty &&
                  !_isPlaceholderSkills(item.skillsLabel)) ...[
                const SizedBox(height: 20),
                _SectionTitle(
                  isEmployerFlow ? 'Skills & availability' : 'Requirements',
                  accent: _accent,
                ),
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
                            color: BananiSwipeHireTheme.background,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: BananiSwipeHireTheme.border,
                            ),
                          ),
                          child: Text(
                            s,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: BananiSwipeHireTheme.foreground,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ],
              if (item.isVerified) ...[
                const SizedBox(height: 16),
                Row(
                  children: [
                    Icon(Icons.verified_rounded, size: 18, color: _accent),
                    const SizedBox(width: 6),
                    Text(
                      isEmployerFlow
                          ? 'Verified worker'
                          : 'Verified employer',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: BananiSwipeHireTheme.foreground,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  static bool _isMissingAvailability(String label) {
    final n = label.trim().toLowerCase();
    return n.isEmpty ||
        n == 'availability not set' ||
        n == 'schedule not set';
  }

  static bool _isPlaceholderSkills(String label) {
    final n = label.trim().toLowerCase();
    return n.isEmpty ||
        n == 'skills not specified' ||
        n == 'skills not listed';
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text, {required this.accent});

  final String text;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: BananiBreakpoints.compactFontSize(context, 16),
        fontWeight: FontWeight.w800,
        color: accent,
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
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: BananiSwipeHireTheme.mutedForeground),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: BananiBreakpoints.compactFontSize(context, 14),
                fontWeight: FontWeight.w600,
                color: valueColor ?? BananiSwipeHireTheme.foreground,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
