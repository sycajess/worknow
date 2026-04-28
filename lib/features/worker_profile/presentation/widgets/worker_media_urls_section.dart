import 'package:flutter/material.dart';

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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _MediaUploadTile(
            label: 'Profile photo',
            url: photoUrl,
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
  });

  final String label;
  final String url;
  final bool isUploading;
  final double progress;
  final VoidCallback onPick;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final hasMedia = url.trim().isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        if (isUploading) ...[
          LinearProgressIndicator(value: progress == 0 ? null : progress),
          const SizedBox(height: 6),
          Text('${(progress * 100).toStringAsFixed(0)}% uploaded'),
        ] else if (hasMedia) ...[
          Text(
            url,
            style: Theme.of(context).textTheme.bodySmall,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 6),
        ],
        Row(
          children: [
            OutlinedButton.icon(
              onPressed: isUploading ? null : onPick,
              icon: const Icon(Icons.upload_file),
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
