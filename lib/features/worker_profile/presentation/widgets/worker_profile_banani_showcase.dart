import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/user_safe_error.dart';
import '../../../../core/media/showcase_video_preview.dart';
import '../../../../core/ui/worknow_snackbar.dart';
import '../../domain/models/worker_profile.dart';
import '../../domain/worker_showcase_limits.dart';
import '../providers/worker_profile_showcase_upload_provider.dart';
import '../theme/worker_profile_summary_theme.dart';
import 'profile_photo_source_sheet.dart';

/// Banani worker gallery — icon placeholders, Firebase Storage uploads.
class WorkerProfileBananiShowcase extends ConsumerWidget {
  const WorkerProfileBananiShowcase({
    required this.profile,
    super.key,
  });

  final WorkerProfile profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final upload = ref.watch(workerProfileShowcaseUploadProvider);
    final photos = profile.showcasePhotoUrls;
    final filledPhotos = photos.where((u) => u.trim().isNotEmpty).length;
    final videos = profile.showcaseVideoUrls.isNotEmpty
        ? profile.showcaseVideoUrls
        : (profile.videoUrl?.trim().isNotEmpty == true
              ? <String>[profile.videoUrl!.trim()]
              : const <String>[]);
    final videoPosters = profile.showcaseVideoPosterUrls;
    final filledVideos = videos.where((u) => u.trim().isNotEmpty).length;

    Future<void> pickPhoto(int slot) async {
      final action = await showProfilePhotoSourceSheet(context, allowRemove: false);
      if (action == null || !context.mounted) return;
      final source = imageSourceForAction(action);
      if (source == null) return;
      try {
        final ok = await ref
            .read(workerProfileShowcaseUploadProvider.notifier)
            .uploadPhotoAtSlot(slot, source);
        if (!ok && context.mounted) {
          WorkNowSnackBar.show(
            context,
            'Could not upload photo.',
            variant: WorkNowSnackBarVariant.error,
          );
        }
      } catch (e, stackTrace) {
        if (context.mounted) {
          WorkNowSnackBar.show(
            context,
            userSafeErrorMessage(
              fallbackMessage: 'Could not upload photo. Please try again.',
              context: 'worker_showcase_photo_upload',
              error: e,
              stackTrace: stackTrace,
            ),
            variant: WorkNowSnackBarVariant.error,
          );
        }
      }
    }

