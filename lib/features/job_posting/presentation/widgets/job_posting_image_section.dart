import 'package:flutter/material.dart';

import '../../../../core/media/listing_image_upload_tile.dart';
import 'job_posting_form_theme.dart';
import 'job_posting_section_card.dart';

class JobPostingImageSection extends StatelessWidget {
  const JobPostingImageSection({
    required this.imageUrl,
    required this.jobTitle,
    required this.isUploadingImage,
    required this.imageUploadProgress,
    required this.onPickImage,
    required this.onRemoveImage,
    this.imageErrorMessage,
    super.key,
  });

  final String imageUrl;
  final String jobTitle;
  final bool isUploadingImage;
  final double imageUploadProgress;
  final VoidCallback onPickImage;
  final VoidCallback onRemoveImage;
  final String? imageErrorMessage;

  @override
  Widget build(BuildContext context) {
    return JobPostingSectionCard(
      title: 'Swipe card photo',
      icon: Icons.photo_camera_rounded,
      iconColor: JobPostingFormTheme.accent,
      iconBg: const Color(0xFFE0F2FE),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _StyledUploadTile(
            imageUrl: imageUrl,
            jobTitle: jobTitle,
            isUploading: isUploadingImage,
            uploadProgress: imageUploadProgress,
            onPick: onPickImage,
            onRemove: onRemoveImage,
          ),
          if (imageErrorMessage != null && imageErrorMessage!.trim().isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              imageErrorMessage!,
              style: const TextStyle(
                color: Color(0xFFF87171),
                fontSize: 12,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Wraps [ListingImageUploadTile] labels for dark employer form theme.
class _StyledUploadTile extends StatelessWidget {
  const _StyledUploadTile({
    required this.imageUrl,
    required this.jobTitle,
    required this.isUploading,
    required this.uploadProgress,
    required this.onPick,
    required this.onRemove,
  });

  final String imageUrl;
  final String jobTitle;
  final bool isUploading;
  final double uploadProgress;
  final VoidCallback onPick;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        textTheme: Theme.of(context).textTheme.apply(
              bodyColor: JobPostingFormTheme.foreground,
              displayColor: JobPostingFormTheme.foreground,
            ),
      ),
      child: ListingImageUploadTile(
        label: '',
        imageUrl: imageUrl,
        fallbackLabel: jobTitle,
        isUploading: isUploading,
        uploadProgress: uploadProgress,
        onPick: onPick,
        onRemove: onRemove,
      ),
    );
  }
}
