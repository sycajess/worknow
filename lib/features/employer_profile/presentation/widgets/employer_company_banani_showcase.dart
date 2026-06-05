import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';



import '../../../../core/logging/app_logger.dart';
import '../../../../core/media/showcase_video_preview.dart';
import '../../../../core/ui/worknow_snackbar.dart';

import '../../domain/models/employer_profile.dart';

import '../../../worker_profile/domain/worker_showcase_limits.dart';

import '../../../worker_profile/presentation/theme/worker_profile_summary_theme.dart';

import '../../../worker_profile/presentation/widgets/profile_photo_source_sheet.dart';

import '../providers/employer_company_showcase_upload_provider.dart';



/// Company venue gallery — 6 photos and 3 videos (aligned with worker profile).

class EmployerCompanyBananiShowcase extends ConsumerWidget {

  const EmployerCompanyBananiShowcase({

    required this.profile,

    super.key,

  });



  final EmployerProfile profile;



  @override

  Widget build(BuildContext context, WidgetRef ref) {

    final upload = ref.watch(employerCompanyShowcaseUploadProvider);

    final photos = profile.showcasePhotoUrls;

    final filledPhotos = photos.where((u) => u.trim().isNotEmpty).length;

    final videos = profile.showcaseVideoUrls;

    final filledVideos = videos.where((u) => u.trim().isNotEmpty).length;



    Future<void> pickPhoto(int slot) async {

      final action = await showProfilePhotoSourceSheet(context, allowRemove: false);

      if (action == null || !context.mounted) return;

      final source = imageSourceForAction(action);

      if (source == null) return;

      try {

        final ok = await ref

            .read(employerCompanyShowcaseUploadProvider.notifier)

            .uploadPhotoAtSlot(slot, source);

        if (!ok && context.mounted) {

          WorkNowSnackBar.show(

            context,

            'Could not upload photo.',

            variant: WorkNowSnackBarVariant.error,

          );

        }

      } catch (e, st) {

        appLogger.e('employer_showcase_photo_upload_failed', error: e, stackTrace: st);

        if (context.mounted) {

          WorkNowSnackBar.show(

            context,

            'Could not upload photo. Check your connection and try again.',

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

            .read(employerCompanyShowcaseUploadProvider.notifier)

            .uploadVideoAtSlot(slot, source);

        if (!ok && context.mounted) {

          WorkNowSnackBar.show(

            context,

            'Could not upload video.',

            variant: WorkNowSnackBarVariant.error,

          );

        }

      } catch (e, st) {

        appLogger.e('employer_showcase_video_upload_failed', error: e, stackTrace: st);

        if (context.mounted) {

          WorkNowSnackBar.show(

            context,

            'Could not upload video. Check your connection and try again.',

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

            'Our Workspace Gallery',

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

          _ShowcaseSlotGrid(

            slotCount: kWorkerShowcasePhotoSlots,

            gap: 8,

            builder: (i) {

              final url = i < photos.length ? photos[i].trim() : '';

              final busy =

                  upload.isUploadingPhoto && upload.uploadingPhotoSlot == i;

              return _MediaSlot(

                imageUrl: url.isNotEmpty ? url : null,

                emptyIcon: Icons.add_photo_alternate_outlined,

                isVideo: false,

                isBusy: busy,

                onTap: upload.isUploadingPhoto

                    ? null

                    : () {

                        final target = i < photos.length ? i : photos.length;

                        if (target < kWorkerShowcasePhotoSlots) {

                          pickPhoto(target);

                        }

                      },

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

          _ShowcaseSlotGrid(

            slotCount: kWorkerShowcaseVideoSlots,

            gap: 8,

            builder: (i) {

              final url = i < videos.length ? videos[i].trim() : '';

              final busy =

                  upload.isUploadingVideo && upload.uploadingVideoSlot == i;

              return _MediaSlot(

                imageUrl: url.isNotEmpty ? url : null,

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

            },

          ),

        ],

      ),

    );

  }

}



/// Three-column grid that uses [Expanded] so rows never overflow on narrow widths.

class _ShowcaseSlotGrid extends StatelessWidget {

  const _ShowcaseSlotGrid({

    required this.slotCount,

    required this.gap,

    required this.builder,

  });



  static const int _cols = 3;



  final int slotCount;

  final double gap;

  final Widget Function(int index) builder;



  @override

  Widget build(BuildContext context) {

    final rowCount = (slotCount / _cols).ceil();

    return Column(

      children: List.generate(rowCount, (row) {

        return Padding(

          padding: EdgeInsets.only(bottom: row < rowCount - 1 ? gap : 0),

          child: Row(

            children: List.generate(_cols, (col) {

              final index = row * _cols + col;

              return Expanded(

                child: Padding(

                  padding: EdgeInsets.only(right: col < _cols - 1 ? gap : 0),

                  child: AspectRatio(

                    aspectRatio: 1,

                    child: index < slotCount

                        ? builder(index)

                        : const SizedBox.shrink(),

                  ),

                ),

              );

            }),

          ),

        );

      }),

    );

  }

}



class _MediaSlot extends StatelessWidget {
  const _MediaSlot({
    required this.emptyIcon,
    required this.isVideo,
    this.imageUrl,
    this.isBusy = false,
    this.onTap,
  });

  final IconData emptyIcon;
  final bool isVideo;
  final String? imageUrl;
  final bool isBusy;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final url = imageUrl;
    final hasMedia = url != null && url.isNotEmpty;

    return GestureDetector(
      onTap: onTap,
      child: SizedBox.expand(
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
                        ? ShowcaseVideoPreview(videoUrl: url, fit: BoxFit.cover)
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


