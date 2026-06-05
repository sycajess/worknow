import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/job_taxonomy/job_taxonomy_providers.dart';
import '../../../../core/ui/app_tab_labels.dart';
import '../../../../core/ui/plain_tab_title.dart';
import '../../../../core/cache/worker_profile_memory_cache.dart';
import '../../../../core/errors/user_safe_error.dart';
import '../../../../core/ui/worknow_snackbar.dart';
import '../../../../core/firestore/firestore_get.dart';
import '../../../../core/ui/app_async_state.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../auth/presentation/providers/pending_sign_up_name_provider.dart';
import '../../domain/models/worker_profile.dart';
import '../../domain/ready_now_policy.dart';
import '../providers/worker_onboarding_prefill_provider.dart';
import '../providers/worker_profile_photo_provider.dart';
import '../providers/worker_profile_providers.dart';
import '../providers/worker_profile_resume_upload_provider.dart';
import '../services/worker_onboarding_profile_persist.dart';
import '../utils/worker_profile_document_display.dart';
import '../theme/worker_profile_summary_theme.dart';
import '../widgets/profile_avatar_editor.dart';
import '../widgets/worker_profile_banani_showcase.dart';
import '../widgets/worker_profile_video_poster_backfill_host.dart';
import '../widgets/worker_profile_quick_edit_sheet.dart';
import '../widgets/worker_profile_settings_sheet.dart';
import 'worker_profile_form_page.dart';

class WorkerProfileSummaryPage extends ConsumerWidget {
  const WorkerProfileSummaryPage({super.key});

  static const String routeName = 'worker-profile-summary';
  static const String routePath = '/worker/profile';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(workerProfileByCurrentUserProvider);
    final uid = ref.watch(authRepositoryProvider).getCurrentUser()?.uid;
    final cachedProfile =
        uid != null ? WorkerProfileMemoryCache.instance.get(uid) : null;
    final prefill = ref.watch(workerOnboardingPrefillProvider);

    WorkerProfile? profileFromDraft(WorkerProfile? base) {
      if (uid == null) return base;
      WorkerOnboardingPrefill? draft = prefill;
      if (draft == null || !prefillHasSavableWorkerFields(draft)) {
        final pending = ref.watch(pendingSignUpNamePartsProvider);
        if (pending != null &&
            (pending.firstName.trim().isNotEmpty ||
                pending.lastName.trim().isNotEmpty)) {
          draft = WorkerOnboardingPrefill(
            firstName: pending.firstName,
            middleName: pending.middleName,
            lastName: pending.lastName,
            skillsInput: '',
            roleInterestsInput: '',
            availability: '',
            location: '',
          );
        }
      }
      if (draft == null || !prefillHasSavableWorkerFields(draft)) return base;
      final merged = workerProfileFromOnboardingPrefill(
        uid: uid,
        prefill: draft,
        existing: base,
      );
      return merged.displayName.trim().isEmpty ? base : merged;
    }

    void openEdit() => context.go(WorkerProfileFormPage.routePath);

    return Scaffold(
      backgroundColor: WorkerProfileDarkTheme.bgDeep,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _MyProfileTopBar(onEdit: openEdit),
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                gradient: WorkerProfileDarkTheme.pageBackground,
              ),
              child: profileAsync.when(
                loading: () {
                  final fallback =
                      profileFromDraft(cachedProfile) ?? cachedProfile;
                  if (fallback != null &&
                      fallback.displayName.trim().isNotEmpty) {
                    return _WorkerProfileBody(profile: fallback);
                  }
                  return const AppLoadingState();
                },
                error: (error, stackTrace) {
                  final fallback =
                      profileFromDraft(cachedProfile) ?? cachedProfile;
                  if (fallback != null &&
                      fallback.displayName.trim().isNotEmpty) {
                    return _WorkerProfileBody(profile: fallback);
                  }
                  return AppErrorState(
                    message: userSafeErrorMessage(
                      fallbackMessage: 'Unable to load profile right now.',
                      context: 'worker_profile_summary_load',
                      error: error,
                      stackTrace: stackTrace,
                    ),
                    onRetry: () =>
                        ref.invalidate(workerProfileByCurrentUserProvider),
                  );
                },
                data: (profile) {
                  final resolved = profileFromDraft(profile) ?? profile;
                  if (resolved == null ||
                      resolved.displayName.trim().isEmpty) {
                    return _NoProfileYet(onCreate: openEdit);
                  }
                  return _WorkerProfileBody(profile: resolved);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Main Body ────────────────────────────────────────────────────────────────

class _WorkerProfileBody extends ConsumerWidget {
  const _WorkerProfileBody({required this.profile});
  final WorkerProfile profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authRepositoryProvider).getCurrentUser();
    final photoUpload = ref.watch(workerProfilePhotoUploadProvider);

    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        _HeroSliver(profile: profile),
        SliverToBoxAdapter(
          child: WorkerProfileVideoPosterBackfillHost(
            profile: profile,
            child: WorkerProfileBananiShowcase(profile: profile),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 120),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              const SizedBox(height: 20),
              if (photoUpload.errorMessage != null) ...[
                _PhotoUploadErrorBanner(message: photoUpload.errorMessage!),
                const SizedBox(height: 12),
              ],
              // TODO(launch): Re-enable Ready to Work Now — required post-launch.
              // _ReadyNowSection(profile: profile),
              // const SizedBox(height: 16),
              _SkillsSection(profile: profile),
              const SizedBox(height: 16),
              _AvailabilitySection(profile: profile),
              const SizedBox(height: 16),
              _LocationSection(profile: profile),
              const SizedBox(height: 16),
              _ResumeSection(profile: profile),
              const SizedBox(height: 16),
              _RatingsSection(uid: user?.uid ?? profile.uid),
              const SizedBox(height: 16),
              _SettingsSection(profile: profile),
            ]),
          ),
        ),
      ],
    );
  }
}

