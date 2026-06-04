import 'package:flutter/material.dart';

import 'listing_image_fallback.dart';
import 'network_cover_image.dart';

/// Square image picker preview for company logos and job listing photos.
class ListingImageUploadTile extends StatelessWidget {
  const ListingImageUploadTile({
    required this.label,
    required this.imageUrl,
    required this.isUploading,
    required this.uploadProgress,
    required this.onPick,
    required this.onRemove,
    this.hint,
    this.fallbackLabel,
    this.useEmployerDarkStyle = false,
    super.key,
  });

  final String label;
  final String imageUrl;
  final bool isUploading;
  final double uploadProgress;
  final VoidCallback onPick;
  final VoidCallback onRemove;
  final String? hint;
  final String? fallbackLabel;
  final bool useEmployerDarkStyle;

  @override
  Widget build(BuildContext context) {
    final hasImage = imageUrl.trim().isNotEmpty;
    final avatarLabel = (fallbackLabel ?? label).trim();
    final labelStyle = TextStyle(
      fontWeight: FontWeight.w600,
      color: useEmployerDarkStyle ? const Color(0xFFF1F5F9) : null,
    );
    final hintStyle = TextStyle(
      fontSize: 12,
      height: 1.35,
      color: useEmployerDarkStyle
          ? const Color(0xFF94A3B8)
          : Theme.of(context).colorScheme.onSurfaceVariant,
    );
    final previewBg = useEmployerDarkStyle
        ? const Color(0xFF151A26)
        : Theme.of(context).colorScheme.surfaceVariant;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (label.trim().isNotEmpty) ...[
          Text(
            label,
            style: useEmployerDarkStyle
                ? labelStyle
                : Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
          ),
          if (hint != null && hint!.trim().isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(hint!, style: hintStyle),
          ],
          const SizedBox(height: 10),
        ],
        AspectRatio(
          aspectRatio: 16 / 10,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: ColoredBox(
                  color: previewBg,
                  child: hasImage
                      ? NetworkCoverImage(
                          url: imageUrl.trim(),
                          alignment: Alignment.center,
                          errorPlaceholder:
                              ListingImageFallback(label: avatarLabel),
                        )
                      : ListingImageFallback(label: avatarLabel),
                ),
              ),
              if (isUploading)
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: ColoredBox(
                    color: Colors.black.withValues(alpha: 0.45),
                    child: Center(
                      child: SizedBox(
                        width: 36,
                        height: 36,
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          value: uploadProgress > 0 ? uploadProgress : null,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: isUploading ? null : onPick,
              style: useEmployerDarkStyle
                  ? OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF34D399),
                      side: BorderSide(
                        color: const Color(0xFF34D399).withValues(alpha: 0.55),
                      ),
                    )
                  : null,
              icon: const Icon(Icons.photo_camera_outlined),
              label: Text(hasImage ? 'Replace photo' : 'Add photo'),
            ),
            if (hasImage)
              TextButton.icon(
                onPressed: isUploading ? null : onRemove,
                style: useEmployerDarkStyle
                    ? TextButton.styleFrom(
                        foregroundColor: const Color(0xFF94A3B8),
                      )
                    : null,
                icon: const Icon(Icons.delete_outline),
                label: const Text('Remove'),
              ),
          ],
        ),
      ],
    );
  }
}
