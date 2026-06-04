import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../../../../core/ui/banani_responsive.dart';
import '../../../../core/media/listing_image_fallback.dart';
import '../../../../core/media/listing_image_resolver.dart';
import '../../../../core/media/network_cover_image.dart';
import '../../../../shared/presentation/widgets/banani_swipe_hire_theme.dart';
import '../models/swipe_profile_card_item.dart'
    show SwipeProfileCardItem, SwipeReadyNowBadge;
import '../utils/swipe_pay_label_formatter.dart';

/// Full-bleed Banani swipe card (SwipeHire `SwipeCard` component).
class BananiSwipeDiscoveryCard extends StatelessWidget {
  const BananiSwipeDiscoveryCard({
    required this.item,
    required this.isEmployerFlow,
    this.readyNowBadge = SwipeReadyNowBadge.jobHiring,
    this.onPass,
    this.onLike,
    this.onSave,
    this.onRewind,
    this.onBoost,
    this.onInfoPress,
    this.onViewReviews,
    this.isSaved = false,
    this.enabled = true,
    this.showActionDock = true,
    super.key,
  });

  final SwipeProfileCardItem item;
  final bool isEmployerFlow;
  final SwipeReadyNowBadge readyNowBadge;
  final VoidCallback? onPass;
  final VoidCallback? onLike;
  final VoidCallback? onSave;
  final VoidCallback? onRewind;
  final VoidCallback? onBoost;
  final VoidCallback? onInfoPress;
  final VoidCallback? onViewReviews;
  final bool isSaved;
  final bool enabled;
  /// When false, action chips are omitted (e.g. dock is rendered outside the pan gesture).
  final bool showActionDock;

  Color get _accent => BananiSwipeHireTheme.accent;

