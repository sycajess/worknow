import 'package:flutter/material.dart';

import '../../../../core/media/network_cover_image.dart';
import '../models/swipe_profile_card_item.dart';
import '../../../../core/media/listing_image_fallback.dart';
import '../../../../core/media/listing_image_resolver.dart';
import '../utils/swipe_pay_label_formatter.dart';

/// Discovery job card — full-bleed photo, Tinder-style bottom info stack.
class SwipeProfileCard extends StatelessWidget {
  const SwipeProfileCard({
    required this.item,
    this.onViewReviews,
    super.key,
  });

  final SwipeProfileCardItem item;
  final ValueChanged<SwipeProfileCardItem>? onViewReviews;

  @override
  Widget build(BuildContext context) {
    final payDisplay = SwipePayLabelFormatter.forDisplay(item.payLabel);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.45),
            blurRadius: 28,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: _JobHeroImage(
          item: item,
          payDisplay: payDisplay,
          onViewReviews: onViewReviews,
        ),
      ),
    );
  }
}

/// Shared overlay styling for swipe cards.
abstract final class SwipeCardOverlayStyle {
  static const List<Shadow> textShadows = <Shadow>[
    Shadow(offset: Offset(0, 1), blurRadius: 4, color: Color(0xE6000000)),
    Shadow(offset: Offset(0, 2), blurRadius: 10, color: Color(0xB3000000)),
  ];
}

const _kCardTextShadow = SwipeCardOverlayStyle.textShadows;

/// Portrait-friendly crop — keeps faces in frame on tall profile photos.
const _kWorkerPortraitAlignment = Alignment(0, -0.55);

class _JobHeroImage extends StatelessWidget {
  const _JobHeroImage({
    required this.item,
    required this.payDisplay,
    this.onViewReviews,
  });

  final SwipeProfileCardItem item;
  final String payDisplay;
  final ValueChanged<SwipeProfileCardItem>? onViewReviews;

  @override
  Widget build(BuildContext context) {
    final url = ListingImageResolver.resolve(jobImageUrl: item.imageUrl);
    final company = item.companyName?.trim();
    final fallbackLabel = (company != null && company.isNotEmpty)
        ? company
        : item.title;
    final hasRating =
        item.ratingLabel != null &&
        item.ratingLabel!.trim().isNotEmpty &&
        item.ratingCount > 0;
    final subtitle = [
      if (company != null && company.isNotEmpty) company,
      item.role,
    ].join(' · ');

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxHeight < 400;
        final titleSize = compact ? 24.0 : 30.0;
        final subtitleSize = compact ? 14.0 : 16.0;
        final metaSize = compact ? 12.0 : 14.0;
        final bottomInset = compact ? 16.0 : 22.0;
        final horizontalInset = compact ? 16.0 : 20.0;

        return Stack(
          fit: StackFit.expand,
          clipBehavior: Clip.hardEdge,
          children: [
            Transform.translate(
              offset: Offset(0, compact ? 16 : 24),
              child: url != null
                  ? NetworkCoverImage(
                      url: url,
                      alignment: _kWorkerPortraitAlignment,
                      errorPlaceholder: ListingImageFallback(label: fallbackLabel),
                    )
                  : ListingImageFallback(label: fallbackLabel),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0.0, 0.42, 0.72, 1.0],
                    colors: [
                      Colors.black.withValues(alpha: 0.12),
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.55),
                      Colors.black.withValues(alpha: 0.92),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              top: compact ? 10 : 14,
              left: compact ? 10 : 14,
              right: compact ? 10 : 14,
              child: Row(
                children: [
                  const Spacer(),
                  if (item.isVerified) ...[
                    const _VerifiedChip(),
                    const SizedBox(width: 8),
                  ],
                  Flexible(
                    child: _DistanceChip(label: item.distanceLabel),
                  ),
                ],
              ),
            ),
            Positioned(
              left: horizontalInset,
              right: horizontalInset,
              bottom: bottomInset,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (item.isReadyNow) ...[
                    const _HiringChip(),
                    SizedBox(height: compact ? 6 : 10),
                  ],
                  Text(
                    item.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: titleSize,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      height: 1.08,
                      letterSpacing: -0.4,
                      shadows: _kCardTextShadow,
                    ),
                  ),
                  if (subtitle.isNotEmpty) ...[
                    SizedBox(height: compact ? 4 : 6),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: subtitleSize,
                        fontWeight: FontWeight.w600,
                        color: Colors.white.withValues(alpha: 0.95),
                        shadows: _kCardTextShadow,
                      ),
                    ),
                  ],
                  SizedBox(height: compact ? 6 : 10),
                  Text(
                    payDisplay,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: compact ? 13 : 15,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF86EFAC),
                      shadows: _kCardTextShadow,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.availabilityLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: metaSize,
                            fontWeight: FontWeight.w500,
                            color: Colors.white.withValues(alpha: 0.88),
                            shadows: _kCardTextShadow,
                          ),
                        ),
                      ),
                      if (hasRating)
                        GestureDetector(
                          onTap: onViewReviews == null
                              ? null
                              : () => onViewReviews!(item),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.star_rounded,
                                size: compact ? 14 : 16,
                                color: const Color(0xFFFBBF24),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                item.ratingLabel!,
                                style: TextStyle(
                                  fontSize: compact ? 12 : 13,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                  shadows: _kCardTextShadow,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _HiringChip extends StatelessWidget {
  const _HiringChip();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF22C55E),
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x40000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: const Text(
        'Hiring now',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: Colors.white,
        ),
      ),
    );
  }
}

