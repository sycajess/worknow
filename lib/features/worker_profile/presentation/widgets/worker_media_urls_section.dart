import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import '../../../../core/media/showcase_video_preview.dart';
import 'worker_profile_section_card.dart';

class WorkerMediaUrlsSection extends StatelessWidget {
  const WorkerMediaUrlsSection({
    required this.photoUrl,
    required this.videoUrl,
    required this.photoUploadProgress,
    required this.videoUploadProgress,
    required this.isUploadingPhoto,
    required this.isUploadingVideo,
    required this.onPickPhoto,
    required this.onPickVideo,
    required this.onRemovePhoto,
    required this.onRemoveVideo,
    this.errorMessage,
    super.key,
  });

  final String photoUrl;
  final String videoUrl;
  final double photoUploadProgress;
  final double videoUploadProgress;
  final bool isUploadingPhoto;
  final bool isUploadingVideo;
  final VoidCallback onPickPhoto;
  final VoidCallback onPickVideo;
  final VoidCallback onRemovePhoto;
  final VoidCallback onRemoveVideo;
  final String? errorMessage;

  @override
  Widget build(BuildContext context) {
    return WorkerProfileSectionCard(
      title: 'Profile media',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _MediaUploadTile(
            label: 'Profile photo',
            url: photoUrl,
            isImagePreview: true,
            isUploading: isUploadingPhoto,
            progress: photoUploadProgress,
            onPick: onPickPhoto,
            onRemove: onRemovePhoto,
          ),
          const SizedBox(height: 10),
          _MediaUploadTile(
            label: 'Intro video',
            url: videoUrl,
            isUploading: isUploadingVideo,
            progress: videoUploadProgress,
            onPick: onPickVideo,
            onRemove: onRemoveVideo,
          ),
          if (errorMessage != null && errorMessage!.trim().isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              errorMessage!,
              style: TextStyle(
                color: Theme.of(context).colorScheme.error,
                fontSize: 12,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _MediaUploadTile extends StatelessWidget {
  const _MediaUploadTile({
    required this.label,
    required this.url,
    required this.isUploading,
    required this.progress,
    required this.onPick,
    required this.onRemove,
    this.isImagePreview = false,
  });

  final String label;
  final String url;
  final bool isUploading;
  final double progress;
  final VoidCallback onPick;
  final VoidCallback onRemove;
  final bool isImagePreview;

  @override
  Widget build(BuildContext context) {
    final hasMedia = url.trim().isNotEmpty;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        if (isUploading) ...[
          LinearProgressIndicator(value: progress == 0 ? null : progress),
          const SizedBox(height: 6),
          Text('${(progress * 100).toStringAsFixed(0)}% uploaded'),
        ] else if (hasMedia && isImagePreview) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: AspectRatio(
              aspectRatio: 1,
              child: Image.network(
                url.trim(),
                fit: BoxFit.cover,
                webHtmlElementStrategy: kIsWeb
                    ? WebHtmlElementStrategy.prefer
                    : WebHtmlElementStrategy.never,
                errorBuilder: (_, _, _) => const ColoredBox(
                  color: Color(0xFFF1F5F9),
                  child: Center(child: Icon(Icons.broken_image_outlined)),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
        ] else if (hasMedia) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ShowcaseVideoPreview(
                    videoUrl: url.trim(),
                    fit: BoxFit.cover,
                  ),
                  Container(
                    color: Colors.black.withValues(alpha: 0.25),
                    alignment: Alignment.center,
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.92),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.play_arrow_rounded,
                        size: 28,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
        Row(
          children: [
            OutlinedButton.icon(
              onPressed: isUploading ? null : onPick,
              icon: Icon(isImagePreview ? Icons.photo_camera_outlined : Icons.upload_file),
              label: Text(hasMedia ? 'Replace' : 'Upload'),
            ),
            const SizedBox(width: 8),
            if (hasMedia)
              TextButton.icon(
                onPressed: isUploading ? null : onRemove,
                icon: const Icon(Icons.delete_outline),
                label: const Text('Remove'),
              ),
          ],
        ),
      ],
    );
  }
}