  @override
  Widget build(BuildContext context) {
    final payDisplay = SwipePayLabelFormatter.forDisplay(item.payLabel);
    final imageUrl = ListingImageResolver.resolve(jobImageUrl: item.imageUrl);
    final company = item.companyName?.trim();
    final shiftLabel = item.availabilityLabel.trim();
    final subtitle = _subtitle(company);
    final location = item.distanceLabel.trim().isNotEmpty
        ? item.distanceLabel
        : (item.role.trim().isNotEmpty ? item.role : '');
    final tags = _tags();
    final statusInfo = item.isReadyNow
        ? (readyNowBadge == SwipeReadyNowBadge.workerAvailable
            ? 'Available now'
            : 'Live now')
        : 'Open';
    final horizontalInset = BananiBreakpoints.cardHorizontalInset(context);

    return Container(
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x44000000),
            blurRadius: 20,
            offset: Offset(0, 10),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (imageUrl != null)
            NetworkCoverImage(
              url: imageUrl,
              alignment: Alignment.center,
              errorPlaceholder: ListingImageFallback(
                label: company ?? item.title,
              ),
            )
          else
            ListingImageFallback(label: company ?? item.title),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.15),
                  Colors.black.withValues(alpha: 0.75),
                  Colors.black,
                ],
              ),
            ),
          ),
          Positioned(
            top: 16,
            left: horizontalInset,
            right: horizontalInset,
            child: Row(
              children: [
                _StatusChip(label: statusInfo),
                if (payDisplay.isNotEmpty) ...[
                  const Spacer(),
                  const SizedBox(width: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: _accent,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          payDisplay,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: BananiBreakpoints.compactFontSize(context, 11),
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                ],
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                horizontalInset,
                0,
                horizontalInset,
                16,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                      child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BananiSwipeHireTheme.glassPanel(),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: BananiBreakpoints.compactFontSize(context, 18),
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                  height: 1.15,
                                ),
                              ),
                              if (subtitle.isNotEmpty) ...[
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.work_outline_rounded,
                                      size: BananiBreakpoints.compactFontSize(context, 12),
                                      color: _accent,
                                    ),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Text(
                                        subtitle,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: BananiBreakpoints.compactFontSize(context, 12),
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFFD1D5DB),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                              if (location.isNotEmpty) ...[
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.place_outlined,
                                      size: BananiBreakpoints.compactFontSize(context, 12),
                                      color: _accent,
                                    ),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Text(
                                        location,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: BananiBreakpoints.compactFontSize(context, 12),
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFFE5E7EB),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                              if (!isEmployerFlow && shiftLabel.isNotEmpty) ...[
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.schedule_rounded,
                                      size: BananiBreakpoints.compactFontSize(context, 12),
                                      color: _accent,
                                    ),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Text(
                                        shiftLabel,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: BananiBreakpoints.compactFontSize(context, 12),
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFFE5E7EB),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        _InfoButton(onTap: onInfoPress),
                      ],
                    ),
                      ),
                    ),
                  ),
                  if (tags.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: tags
                          .take(3)
                          .map(
                            (tag) => Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.8),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.1),
                                ),
                              ),
                              child: Text(
                                tag,
                                style: TextStyle(
                                  fontSize: BananiBreakpoints.compactFontSize(context, 10),
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ],
                  if (showActionDock) ...[
                    const SizedBox(height: 12),
                    BananiSwipeActionDock(
                      isEmployerFlow: isEmployerFlow,
                      enabled: enabled,
                      onPass: onPass,
                      onLike: onLike,
                      onSave: onSave,
                      onRewind: onRewind,
                      onBoost: onBoost,
                      onViewReviews: onViewReviews,
                      isSaved: isSaved,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _subtitle(String? company) {
    if (isEmployerFlow) {
      final parts = <String>[
        if (item.role.trim().isNotEmpty) item.role,
        if (item.availabilityLabel.trim().isNotEmpty) item.availabilityLabel,
      ];
      return parts.join(' • ');
    }
    if (company != null && company.isNotEmpty) {
      final rating = item.ratingLabel?.trim();
      if (rating != null && rating.isNotEmpty) {
        return '$company • $rating';
      }
      return company;
    }
    return item.role;
  }

  List<String> _tags() {
    final raw = item.skillsLabel
        .split(RegExp(r'[,·•]'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    if (raw.isNotEmpty) return raw;
    if (item.isReadyNow) return ['Immediate shift'];
    return const [];
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: BananiSwipeHireTheme.accent,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: BananiBreakpoints.compactFontSize(context, 10),
              fontWeight: FontWeight.w800,
              color: Color(0xFFD1D5DB),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoButton extends StatelessWidget {
  const _InfoButton({this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.1),
      shape: CircleBorder(
        side: BorderSide(color: Colors.white.withValues(alpha: 0.2)),
      ),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: const SizedBox(
          width: 36,
          height: 36,
          child: Icon(
            Icons.info_outline_rounded,
            color: Colors.white,
            size: 18,
          ),
        ),
      ),
    );
  }
}

/// Pass / like / rewind dock (SwipeHire Banani layout).
class BananiSwipeActionDock extends StatelessWidget {
  const BananiSwipeActionDock({
    required this.isEmployerFlow,
    required this.enabled,
    this.onPass,
    this.onLike,
    this.onSave,
    this.onRewind,
    this.onBoost,
    this.onViewReviews,
    this.isSaved = false,
  });

  final bool isEmployerFlow;
  final bool enabled;
  final VoidCallback? onPass;
  final VoidCallback? onLike;
  final VoidCallback? onSave;
  final VoidCallback? onRewind;
  final VoidCallback? onBoost;
  final VoidCallback? onViewReviews;
  final bool isSaved;

  @override
  Widget build(BuildContext context) {
    const rewindColor = Color(0xFFF59E0B);
    const passColor = Color(0xFF94A3B8);
    const likeColor = BananiSwipeHireTheme.accent;

    return LayoutBuilder(
      builder: (context, constraints) {
        final metrics = BananiSwipeActionMetrics.forMaxWidth(
          constraints.maxWidth,
        );
        final chips = <Widget>[
          _ActionChip(
            size: metrics.smallChipSize,
            icon: Icons.replay_rounded,
            color: rewindColor,
            onTap: enabled ? onRewind : null,
          ),
          _ActionChip(
            size: metrics.largeChipSize,
            icon: Icons.close_rounded,
            color: passColor,
            onTap: enabled ? onPass : null,
          ),
          _ActionChip(
            size: metrics.largeChipSize,
            icon: Icons.favorite_rounded,
            color: likeColor,
            filled: true,
            onTap: enabled ? onLike : null,
          ),
        ];

        final row = Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < chips.length; i++) ...[
              if (i > 0) SizedBox(width: metrics.gap),
              chips[i],
            ],
          ],
        );

        return FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.center,
          child: row,
        );
      },
    );
  }
}

class _ActionChip extends StatelessWidget {
  const _ActionChip({
    required this.size,
    required this.icon,
    required this.color,
    this.filled = false,
    this.onTap,
  });

  final double size;
  final IconData icon;
  final Color color;
  final bool filled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withValues(alpha: 0.85),
      shape: CircleBorder(
        side: BorderSide(color: color.withValues(alpha: filled ? 1 : 0.5)),
      ),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(
            icon,
            color: color,
            size: size * 0.45,
          ),
        ),
      ),
    );
  }
}