class _DistanceChip extends StatelessWidget {
  const _DistanceChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          const Icon(Icons.near_me_rounded, size: 14, color: Color(0xFFF5C542)),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 12,
                shadows: _kCardTextShadow,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _VerifiedChip extends StatelessWidget {
  const _VerifiedChip();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF5C542), width: 0.8),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.verified_rounded, color: Color(0xFFF5C542), size: 14),
          SizedBox(width: 4),
          Text(
            'Verified',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: Color(0xFFF5C542),
            ),
          ),
        ],
      ),
    );
  }
}

/// Three-button action row (pass · save · like) in a gradient dock.
/// Pass and like icons can be dragged horizontally to decide.
class SwipeJobActionBar extends StatelessWidget {
  const SwipeJobActionBar({
    required this.onPass,
    required this.onSave,
    required this.onLike,
    required this.enabled,
    this.onPassDragUpdate,
    this.onPassDragEnd,
    this.onLikeDragUpdate,
    this.onLikeDragEnd,
    this.passDragOffset = Offset.zero,
    this.likeDragOffset = Offset.zero,
    this.actionGap = 36,
    super.key,
  });

  final VoidCallback? onPass;
  final VoidCallback? onSave;
  final VoidCallback? onLike;
  final bool enabled;
  final GestureDragUpdateCallback? onPassDragUpdate;
  final GestureDragEndCallback? onPassDragEnd;
  final GestureDragUpdateCallback? onLikeDragUpdate;
  final GestureDragEndCallback? onLikeDragEnd;
  final Offset passDragOffset;
  final Offset likeDragOffset;
  /// Horizontal space between pass, save, and like buttons.
  final double actionGap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const passSize = 52.0;
        const saveSize = 52.0;
        const likeSize = 56.0;
        var gap = actionGap;
        var horizontalPadding = 32.0;
        final naturalWidth =
            passSize + saveSize + likeSize + gap * 2 + horizontalPadding * 2;
        final maxWidth = constraints.maxWidth;
        if (maxWidth.isFinite && maxWidth > 0 && maxWidth < naturalWidth) {
          gap = 24;
          horizontalPadding = 20;
        }