// ─── Page header (always visible on Profile tab) ─────────────────────────────

class _MyProfileTopBar extends StatelessWidget {
  const _MyProfileTopBar({required this.onEdit});

  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: WorkerProfileDarkTheme.cardSurface,
        border: Border(bottom: BorderSide(color: WorkerProfileDarkTheme.borderSubtle)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: Row(
            children: [
              Text(
                PlainTabTitle.display(AppTabLabels.workerMyProfile),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                ),
              ),
              const Spacer(),
              Material(
                color: WorkerProfileDarkTheme.editActionSurface,
                borderRadius: BorderRadius.circular(20),
                child: InkWell(
                  onTap: onEdit,
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: WorkerProfileDarkTheme.editActionBorder,
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.edit_rounded,
                          size: 14,
                          color: WorkerProfileDarkTheme.editAction,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Edit Profile',
                          style: TextStyle(
                            color: WorkerProfileDarkTheme.editAction,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Hero Sliver ──────────────────────────────────────────────────────────────

class _HeroSliver extends StatelessWidget {
  const _HeroSliver({required this.profile});
  final WorkerProfile profile;

  @override
  Widget build(BuildContext context) {
    final initials = profile.displayName.trim().isNotEmpty
        ? profile.displayName
              .trim()
              .split(' ')
              .map((w) => w[0].toUpperCase())
              .take(2)
              .join()
        : '?';
    final roleLine =
        profile.roleInterests.isNotEmpty ? profile.roleInterests.first.trim() : '';

    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: Column(
          children: [
            Builder(
              builder: (context) {
                final maxW = MediaQuery.sizeOf(context).width - 40;
                final side = maxW.clamp(0.0, 280.0);
                return Align(
                  alignment: Alignment.topCenter,
                  child: SizedBox(
                    width: side,
                    height: side,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        ProfileAvatarEditor(
                          photoUrl: profile.photoUrl,
                          initials: initials,
                          size: side,
                          showReadyBadge: false,
                        ),
                        // TODO(launch): Re-enable with Ready to Work Now post-launch.
                        // if (profile.isReadyNow)
                        //   Positioned(
                        //     top: 16,
                        //     right: 16,
                        //     child: Container(
                        //       padding: const EdgeInsets.symmetric(
                        //         horizontal: 10,
                        //         vertical: 4,
                        //       ),
                        //       decoration: BoxDecoration(
                        //         color: WorkerProfileDarkTheme.accentGold,
                        //         borderRadius: BorderRadius.circular(999),
                        //         boxShadow: [
                        //           BoxShadow(
                        //             color: Colors.black.withValues(alpha: 0.35),
                        //             blurRadius: 8,
                        //           ),
                        //         ],
                        //       ),
                        //       child: Row(
                        //         mainAxisSize: MainAxisSize.min,
                        //         children: [
                        //           Container(
                        //             width: 8,
                        //             height: 8,
                        //             decoration: const BoxDecoration(
                        //               color: WorkerProfileDarkTheme.accentEmerald,
                        //               shape: BoxShape.circle,
                        //             ),
                        //           ),
                        //           const SizedBox(width: 4),
                        //           const Text(
                        //             'LIVE NOW 🚀',
                        //             style: TextStyle(
                        //               color: Color(0xFF0D1117),
                        //               fontSize: 12,
                        //               fontWeight: FontWeight.w800,
                        //             ),
                        //           ),
                        //         ],
                        //       ),
                        //     ),
                        //   ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            Text(
              profile.displayName.isNotEmpty ? profile.displayName : 'Your Name',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.3,
              ),
            ),
            if (roleLine.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                roleLine,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: WorkerProfileDarkTheme.accentGold,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                ),
              ),
            ],
            if (profile.location.isNotEmpty) ...[
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    color: WorkerProfileDarkTheme.textMuted,
                    size: 12,
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      profile.location,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: WorkerProfileDarkTheme.textMuted,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ─── Section Card ─────────────────────────────────────────────────────────────

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.child,
    this.onEdit,
    this.editLabel,
    this.onTitleTap,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final Widget child;
  final VoidCallback? onEdit;
  final String? editLabel;
  final VoidCallback? onTitleTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: WorkerProfileDarkTheme.cardBorderGradient,
        boxShadow: WorkerProfileDarkTheme.cardShadow(iconColor),
      ),
      child: Container(
        margin: const EdgeInsets.all(1.4),
        decoration: BoxDecoration(
          color: WorkerProfileDarkTheme.cardSurface,
          borderRadius: BorderRadius.circular(18.6),
        ),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: WorkerProfileDarkTheme.tintedIconBox(iconColor),
                    child: Icon(icon, color: iconColor, size: 18),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: onTitleTap != null
                        ? Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: onTitleTap,
                              borderRadius: BorderRadius.circular(10),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 4),
                                child: Row(
                                  children: [
                                    Text(
                                      title,
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: WorkerProfileDarkTheme.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    const Icon(
                                      Icons.chevron_right_rounded,
                                      size: 20,
                                      color: WorkerProfileDarkTheme.textDim,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          )
                        : Text(
                            title,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: WorkerProfileDarkTheme.textPrimary,
                            ),
                          ),
                  ),
                  if (onEdit != null)
                    GestureDetector(
                      onTap: onEdit,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: WorkerProfileDarkTheme.editActionSurface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: WorkerProfileDarkTheme.editActionBorder,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.edit_rounded,
                              size: 12,
                              color: WorkerProfileDarkTheme.editAction,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              editLabel ?? 'Edit',
                              style: const TextStyle(
                                fontSize: 11,
                                color: WorkerProfileDarkTheme.editAction,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              child,
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Skills Section ───────────────────────────────────────────────────────────

class _SkillsSection extends ConsumerWidget {
  const _SkillsSection({required this.profile});
  final WorkerProfile profile;

  void _edit(BuildContext context, WidgetRef ref) {
    showWorkerProfileQuickEditSheet(
      context: context,
      ref: ref,
      profile: profile,
      field: WorkerProfileQuickEditField.skills,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _SectionCard(
      icon: Icons.psychology_rounded,
      iconColor: WorkerProfileDarkTheme.accentViolet,
      iconBg: WorkerProfileDarkTheme.cardElevated,
      title: 'Skills',
      onEdit: () => _edit(context, ref),
      child: profile.skills.isEmpty
          ? _EmptyHint(
              label: 'Add your skills so employers can find you',
              onTap: () => _edit(context, ref),
            )
          : Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(profile.skills.length, (i) {
                final gradient =
                    WorkerProfileDarkTheme.skillChipStyles.first.$2;
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: gradient,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: WorkerProfileDarkTheme.borderSubtle),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.2),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Text(
                    profile.skills[i],
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: WorkerProfileDarkTheme.textSecondary,
                    ),
                  ),
                );
              }),
            ),
    );
  }
}

// ─── Availability Section ─────────────────────────────────────────────────────

class _AvailabilitySection extends ConsumerWidget {
  const _AvailabilitySection({required this.profile});
  final WorkerProfile profile;

  void _edit(BuildContext context, WidgetRef ref) {
    showWorkerProfileQuickEditSheet(
      context: context,
      ref: ref,
      profile: profile,
      field: WorkerProfileQuickEditField.availability,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _SectionCard(
      icon: Icons.calendar_today_rounded,
      iconColor: WorkerProfileDarkTheme.accentCyan,
      iconBg: WorkerProfileDarkTheme.cardElevated,
      title: 'Availability',
      onEdit: () => _edit(context, ref),
      child: profile.availability.trim().isEmpty
          ? _EmptyHint(
              label: 'Set your available days and working hours',
              onTap: () => _edit(context, ref),
            )
          : Row(
              children: [
                const Icon(
                  Icons.access_time_rounded,
                  size: 16,
                  color: WorkerProfileDarkTheme.accentCyan,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    profile.availability,
                    style: const TextStyle(
                      fontSize: 14,
                      color: WorkerProfileDarkTheme.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

// ─── Location Section ─────────────────────────────────────────────────────────

class _LocationSection extends ConsumerWidget {
  const _LocationSection({required this.profile});
  final WorkerProfile profile;

  void _edit(BuildContext context, WidgetRef ref) {
    showWorkerProfileQuickEditSheet(
      context: context,
      ref: ref,
      profile: profile,
      field: WorkerProfileQuickEditField.location,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _SectionCard(
      icon: Icons.location_on_rounded,
      iconColor: WorkerProfileDarkTheme.accentPink,
      iconBg: WorkerProfileDarkTheme.cardElevated,
      title: 'Location',
      onEdit: () => _edit(context, ref),
      child: profile.location.trim().isEmpty
          ? _EmptyHint(
              label: 'Add your location for radius-based job matching',
              onTap: () => _edit(context, ref),
            )
          : Row(
              children: [
                const Icon(
                  Icons.place_rounded,
                  size: 16,
                  color: WorkerProfileDarkTheme.accentPink,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    profile.location,
                    style: const TextStyle(
                      fontSize: 14,
                      color: WorkerProfileDarkTheme.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

// ─── Resume Section ───────────────────────────────────────────────────────────

class _ResumeSection extends ConsumerWidget {
  const _ResumeSection({required this.profile});
  final WorkerProfile profile;

  List<String> _suggestedSkills(WidgetRef ref) {
    return ref
        .read(hospitalitySkillsProvider)
        .map((skill) => skill.label)
        .toList(growable: false);
  }

  Future<void> _replaceResume(
    BuildContext context,
    WidgetRef ref, {
    required bool reparseProfileFields,
  }) async {
    final result = await ref
        .read(workerProfileResumeUploadProvider.notifier)
        .pickAndUploadResume(
          reparseProfileFields: reparseProfileFields,
          suggestedSkills: _suggestedSkills(ref),
        );
    if (!context.mounted) return;
    final upload = ref.read(workerProfileResumeUploadProvider);
    if (result.success) {
      if (result.reparsedProfileFields && result.parsedFieldCount > 0) {
        context.showWorkNowSnackBar(
          'Resume replaced and ${result.parsedFieldCount} profile fields updated.',
          variant: WorkNowSnackBarVariant.success,
        );
      } else {
        context.showWorkNowSnackBar(
          'Resume updated on your profile.',
          variant: WorkNowSnackBarVariant.success,
        );
      }
      return;
    }
    if (upload.errorMessage != null) {
      context.showWorkNowSnackBar(
        upload.errorMessage!,
        variant: WorkNowSnackBarVariant.error,
      );
    }
  }

  Future<void> _openResume(BuildContext context) async {
    final doc = WorkerProfileDocumentDisplay.primaryResume(profile.documents);
    if (doc == null) return;
    final url = WorkerProfileDocumentDisplay.resumeUrl(doc);
    if (url == null) return;
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!context.mounted) return;
    if (!opened) {
      context.showWorkNowSnackBar(
        'Could not open resume.',
        variant: WorkNowSnackBarVariant.error,
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final upload = ref.watch(workerProfileResumeUploadProvider);
    final doc = WorkerProfileDocumentDisplay.primaryResume(profile.documents);
    final hasResume = doc != null;

    return _SectionCard(
      icon: Icons.description_rounded,
      iconColor: WorkerProfileDarkTheme.accentEmerald,
      iconBg: WorkerProfileDarkTheme.cardElevated,
      title: 'Resume / CV',
      editLabel: hasResume ? 'Replace' : 'Upload',
      onEdit: upload.isUploading
          ? null
          : () => _replaceResume(context, ref, reparseProfileFields: false),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (hasResume)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: WorkerProfileDarkTheme.cardElevated,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: WorkerProfileDarkTheme.accentEmerald
                      .withValues(alpha: 0.35),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: WorkerProfileDarkTheme.accentEmerald
                              .withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          WorkerProfileDocumentDisplay.fileExtensionLabel(doc),
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: WorkerProfileDarkTheme.accentEmerald,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              WorkerProfileDocumentDisplay.resumeName(doc),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: WorkerProfileDarkTheme.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${WorkerProfileDocumentDisplay.uploadedLabel(doc)} · ${WorkerProfileDocumentDisplay.sizeLabel(doc)}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: WorkerProfileDarkTheme.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.check_circle_rounded,
                        color: WorkerProfileDarkTheme.accentEmerald,
                        size: 22,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Your resume is saved on your profile and available to employers.',
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.35,
                      color: WorkerProfileDarkTheme.textMuted,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      if (WorkerProfileDocumentDisplay.resumeUrl(doc) !=
                          null) ...[
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: upload.isUploading
                                ? null
                                : () => _openResume(context),
                            icon: const Icon(Icons.open_in_new_rounded, size: 18),
                            label: const Text('View'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor:
                                  WorkerProfileDarkTheme.textPrimary,
                              side: BorderSide(
                                color: WorkerProfileDarkTheme.borderSubtle
                                    .withValues(alpha: 0.8),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 10),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: upload.isUploading
                              ? null
                              : () => _replaceResume(
                                    context,
                                    ref,
                                    reparseProfileFields: true,
                                  ),
                          icon: const Icon(Icons.auto_fix_high_rounded, size: 18),
                          label: const Text('Re-parse'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor:
                                WorkerProfileDarkTheme.accentEmerald,
                            side: BorderSide(
                              color: WorkerProfileDarkTheme.accentEmerald
                                  .withValues(alpha: 0.55),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            )
          else
            GestureDetector(
              onTap: upload.isUploading
                  ? null
                  : () => _replaceResume(
                        context,
                        ref,
                        reparseProfileFields: true,
                      ),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      WorkerProfileDarkTheme.accentEmerald
                          .withValues(alpha: 0.2),
                      WorkerProfileDarkTheme.cardElevated,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: WorkerProfileDarkTheme.accentEmerald
                        .withValues(alpha: 0.55),
                  ),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.cloud_upload_rounded,
                      color: WorkerProfileDarkTheme.accentEmerald,
                      size: 22,
                    ),
                    SizedBox(width: 10),
                    Text(
                      'Upload Resume / CV (Optional)',
                      style: TextStyle(
                        fontSize: 13,
                        color: WorkerProfileDarkTheme.accentEmerald,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (upload.isUploading) ...[
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: upload.progress > 0 ? upload.progress : null,
              minHeight: 6,
              borderRadius: BorderRadius.circular(4),
              color: WorkerProfileDarkTheme.accentEmerald,
              backgroundColor: WorkerProfileDarkTheme.cardElevated,
            ),
            const SizedBox(height: 6),
            Text(
              upload.progress > 0
                  ? 'Uploading… ${(upload.progress * 100).round()}%'
                  : 'Preparing upload…',
              style: const TextStyle(
                fontSize: 12,
                color: WorkerProfileDarkTheme.textMuted,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ─── Ready Now Section (disabled until post-launch) ───────────────────────────

// TODO(launch): Uncomment _ReadyNowSection in profile list when feature ships.
// ignore: unused_element
class _ReadyNowSection extends StatelessWidget {
  const _ReadyNowSection({required this.profile});
  final WorkerProfile profile;

  @override
  Widget build(BuildContext context) {
    // TODO(launch): Re-enable Ready to Work Now toggle card post-launch.
    // return _ReadyNowToggleCard(profile: profile);
    return const SizedBox.shrink();
  }
}

// ─── Ratings Section ──────────────────────────────────────────────────────────

class _RatingsSection extends ConsumerWidget {
  const _RatingsSection({required this.uid});
  final String uid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final firestore = ref.watch(firebaseFirestoreProvider);

    return _SectionCard(
      icon: Icons.star_rounded,
      iconColor: WorkerProfileDarkTheme.accentGold,
      iconBg: WorkerProfileDarkTheme.cardElevated,
      title: 'Ratings & Reviews',
      child: FutureBuilder<QuerySnapshot<Map<String, dynamic>>>(
        future: firestoreQueryOnce(
          firestore
              .collection('ratings')
              .where('rateeUid', isEqualTo: uid)
              .limit(25),
        ),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: WorkerProfileDarkTheme.accentGold,
                ),
              ),
            );
          }

          if (snapshot.hasError) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text(
                'Reviews could not be loaded right now.',
                textAlign: TextAlign.start,
                style: TextStyle(
                  fontSize: 13,
                  color: WorkerProfileDarkTheme.textMuted,
                ),
              ),
            );
          }

          final allDocs = snapshot.data?.docs ?? const [];
          final sortedDocs = List<QueryDocumentSnapshot<Map<String, dynamic>>>.from(
            allDocs,
          )..sort((a, b) {
              DateTime? at(Map<String, dynamic> data) {
                final raw = data['createdAt'];
                if (raw is Timestamp) return raw.toDate();
                if (raw is DateTime) return raw;
                return null;
              }

              final aAt = at(a.data());
              final bAt = at(b.data());
              if (aAt == null && bAt == null) return 0;
              if (aAt == null) return 1;
              if (bAt == null) return -1;
              return bAt.compareTo(aAt);
            });
          final docs = sortedDocs.take(5).toList(growable: false);

          if (allDocs.isEmpty) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.star_border_rounded,
                  size: 48,
                  color: WorkerProfileDarkTheme.accentGold.withValues(alpha: 0.5),
                ),
                const SizedBox(height: 8),
                const Text(
                  'No reviews yet',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: WorkerProfileDarkTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Reviews from employers appear here after completed work',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    color: WorkerProfileDarkTheme.textMuted,
                  ),
                ),
              ],
            );
          }

          double avg = 0;
          for (final doc in allDocs) {
            avg += ((doc.data()['score'] as num?) ?? 0).toDouble();
          }
          avg = avg / allDocs.length;

          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Average
              Row(
                children: [
                  Text(
                    avg.toStringAsFixed(1),
                    style: const TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.w900,
                      color: WorkerProfileDarkTheme.accentGold,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _StarRow(rating: avg),
                      Text(
                        '${allDocs.length} review${allDocs.length == 1 ? '' : 's'}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: WorkerProfileDarkTheme.textMuted,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Divider(height: 1, color: WorkerProfileDarkTheme.divider),
              const SizedBox(height: 14),
              ...docs.map((doc) => _ReviewTile(data: doc.data())),
            ],
          );
        },
      ),
    );
  }
}

class _StarRow extends StatelessWidget {
  const _StarRow({required this.rating});
  final double rating;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        final filled = i < rating.floor();
        final half =
            !filled && i < rating.ceil() && (rating - rating.floor()) >= 0.5;
        return Icon(
          filled
              ? Icons.star_rounded
              : half
              ? Icons.star_half_rounded
              : Icons.star_outline_rounded,
          color: WorkerProfileDarkTheme.accentGold,
          size: 16,
        );
      }),
    );
  }
}

class _ReviewTile extends StatelessWidget {
  const _ReviewTile({required this.data});
  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final score = ((data['score'] as num?) ?? 0).toInt();
    final review = (data['reviewText'] as String?) ?? '';
    final raterUid = (data['raterUid'] as String?) ?? '';
    final short = raterUid.length >= 6 ? raterUid.substring(0, 6) : raterUid;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  WorkerProfileDarkTheme.accentBlue,
                  WorkerProfileDarkTheme.accentViolet,
                ],
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(
                short.toUpperCase(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _StarRow(rating: score.toDouble()),
                    const SizedBox(width: 6),
                    Text(
                      '$score/5',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: WorkerProfileDarkTheme.textMuted,
                      ),
                    ),
                  ],
                ),
                if (review.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    review,
                    style: const TextStyle(
                      fontSize: 13,
                      color: WorkerProfileDarkTheme.textSecondary,
                      height: 1.4,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Settings Section ─────────────────────────────────────────────────────────

class _SettingsSection extends ConsumerStatefulWidget {
  const _SettingsSection({required this.profile});
  final WorkerProfile profile;

  @override
  ConsumerState<_SettingsSection> createState() => _SettingsSectionState();
}

class _SettingsSectionState extends ConsumerState<_SettingsSection> {
  void _openSettings() {
    showWorkerProfileSettingsSheet(context, ref);
  }

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      icon: Icons.settings_rounded,
      iconColor: WorkerProfileDarkTheme.textMuted,
      iconBg: WorkerProfileDarkTheme.cardElevated,
      title: 'Settings',
      onTitleTap: _openSettings,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _openSettings,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'Account & preferences',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: WorkerProfileDarkTheme.textPrimary,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Edit profile, notifications, sign out',
                        style: TextStyle(
                          fontSize: 12,
                          color: WorkerProfileDarkTheme.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: WorkerProfileDarkTheme.textDim,
                  size: 22,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Empty Hint ───────────────────────────────────────────────────────────────

class _EmptyHint extends StatelessWidget {
  const _EmptyHint({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
          Icon(
            Icons.add_circle_outline_rounded,
            color: WorkerProfileDarkTheme.accentBlue.withValues(alpha: 0.9),
            size: 16,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color: WorkerProfileDarkTheme.accentBlue.withValues(alpha: 0.95),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Ready Now Toggle Card ────────────────────────────────────────────────────

class _ReadyNowPerkChip extends StatelessWidget {
  const _ReadyNowPerkChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.white),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReadyNowEligibilityHint extends StatelessWidget {
  const _ReadyNowEligibilityHint({required this.profile});

  final WorkerProfile profile;

  @override
  Widget build(BuildContext context) {
    final items = <(IconData, String, bool)>[
      (Icons.person_outline_rounded, 'Name', profile.displayName.trim().isNotEmpty),
      (Icons.build_outlined, 'Skills', profile.skills.isNotEmpty),
      (Icons.access_time_rounded, 'Availability', profile.availability.trim().isNotEmpty),
      (Icons.location_on_outlined, 'Location', profile.location.trim().isNotEmpty),
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Complete to unlock',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.85),
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: 8),
          ...items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  Icon(
                    item.$3 ? Icons.check_circle_rounded : Icons.circle_outlined,
                    size: 16,
                    color: item.$3
                        ? const Color(0xFFBBF7D0)
                        : Colors.white.withValues(alpha: 0.45),
                  ),
                  const SizedBox(width: 8),
                  Icon(item.$1, size: 14, color: Colors.white.withValues(alpha: 0.7)),
                  const SizedBox(width: 6),
                  Text(
                    item.$2,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: item.$3 ? 0.95 : 0.65),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReadyNowMetaRow extends StatelessWidget {
  const _ReadyNowMetaRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 15, color: Colors.white.withValues(alpha: 0.75)),
        const SizedBox(width: 8),
        Text(
          '$label · ',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.75),
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _ReadyNowToggleCard extends ConsumerStatefulWidget {
  const _ReadyNowToggleCard({required this.profile});
  final WorkerProfile profile;

  @override
  ConsumerState<_ReadyNowToggleCard> createState() =>
      _ReadyNowToggleCardState();
}

class _ReadyNowToggleCardState extends ConsumerState<_ReadyNowToggleCard> {
  bool _isSaving = false;
  static const Duration _nearExpiryThreshold = Duration(hours: 6);

  @override
  void didUpdateWidget(covariant _ReadyNowToggleCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    final previous = oldWidget.profile;
    final current = widget.profile;
    final previousRemaining = _remaining(current: previous);
    final currentRemaining = _remaining(current: current);

    if (previous.isReadyNow && !current.isReadyNow) {
      _showInfo('Ready to Work Now has expired.');
      return;
    }
    if (current.isReadyNow &&
        currentRemaining != null &&
        currentRemaining <= _nearExpiryThreshold &&
        (previousRemaining == null ||
            previousRemaining > _nearExpiryThreshold)) {
      _showInfo('Ready to Work Now is nearing expiry.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = widget.profile;
    final eligible = _isEligible(profile);
    final active = profile.isReadyNow;
    final remaining = _remaining(current: profile);
    final progress = _expiryProgress(profile, remaining);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: (active ? WorkerProfileDarkTheme.accentGold : WorkerProfileDarkTheme.textMuted)
                .withValues(alpha: 0.24),
            blurRadius: 26,
            offset: const Offset(0, 12),
          ),
        ],
        gradient: active
            ? const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF047857),
                  WorkerProfileDarkTheme.accentGold,
                  Color(0xFF34D399),
                ],
              )
            : const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF1E293B),
                  Color(0xFF312E81),
                  Color(0xFF4F46E5),
                ],
              ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            Positioned(
              top: -36,
              right: -24,
              child: _glowOrb(Colors.white, 0.09, 110),
            ),
            Positioned(
              bottom: -44,
              left: -28,
              child: _glowOrb(const Color(0xFFFBBF24), 0.14, 96),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Icon(
                          active ? Icons.bolt_rounded : Icons.bolt_outlined,
                          color: Colors.white,
                          size: 30,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Expanded(
                                  child: Text(
                                    'Ready to Work Now',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -0.35,
                                    ),
                                  ),
                                ),
                                if (active)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(
                                        alpha: 0.22,
                                      ),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Container(
                                          width: 6,
                                          height: 6,
                                          decoration: const BoxDecoration(
                                            color: Color(0xFFBBF7D0),
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                        const SizedBox(width: 5),
                                        const Text(
                                          'LIVE',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 10,
                                            fontWeight: FontWeight.w800,
                                            letterSpacing: 0.7,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              active
                                  ? _priorityStatusText(profile)
                                  : eligible
                                  ? 'Boost your profile for 48 hours — employers see you as available now.'
                                  : 'Finish the sections below to unlock this visibility boost.',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.9),
                                fontSize: 13,
                                height: 1.45,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _ReadyNowPerkChip(
                        icon: Icons.trending_up_rounded,
                        label: 'Higher in Discover',
                      ),
                      _ReadyNowPerkChip(
                        icon: Icons.visibility_rounded,
                        label: 'Available-now badge',
                      ),
                      _ReadyNowPerkChip(
                        icon: Icons.schedule_rounded,
                        label: '48-hour boost',
                      ),
                    ],
                  ),
                  if (active && progress != null) ...[
                    const SizedBox(height: 16),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 7,
                        backgroundColor: Colors.white.withValues(alpha: 0.22),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          Colors.white,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            active
                                ? 'You\'re shown as immediately available'
                                : 'Turn on when you can start soon',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.96),
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        if (_isSaving)
                          const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: Colors.white,
                            ),
                          )
                        else
                          Switch.adaptive(
                            value: active,
                            onChanged: eligible || active
                                ? (enabled) => _toggleReadyNow(
                                      enabled: enabled,
                                      profile: profile,
                                      eligible: eligible,
                                    )
                                : null,
                            activeThumbColor: Colors.white,
                            activeTrackColor: Colors.white.withValues(
                              alpha: 0.45,
                            ),
                            inactiveThumbColor: Colors.white,
                            inactiveTrackColor: Colors.white.withValues(
                              alpha: 0.28,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (!eligible && !active) ...[
                    const SizedBox(height: 12),
                    _ReadyNowEligibilityHint(profile: profile),
                  ],
                  if (profile.activatedAt != null && active) ...[
                    const SizedBox(height: 12),
                    _ReadyNowMetaRow(
                      icon: Icons.play_circle_outline_rounded,
                      label: 'Activated',
                      value: _formatDateTime(profile.activatedAt!),
                    ),
                  ],
                  if (profile.expiresAt != null && active) ...[
                    const SizedBox(height: 6),
                    _ReadyNowMetaRow(
                      icon: Icons.timer_outlined,
                      label: 'Expires',
                      value: _formatDateTime(profile.expiresAt!),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _glowOrb(Color color, double alpha, double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: alpha),
      ),
    );
  }

  double? _expiryProgress(WorkerProfile profile, Duration? remaining) {
    if (!profile.isReadyNow ||
        profile.activatedAt == null ||
        remaining == null) {
      return null;
    }
    if (remaining.isNegative) return 0;
    const window = ReadyNowPolicy.defaultWindow;
    return (remaining.inSeconds / window.inSeconds).clamp(0.0, 1.0);
  }

  bool _isEligible(WorkerProfile profile) {
    return profile.displayName.trim().isNotEmpty &&
        profile.skills.isNotEmpty &&
        profile.availability.trim().isNotEmpty &&
        profile.location.trim().isNotEmpty;
  }

  Future<void> _toggleReadyNow({
    required bool enabled,
    required WorkerProfile profile,
    required bool eligible,
  }) async {
    if (enabled && !eligible) {
      context.showWorkNowSnackBar(
        'Complete required fields before enabling Ready to Work Now.',
        variant: WorkNowSnackBarVariant.warning,
      );
      return;
    }

    final user = ref.read(authRepositoryProvider).getCurrentUser();
    if (user == null) return;

    setState(() => _isSaving = true);
    try {
      await ref
          .read(workerProfileRepositoryProvider)
          .setReadyNowStatus(uid: user.uid, enabled: enabled);
      ref.invalidate(workerProfileByCurrentUserProvider);
      if (!mounted) return;
      context.showWorkNowSnackBar(
        enabled
            ? 'Ready to Work Now enabled for 48 hours!'
            : 'Ready to Work Now disabled.',
        variant: enabled
            ? WorkNowSnackBarVariant.success
            : WorkNowSnackBarVariant.info,
      );
    } catch (error, stackTrace) {
      if (!mounted) return;
      userSafeErrorMessage(
        fallbackMessage: 'Could not update profile right now.',
        context: 'worker_profile_toggle_ready_now',
        error: error,
        stackTrace: stackTrace,
      );
      context.showWorkNowSnackBar(
        'Could not update right now.',
        variant: WorkNowSnackBarVariant.error,
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  String _formatDateTime(DateTime value) {
    final y = value.year.toString().padLeft(4, '0');
    final m = value.month.toString().padLeft(2, '0');
    final d = value.day.toString().padLeft(2, '0');
    final h = value.hour.toString().padLeft(2, '0');
    final mi = value.minute.toString().padLeft(2, '0');
    return '$d/$m/$y $h:$mi';
  }

  Duration? _remaining({required WorkerProfile current}) {
    if (!current.isReadyNow || current.expiresAt == null) return null;
    return current.expiresAt!.difference(DateTime.now());
  }

  String _priorityStatusText(WorkerProfile profile) {
    final remaining = _remaining(current: profile);
    if (!profile.isReadyNow) return 'Inactive';
    if (remaining == null || remaining.isNegative) return 'Expired';
    return '${_formatDuration(remaining)} remaining';
  }

  String _formatDuration(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60);
    return '${h}h ${m}m';
  }

  void _showInfo(String message) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.showWorkNowSnackBar(message);
    });
  }
}

class _PhotoUploadErrorBanner extends StatelessWidget {
  const _PhotoUploadErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF7F1D1D).withValues(alpha: 0.85),
            WorkerProfileDarkTheme.cardSurface,
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFF87171).withValues(alpha: 0.6)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline, color: Color(0xFFF87171), size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: Color(0xFFFECACA),
                fontSize: 13,
                height: 1.35,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NoProfileYet extends StatelessWidget {
  const _NoProfileYet({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    WorkerProfileDarkTheme.accentBlue.withValues(alpha: 0.35),
                    WorkerProfileDarkTheme.accentViolet.withValues(alpha: 0.25),
                  ],
                ),
                shape: BoxShape.circle,
                border: Border.all(
                  color: WorkerProfileDarkTheme.accentBlue.withValues(alpha: 0.5),
                ),
              ),
              child: const Icon(
                Icons.person_outline_rounded,
                size: 48,
                color: WorkerProfileDarkTheme.accentBlue,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'No profile yet',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: WorkerProfileDarkTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Add your name, skills, and availability so employers can find you.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: WorkerProfileDarkTheme.textMuted,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 24),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    WorkerProfileDarkTheme.accentBlue,
                    WorkerProfileDarkTheme.accentViolet,
                  ],
                ),
                borderRadius: BorderRadius.circular(14),
                boxShadow: WorkerProfileDarkTheme.cardShadow(
                  WorkerProfileDarkTheme.accentBlue,
                ),
              ),
              child: FilledButton.icon(
                onPressed: onCreate,
                icon: const Icon(Icons.edit_rounded),
                label: const Text('Set up profile'),
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
