import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/media/network_cover_image.dart';
import '../providers/chat_providers.dart';
import '../../data/services/chat_participant_avatar_resolver.dart';

/// Circular avatar for chat list rows (photo with letter fallback).
class ChatParticipantAvatar extends ConsumerWidget {
  const ChatParticipantAvatar({
    required this.params,
    required this.size,
    required this.letter,
    required this.fallbackColor,
    this.borderRadius,
    this.gradientRing,
    super.key,
  });

  final ChatParticipantParams params;
  final double size;
  final String letter;
  final Color fallbackColor;
  final BorderRadius? borderRadius;
  final List<Color>? gradientRing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final photoUrl = ref
        .watch(chatParticipantAvatarProvider(params))
        .valueOrNull
        ?.trim();

    final isCircle = borderRadius == null;
    final shape =
        borderRadius ?? BorderRadius.circular(size / 2);
    final inner = _buildInner(photoUrl, shape, isCircle);

    if (gradientRing == null || gradientRing!.length < 2) {
      return SizedBox(width: size, height: size, child: inner);
    }

    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: isCircle ? null : borderRadius,
        gradient: LinearGradient(
          colors: gradientRing!,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
          borderRadius: isCircle ? null : borderRadius,
          color: Colors.white,
        ),
        padding: const EdgeInsets.all(2),
        child: inner,
      ),
    );
  }

  Widget _buildInner(String? photoUrl, BorderRadius shape, bool isCircle) {
    final letterWidget = _letterAvatar(shape, isCircle);

    if (photoUrl == null || photoUrl.isEmpty) {
      return letterWidget;
    }

    return ClipRRect(
      borderRadius: shape,
      child: SizedBox.expand(
        child: NetworkCoverImage(
          url: photoUrl,
          alignment: Alignment.center,
          errorPlaceholder: letterWidget,
        ),
      ),
    );
  }

  Widget _letterAvatar(BorderRadius shape, bool isCircle) {
    return Container(
      decoration: BoxDecoration(
        shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: isCircle ? null : shape,
        gradient: LinearGradient(
          colors: [
            fallbackColor,
            fallbackColor.withValues(alpha: 0.7),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        letter.isNotEmpty ? letter[0].toUpperCase() : '?',
        style: TextStyle(
          color: Colors.white,
          fontSize: size * 0.38,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