        return Center(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            padding: EdgeInsets.symmetric(
              horizontal: horizontalPadding,
              vertical: 14,
            ),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [Color(0xFF5B8CFF), Color(0xFFF5C542)],
              ),
              borderRadius: BorderRadius.circular(44),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.28),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _DockActionButton(
                  icon: Icons.close_rounded,
                  backgroundColor: Colors.white,
                  iconColor: const Color(0xFF64748B),
                  size: passSize,
                  iconSize: 28,
                  dragOffset: passDragOffset,
                  onTap: enabled ? onPass : null,
                  onHorizontalDragUpdate: enabled ? onPassDragUpdate : null,
                  onHorizontalDragEnd: enabled ? onPassDragEnd : null,
                ),
                SizedBox(width: gap),
                _DockActionButton(
                  icon: Icons.star_rounded,
                  backgroundColor: const Color(0xFFFFD54F),
                  iconColor: const Color(0xFF1E293B),
                  size: saveSize,
                  iconSize: 28,
                  onTap: enabled ? onSave : null,
                ),
                SizedBox(width: gap),
                _DockActionButton(
                  icon: Icons.favorite_rounded,
                  backgroundColor: const Color(0xFFFF6B4A),
                  iconColor: Colors.white,
                  size: likeSize,
                  iconSize: 30,
                  dragOffset: likeDragOffset,
                  onTap: enabled ? onLike : null,
                  onHorizontalDragUpdate: enabled ? onLikeDragUpdate : null,
                  onHorizontalDragEnd: enabled ? onLikeDragEnd : null,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class SwipeDecisionOverlay extends StatelessWidget {
  const SwipeDecisionOverlay({required this.dragOffset, super.key});

  final Offset dragOffset;

  @override
  Widget build(BuildContext context) {
    final dx = dragOffset.dx;
    final dy = dragOffset.dy;

    if (dx > 55) {
      return _buildStamp(
        const Color(0xFF22C55E),
        Icons.favorite_rounded,
        alignment: const Alignment(0.85, -0.75),
        angle: 0.15,
      );
    }
    if (dx < -55) {
      return _buildStamp(
        const Color(0xFFEF4444),
        Icons.close_rounded,
        alignment: const Alignment(-0.85, -0.75),
        angle: -0.15,
      );
    }
    if (dy < -55 && dy.abs() >= dx.abs()) {
      return _buildStamp(
        const Color(0xFFEF4444),
        Icons.close_rounded,
        alignment: Alignment.topCenter,
        angle: 0,
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildStamp(
    Color color,
    IconData icon, {
    required Alignment alignment,
    required double angle,
  }) {
    return Positioned.fill(
      child: IgnorePointer(
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            color: color.withValues(alpha: 0.1),
            border: Border.all(color: color.withValues(alpha: 0.65), width: 4),
          ),
          child: Align(
            alignment: alignment,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Transform.rotate(
                angle: angle,
                child: Icon(
                  icon,
                  size: 72,
                  color: color.withValues(alpha: 0.95),
                  shadows: const [
                    Shadow(
                      color: Color(0xCC000000),
                      blurRadius: 16,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DockActionButton extends StatefulWidget {
  const _DockActionButton({
    required this.icon,
    required this.backgroundColor,
    required this.iconColor,
    required this.size,
    required this.iconSize,
    this.onTap,
    this.onHorizontalDragUpdate,
    this.onHorizontalDragEnd,
    this.dragOffset = Offset.zero,
  });

  final IconData icon;
  final Color backgroundColor;
  final Color iconColor;
  final double size;
  final double iconSize;
  final VoidCallback? onTap;
  final GestureDragUpdateCallback? onHorizontalDragUpdate;
  final GestureDragEndCallback? onHorizontalDragEnd;
  final Offset dragOffset;

  @override
  State<_DockActionButton> createState() => _DockActionButtonState();
}

class _DockActionButtonState extends State<_DockActionButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;
  bool _didDrag = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    _scale = Tween<double>(begin: 1.0, end: 0.9).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEnabled = widget.onTap != null || widget.onHorizontalDragUpdate != null;
    return Transform.translate(
      offset: widget.dragOffset,
      child: GestureDetector(
        onHorizontalDragStart: isEnabled
            ? (_) {
                _didDrag = false;
              }
            : null,
        onHorizontalDragUpdate: isEnabled
            ? (details) {
                _didDrag = true;
                widget.onHorizontalDragUpdate?.call(details);
              }
            : null,
        onHorizontalDragEnd: isEnabled
            ? (details) {
                widget.onHorizontalDragEnd?.call(details);
                _didDrag = false;
              }
            : null,
        onTapDown: isEnabled ? (_) => _controller.forward() : null,
        onTapUp: isEnabled
            ? (_) {
                _controller.reverse();
                if (!_didDrag) {
                  widget.onTap?.call();
                }
              }
            : null,
        onTapCancel: isEnabled ? () => _controller.reverse() : null,
        child: AnimatedBuilder(
        animation: _scale,
        builder: (context, child) =>
            Transform.scale(scale: _scale.value, child: child),
        child: Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: widget.backgroundColor,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.18),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Icon(
            widget.icon,
            color: isEnabled
                ? widget.iconColor
                : widget.iconColor.withValues(alpha: 0.35),
            size: widget.iconSize,
          ),
        ),
      ),
      ),
    );
  }
}
