import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import '../../../../core/theme/worknow_banani_palette.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/worker_profile_photo_provider.dart';
import 'profile_photo_source_sheet.dart';

/// Tappable profile avatar with gallery/camera upload.
class ProfileAvatarEditor extends ConsumerWidget {
  const ProfileAvatarEditor({
    required this.photoUrl,
    required this.initials,
    required this.size,
    this.height,
    this.showReadyBadge = false,
    this.borderRadius,
    super.key,
  });

  final String? photoUrl;
  final String initials;
  final double size;
  /// When set (with [borderRadius]), hero is a taller rounded square.
  final double? height;
  final bool showReadyBadge;
  /// When set, uses a rounded square (Banani profile hero) instead of a circle.
  final double? borderRadius;

  Future<void> _onTap(BuildContext context, WidgetRef ref) async {
    final upload = ref.read(workerProfilePhotoUploadProvider);
    final effectiveUrl = upload.optimisticPhotoUrl ?? photoUrl;
    final hasPhoto = upload.previewBytes != null ||
        (effectiveUrl != null && effectiveUrl.trim().isNotEmpty);
    final action = await showProfilePhotoSourceSheet(
      context,
      allowRemove: hasPhoto,
    );
    if (action == null || !context.mounted) return;

    final notifier = ref.read(workerProfilePhotoUploadProvider.notifier);
    if (action == ProfilePhotoSheetAction.remove) {
      await notifier.removePhoto();
      return;
    }

    final source = imageSourceForAction(action);
    if (source != null) {
      await notifier.pickAndSave(source);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final upload = ref.watch(workerProfilePhotoUploadProvider);
    final effectiveUrl = upload.optimisticPhotoUrl ?? photoUrl;
    final url = effectiveUrl?.trim();
    final hasRemotePhoto = url != null && url.isNotEmpty;
    final hasPreview = upload.previewBytes != null;
    final hasPhoto = hasPreview || hasRemotePhoto;
    final cacheSize = (size * MediaQuery.devicePixelRatioOf(context)).round();

    final boxHeight = height ?? size;
    final radius = borderRadius ?? size / 2;
    final isSquare = borderRadius != null;

    return GestureDetector(
      onTap: upload.isUploading ? null : () => _onTap(context, ref),
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.bottomRight,
        children: [
          Container(
            width: size,
            height: boxHeight,
            decoration: BoxDecoration(
              shape: isSquare ? BoxShape.rectangle : BoxShape.circle,
              borderRadius: isSquare ? BorderRadius.circular(radius) : null,
              gradient: hasPhoto
                  ? null
                  : const LinearGradient(
                      colors: [Color(0xFFFFD700), Color(0xFFFF6B35)],
                    ),
              border: Border.all(
                color: isSquare
                    ? const Color(0xFFF5C518)
                    : Colors.white,
                width: isSquare ? 2 : 3,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.25),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(radius),
              child: hasPreview
                  ? Image.memory(
                      upload.previewBytes!,
                      fit: BoxFit.cover,
                      width: size,
                      height: boxHeight,
                      gaplessPlayback: true,
                    )
                  : hasRemotePhoto
                      ? Image.network(
                          url,
                          fit: BoxFit.cover,
                          width: size,
                          height: boxHeight,
                          cacheWidth: cacheSize,
                          cacheHeight: cacheSize,
                          gaplessPlayback: true,
                          webHtmlElementStrategy: kIsWeb
                              ? WebHtmlElementStrategy.prefer
                              : WebHtmlElementStrategy.never,
                          errorBuilder: (_, _, _) =>
                              _Initials(initials: initials),
                        )
                      : _Initials(initials: initials),
            ),
          ),
          if (upload.isUploading)
            Positioned.fill(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(radius),
                child: ColoredBox(
                  color: Colors.black.withValues(alpha: 0.45),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: size * 0.35,
                          height: size * 0.35,
                          child: CircularProgressIndicator(
                            strokeWidth: 3,
                            value: upload.progress > 0 ? upload.progress : null,
                            color: Colors.white,
                          ),
                        ),
                        if (upload.progress > 0) ...[
                          const SizedBox(height: 6),
                          Text(
                            '${(upload.progress * 100).round()}%',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: WorkNowBananiPalette.primary,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: Icon(
                upload.isUploading
                    ? Icons.cloud_upload_rounded
                    : Icons.camera_alt_rounded,
                color: Colors.white,
                size: 16,
              ),
            ),
          ),
          if (showReadyBadge && !upload.isUploading)
            Positioned(
              left: 0,
              bottom: 4,
              child: Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: WorkNowBananiPalette.success,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: const Icon(
                  Icons.bolt,
                  color: Colors.white,
                  size: 12,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Initials extends StatelessWidget {
  const _Initials({required this.initials});

  final String initials;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF5B21B6),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: TextStyle(
          color: Colors.white,
          fontSize: initials.length > 1 ? 28 : 32,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