    Future<void> pickVideo(int slot) async {
      final action = await showProfilePhotoSourceSheet(context, allowRemove: false);
      if (action == null || !context.mounted) return;
      final source = imageSourceForAction(action);
      if (source == null) return;
      try {
        final ok = await ref
            .read(workerProfileShowcaseUploadProvider.notifier)
            .uploadVideoAtSlot(slot, source);
        if (!ok && context.mounted) {
          WorkNowSnackBar.show(
            context,
            'Could not upload video.',
            variant: WorkNowSnackBarVariant.error,
          );
        }
      } catch (e, stackTrace) {
        if (context.mounted) {
          WorkNowSnackBar.show(
            context,
            userSafeErrorMessage(
              fallbackMessage: 'Could not upload video. Please try again.',
              context: 'worker_showcase_video_upload',
              error: e,
              stackTrace: stackTrace,
            ),
            variant: WorkNowSnackBarVariant.error,
          );
        }
      }
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: WorkerProfileDarkTheme.cardSurface.withValues(alpha: 0.6),
        border: const Border(
          top: BorderSide(color: WorkerProfileDarkTheme.borderSubtle),
          bottom: BorderSide(color: WorkerProfileDarkTheme.borderSubtle),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'My Hospitality Showcase',
            style: TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'PHOTOS ($filledPhotos/$kWorkerShowcasePhotoSlots)',
            style: const TextStyle(
              color: WorkerProfileDarkTheme.textMuted,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 8),
          LayoutBuilder(
            builder: (context, constraints) {
              const gap = 8.0;
              const cols = 3;
              final cell =
                  ((constraints.maxWidth - gap * (cols - 1)) / cols).floorToDouble();
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: List.generate(kWorkerShowcasePhotoSlots, (i) {
                  final url = i < photos.length ? photos[i].trim() : '';
                  final busy =
                      upload.isUploadingPhoto && upload.uploadingPhotoSlot == i;
                  return _MediaSlot(
                    width: cell,
                    height: cell,
                    imageUrl: url.isNotEmpty ? url : null,
                    emptyIcon: Icons.add_photo_alternate_outlined,
                    isVideo: false,
                    isBusy: busy,
                    onTap: upload.isUploadingPhoto
                        ? null
                        : () {
                            final target =
                                i < photos.length ? i : photos.length;
                            if (target < kWorkerShowcasePhotoSlots) {
                              pickPhoto(target);
                            }
                          },
                  );
                }),
              );
            },
          ),
          const SizedBox(height: 16),
          Text(
            'VIDEO ($filledVideos/$kWorkerShowcaseVideoSlots)',
            style: const TextStyle(
              color: WorkerProfileDarkTheme.textMuted,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 8),
          LayoutBuilder(
            builder: (context, constraints) {
              const gap = 8.0;
              const cols = 3;
              final cell =
                  ((constraints.maxWidth - gap * (cols - 1)) / cols).floorToDouble();
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: List.generate(kWorkerShowcaseVideoSlots, (i) {
                  final url = i < videos.length ? videos[i].trim() : '';
                  final poster = i < videoPosters.length
                      ? videoPosters[i].trim()
                      : '';
                  final busy = upload.isUploadingVideo &&
                      upload.uploadingVideoSlot == i;
                  return _MediaSlot(
                    width: cell,
                    height: cell,
                    imageUrl: url.isNotEmpty ? url : null,
                    posterUrl: poster.isNotEmpty ? poster : null,
                    emptyIcon: Icons.videocam_outlined,
                    isVideo: true,
                    isBusy: busy,
                    onTap: upload.isUploadingVideo
                        ? null
                        : () {
                            final target = i < videos.length ? i : videos.length;
                            if (target < kWorkerShowcaseVideoSlots) {
                              pickVideo(target);
                            }
                          },
                  );
                }),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _MediaSlot extends StatelessWidget {
  const _MediaSlot({
    required this.width,
    required this.height,
    required this.emptyIcon,
    required this.isVideo,
    this.imageUrl,
    this.posterUrl,
    this.isBusy = false,
    this.onTap,
  });

  final double width;
  final double height;
  final IconData emptyIcon;
  final bool isVideo;
  final String? imageUrl;
  final String? posterUrl;
  final bool isBusy;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final url = imageUrl;
    final hasMedia = url != null && url.isNotEmpty;

    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: width,
        height: height,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: WorkerProfileDarkTheme.divider,
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.45),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(2),
            child: ClipOval(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (hasMedia)
                    isVideo
                        ? ShowcaseVideoPreview(
                            videoUrl: url,
                            posterUrl: posterUrl,
                            fit: BoxFit.cover,
                          )
                        : Image.network(url, fit: BoxFit.cover)
                  else
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: WorkerProfileDarkTheme.cardElevated,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: WorkerProfileDarkTheme.borderSubtle,
                          width: 1.5,
                        ),
                      ),
                      child: Center(
                        child: Icon(
                          emptyIcon,
                          size: 32,
                          color: WorkerProfileDarkTheme.textMuted,
                        ),
                      ),
                    ),
                  if (isVideo && hasMedia)
                    Container(
                      color: Colors.black.withValues(alpha: 0.35),
                      alignment: Alignment.center,
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.9),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.play_arrow_rounded,
                          size: 20,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  if (isBusy)
                    Container(
                      color: Colors.black.withValues(alpha: 0.5),
                      child: const Center(
                        child: SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: WorkerProfileDarkTheme.accentGold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
