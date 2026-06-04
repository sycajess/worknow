import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/employer_ui_theme.dart';
import '../../../../core/theme/worknow_banani_palette.dart';
import '../../../../core/ui/app_tab_labels.dart';
import '../../../../core/ui/plain_tab_title.dart';
import '../../../../core/cache/employer_profile_memory_cache.dart';
import '../../../../core/errors/user_safe_error.dart';
import '../../../../core/ui/app_async_state.dart';
import '../../../../core/ui/worknow_snackbar.dart';
import '../controllers/auth_action_controller.dart';
import '../providers/auth_providers.dart';
import '../../../employer_profile/domain/models/employer_profile.dart';
import '../../../employer_profile/presentation/pages/employer_profile_form_page.dart';
import '../../../employer_profile/presentation/providers/employer_company_logo_upload_provider.dart';
import '../../../employer_profile/presentation/providers/employer_profile_providers.dart';
import '../../../worker_profile/presentation/widgets/profile_photo_source_sheet.dart';
import '../../../employer_profile/presentation/widgets/employer_company_banani_showcase.dart';
import '../../../employer_profile/presentation/widgets/employer_profile_field_edit_sheet.dart';
import '../../../employer_profile/presentation/widgets/employer_profile_settings_sheet.dart';
import '../../../job_posting/domain/models/job_posting.dart';
import '../../../job_posting/domain/models/job_posting_status.dart';
import '../../../job_posting/presentation/pages/job_posting_form_page.dart';
import '../../../job_posting/presentation/providers/job_posting_providers.dart';
import '../../../billing/presentation/widgets/employer_billing_summary_card.dart';
import '../../../job_posting/presentation/widgets/employer_job_status_sheet.dart';
import '../../../worker_profile/presentation/theme/worker_profile_summary_theme.dart';

class EmployerCompanyPage extends ConsumerWidget {
  const EmployerCompanyPage({super.key});

  static const String routeName = 'employer-company';
  static const String routePath = '/employer/company';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(employerProfileByCurrentUserProvider);
    final uid = ref.watch(authRepositoryProvider).getCurrentUser()?.uid;
    final cachedProfile =
        uid != null ? EmployerProfileMemoryCache.instance.get(uid) : null;

    return Scaffold(
      backgroundColor: WorkerProfileDarkTheme.bgDeep,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CompanyProfileTopBar(
            onEdit: () => context.go(EmployerProfileFormPage.routePath),
            onSignOut: () async {
              await ref.read(authActionControllerProvider.notifier).signOut();
            },
          ),
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                gradient: WorkerProfileDarkTheme.pageBackground,
              ),
              child: profileAsync.when(
        loading: () {
          if (cachedProfile != null) {
            return _EmployerProfileBody(profile: cachedProfile);
          }
          return const AppLoadingState();
        },
        error: (error, stackTrace) => AppErrorState(
          message: userSafeErrorMessage(
            fallbackMessage: 'Unable to load company profile right now.',
            context: 'employer_company_load',
            error: error,
            stackTrace: stackTrace,
          ),
          onRetry: () => ref.invalidate(employerProfileByCurrentUserProvider),
        ),
        data: (profile) {
          if (profile == null) {
            return AppEmptyState(
              message: 'No company profile yet.',
              retryLabel: 'Create company profile',
              onRetry: () => context.go(EmployerProfileFormPage.routePath),
            );
          }
          return _EmployerProfileBody(profile: profile);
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

class _EmployerProfileBody extends ConsumerWidget {
  const _EmployerProfileBody({required this.profile});
  final EmployerProfile profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authRepositoryProvider).getCurrentUser();

    final ownerUid = user?.uid ?? profile.uid;

    void editField(EmployerProfileEditableField field) {
      unawaited(
        _editEmployerProfileField(context, ref, profile, field),
      );
    }

    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        _HeroSliver(
          profile: profile,
          onEditLocation: () => editField(EmployerProfileEditableField.location),
          onEditCompanyName: () =>
              editField(EmployerProfileEditableField.companyName),
        ),
        SliverToBoxAdapter(
          child: EmployerCompanyBananiShowcase(profile: profile),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 120),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              const SizedBox(height: 20),
              _CompanyInfoSection(profile: profile, onEditField: editField),
              const SizedBox(height: 16),
              _LocationSection(profile: profile, onEditField: editField),
              const SizedBox(height: 16),
              _RatingsSection(uid: ownerUid),
              const SizedBox(height: 16),
              _ActiveJobsSection(uid: ownerUid),
              const SizedBox(height: 16),
              const EmployerBillingSummaryCard(),
              const SizedBox(height: 16),
              _SettingsSection(profile: profile),
            ]),
          ),
        ),
      ],
    );
  }
}

Future<void> _editEmployerProfileField(
  BuildContext context,
  WidgetRef ref,
  EmployerProfile profile,
  EmployerProfileEditableField field,
) async {
  final saved = await showEmployerProfileFieldEditSheet(
    context: context,
    ref: ref,
    profile: profile,
    field: field,
  );
  if (saved == true && context.mounted) {
    context.showWorkNowSnackBar(
      '${_fieldSavedMessage(field)} updated.',
      variant: WorkNowSnackBarVariant.success,
    );
  }
}

String _fieldSavedMessage(EmployerProfileEditableField field) {
  return switch (field) {
    EmployerProfileEditableField.companyName => 'Company name',
    EmployerProfileEditableField.location => 'Business location',
    EmployerProfileEditableField.description => 'Company description',
    EmployerProfileEditableField.contactName => 'Contact name',
    EmployerProfileEditableField.contactEmail => 'Contact email',
    EmployerProfileEditableField.contactPhone => 'Contact phone',
  };
}

// ─── Page header ─────────────────────────────────────────────────────────────

class _CompanyProfileTopBar extends StatelessWidget {
  const _CompanyProfileTopBar({required this.onEdit, required this.onSignOut});

  final VoidCallback onEdit;
  final Future<void> Function() onSignOut;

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
              Expanded(
                child: Text(
                  PlainTabTitle.display(AppTabLabels.employerCompanyProfile),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Material(
                color: EmployerUiTheme.editActionOnDark.withValues(alpha: 0.12),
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
                        color: EmployerUiTheme.editActionOnDark.withValues(alpha: 0.35),
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.edit_rounded,
                          size: 14,
                          color: EmployerUiTheme.editActionOnDark,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Edit Profile',
                          style: TextStyle(
                            color: EmployerUiTheme.editActionOnDark,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Material(
                color: Colors.white.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(20),
                child: InkWell(
                  onTap: () => unawaited(onSignOut()),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.2),
                      ),
                    ),
                    child: const Icon(
                      Icons.logout_rounded,
                      size: 16,
                      color: Color(0xFFFCA5A5),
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

class _HeroSliver extends ConsumerWidget {
  const _HeroSliver({
    required this.profile,
    required this.onEditLocation,
    required this.onEditCompanyName,
  });
  final EmployerProfile profile;
  final VoidCallback onEditLocation;
  final VoidCallback onEditCompanyName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final initials = profile.companyName.trim().isNotEmpty
        ? profile.companyName
              .trim()
              .split(' ')
              .map((w) => w[0].toUpperCase())
              .take(2)
              .join()
        : '?';

    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: Column(
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                final side = constraints.maxWidth.clamp(0.0, 280.0);
                return SizedBox(
                  width: side,
                  height: side,
                  child: _CompanyLogoAvatar(
                    logoUrl: profile.logoUrl,
                    initials: initials,
                    size: side,
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            GestureDetector(
              onTap: onEditCompanyName,
              child: Text(
                profile.companyName.isNotEmpty
                    ? profile.companyName
                    : 'Your Company',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.3,
                ),
              ),
            ),
            if (profile.location.isNotEmpty) ...[
              const SizedBox(height: 4),
              GestureDetector(
                onTap: onEditLocation,
                child: Row(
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
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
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
    this.onTitleTap,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final Widget child;
  final VoidCallback? onTitleTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: iconBg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: iconColor, size: 18),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: GestureDetector(
                    onTap: onTitleTap,
                    behavior: HitTestBehavior.opaque,
                    child: Text(
                      title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1E293B),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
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
    );
  }
}

// ─── Company Info Section ─────────────────────────────────────────────────────

class _CompanyInfoSection extends StatelessWidget {
  const _CompanyInfoSection({
    required this.profile,
    required this.onEditField,
  });
  final EmployerProfile profile;
  final void Function(EmployerProfileEditableField field) onEditField;

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      icon: Icons.business_rounded,
      iconColor: EmployerUiTheme.accent,
      iconBg: const Color(0xFFF5F3FF),
      title: 'Company Info',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (profile.description.isNotEmpty) ...[
            _TappableField(
              onTap: () => onEditField(EmployerProfileEditableField.description),
              child: Text(
                profile.description,
                style: const TextStyle(
                  fontSize: 14,
                  color: Color(0xFF475569),
                  height: 1.5,
                ),
              ),
            ),
            const SizedBox(height: 14),
            const Divider(height: 1, color: Color(0xFFF1F5F9)),
            const SizedBox(height: 14),
          ],
          if (profile.contactName.isNotEmpty)
            _InfoRow(
              icon: Icons.person_rounded,
              label: 'Contact',
              value: profile.contactName,
              onTap: () => onEditField(EmployerProfileEditableField.contactName),
            ),
          if (profile.contactEmail.isNotEmpty)
            _InfoRow(
              icon: Icons.email_rounded,
              label: 'Email',
              value: profile.contactEmail,
              onTap: () => onEditField(EmployerProfileEditableField.contactEmail),
            ),
          if (profile.contactPhone.isNotEmpty)
            _InfoRow(
              icon: Icons.phone_rounded,
              label: 'Phone',
              value: profile.contactPhone,
              onTap: () => onEditField(EmployerProfileEditableField.contactPhone),
            ),
          if (profile.description.isEmpty &&
              profile.contactName.isEmpty &&
              profile.contactEmail.isEmpty &&
              profile.contactPhone.isEmpty)
            _EmptyHint(
              label: 'Add company description and contact details',
              onTap: () => onEditField(EmployerProfileEditableField.description),
            ),
        ],
      ),
    );
  }
}

class _TappableField extends StatelessWidget {
  const _TappableField({required this.onTap, required this.child});
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: child,
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.onTap,
  });
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final row = Row(
      children: [
        Icon(icon, size: 15, color: const Color(0xFF94A3B8)),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF64748B),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontSize: 13, color: Color(0xFF1E293B)),
          ),
        ),
        if (onTap != null) ...[
          const SizedBox(width: 4),
          const Icon(Icons.edit_rounded, size: 14, color: EmployerUiTheme.editAction),
        ],
      ],
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: onTap == null
          ? row
          : Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(10),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: row,
                ),
              ),
            ),
    );
  }
}

// ─── Location Section ─────────────────────────────────────────────────────────

class _LocationSection extends StatelessWidget {
  const _LocationSection({
    required this.profile,
    required this.onEditField,
  });
  final EmployerProfile profile;
  final void Function(EmployerProfileEditableField field) onEditField;

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      icon: Icons.location_on_rounded,
      iconColor: EmployerUiTheme.accentMuted,
      iconBg: const Color(0xFFFDF2F8),
      title: 'Business Location',
      child: profile.location.trim().isEmpty
          ? _EmptyHint(
              label: 'Add your business location for candidate matching',
              onTap: () => onEditField(EmployerProfileEditableField.location),
            )
          : _TappableField(
              onTap: () => onEditField(EmployerProfileEditableField.location),
              child: Row(
                children: [
                  const Icon(
                    Icons.place_rounded,
                    size: 16,
                    color: Color(0xFF64748B),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      profile.location,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF1E293B),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.edit_rounded,
                    size: 14,
                    color: EmployerUiTheme.editAction,
                  ),
                ],
              ),
            ),
    );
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
      iconColor: const Color(0xFFF59E0B),
      iconBg: const Color(0xFFFEF3C7),
      title: 'Ratings & Reviews',
      child: FutureBuilder<List<QuerySnapshot<Map<String, dynamic>>>>(
        future: Future.wait([
          firestore
              .collection('ratings')
              .where('rateeUid', isEqualTo: uid)
              .get(),
          firestore
              .collection('ratings')
              .where('rateeUid', isEqualTo: uid)
              .orderBy('createdAt', descending: true)
              .limit(5)
              .get(),
        ]),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            );
          }

          final allDocs = snapshot.data?[0].docs ?? [];
          final docs = snapshot.data?[1].docs ?? [];

          if (allDocs.isEmpty) {
            return Column(
              children: const [
                Icon(
                  Icons.star_border_rounded,
                  size: 48,
                  color: Color(0xFFCBD5E1),
                ),
                SizedBox(height: 8),
                Text(
                  'No reviews yet',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF94A3B8),
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Reviews from workers appear here after completed shifts',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: Color(0xFFCBD5E1)),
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    avg.toStringAsFixed(1),
                    style: const TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF1E293B),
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
                          color: Color(0xFF94A3B8),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Divider(height: 1, color: Color(0xFFE2E8F0)),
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
          color: const Color(0xFFFBBF24),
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
                colors: [EmployerUiTheme.accent, EmployerUiTheme.accentMuted],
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
                    Flexible(child: _StarRow(rating: score.toDouble())),
                    const SizedBox(width: 6),
                    Text(
                      '$score/5',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF64748B),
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
                      color: Color(0xFF475569),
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

// ─── Active Jobs Section ──────────────────────────────────────────────────────

class _ActiveJobsSection extends ConsumerWidget {
  const _ActiveJobsSection({required this.uid});
  final String uid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final jobsAsync = ref.watch(employerJobPostingsProvider);

    return _SectionCard(
      icon: Icons.work_rounded,
      iconColor: EmployerUiTheme.accent,
      iconBg: const Color(0xFFE0F2FE),
      title: 'Your Jobs',
      child: jobsAsync.when(
        loading: () => const Center(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        ),
        error: (_, _) => const Text(
          'Unable to load jobs.',
          style: TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
        ),
        data: (allJobs) {
          final jobs = allJobs.take(5).toList(growable: false);

          if (jobs.isEmpty) {
            return Column(
              children: [
                const Icon(
                  Icons.work_outline_rounded,
                  size: 48,
                  color: Color(0xFFCBD5E1),
                ),
                const SizedBox(height: 8),
                const Text(
                  'No jobs posted yet',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF94A3B8),
                  ),
                ),
                const SizedBox(height: 12),
                GestureDetector(
                  onTap: () => context.go(JobPostingFormPage.routePath),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [EmployerUiTheme.accent, EmployerUiTheme.accentMuted],
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      '+ Post a Job',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              ],
            );
          }

          return Column(
            children: [
              ...jobs.map(
                (job) => _JobTile(
                  jobId: job.id,
                  data: _jobTileDataFromPosting(job),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Tap a closed job to open it again · Jobs tab for full list',
                style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                textAlign: TextAlign.center,
              ),
            ],
          );
        },
      ),
    );
  }
}

Map<String, dynamic> _jobTileDataFromPosting(JobPosting job) {
  return <String, dynamic>{
    'title': job.title,
    'status': job.status.value,
    'pay': job.pay,
    'role': job.role,
    'schedule': job.schedule,
    'location': job.location,
  };
}

class _JobTile extends StatelessWidget {
  const _JobTile({required this.jobId, required this.data});
  final String jobId;
  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final title = (data['title'] as String?) ?? 'Untitled Job';
    final status = JobPostingStatus.fromValue(
      data['status'] as String? ?? 'active',
    );
    final pay = (data['pay'] as String?) ?? '';
    final isActive = status.isLive;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => showEmployerJobStatusSheet(
          context,
          jobId: jobId,
          data: data,
        ),
        borderRadius: BorderRadius.circular(14),
        child: Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: isActive
                  ? const Color(0xFFECFDF5)
                  : const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              Icons.work_rounded,
              color: isActive
                  ? WorkNowBananiPalette.success
                  : const Color(0xFF94A3B8),
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1E293B),
                  ),
                ),
                if (pay.isNotEmpty)
                  Text(
                    pay,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF64748B),
                    ),
                  ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: isActive
                  ? const Color(0xFFECFDF5)
                  : const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              status.employerLabel,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: isActive
                    ? WorkNowBananiPalette.success
                    : const Color(0xFFB45309),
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

// ─── Settings Section ─────────────────────────────────────────────────────────

class _SettingsSection extends ConsumerStatefulWidget {
  const _SettingsSection({required this.profile});
  final EmployerProfile profile;

  @override
  ConsumerState<_SettingsSection> createState() => _SettingsSectionState();
}

class _SettingsSectionState extends ConsumerState<_SettingsSection> {
  void _openSettings() {
    showEmployerProfileSettingsSheet(context, ref);
  }

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      icon: Icons.settings_rounded,
      iconColor: const Color(0xFF64748B),
      iconBg: const Color(0xFFF1F5F9),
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
              children: const [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Account & preferences',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Edit company, notifications, sign out',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: Color(0xFF94A3B8),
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

class _CompanyLogoAvatar extends ConsumerWidget {
  const _CompanyLogoAvatar({
    required this.logoUrl,
    required this.initials,
    required this.size,
  });

  final String? logoUrl;
  final String initials;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final url = logoUrl?.trim() ?? '';
    final hasLogo = url.isNotEmpty;
    final upload = ref.watch(employerCompanyLogoUploadProvider);

    Future<void> onTap() async {
      final action = await showProfilePhotoSourceSheet(context, allowRemove: false);
      if (action == null || !context.mounted) return;
      final source = imageSourceForAction(action);
      if (source == null) return;
      final ok = await ref
          .read(employerCompanyLogoUploadProvider.notifier)
          .uploadLogo(source);
      if (!ok && context.mounted) {
        WorkNowSnackBar.show(
          context,
          'Logo upload failed. Please try again.',
          variant: WorkNowSnackBarVariant.error,
        );
      }
    }

    return GestureDetector(
      onTap: upload.isUploading ? null : onTap,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.bottomRight,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: hasLogo
                  ? null
                  : const LinearGradient(
                      colors: [EmployerUiTheme.accent, EmployerUiTheme.accentMuted],
                    ),
              border: Border.all(
                color: WorkerProfileDarkTheme.bgDeep,
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.35),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: hasLogo
                ? Image.network(
                    url,
                    fit: BoxFit.cover,
                    width: size,
                    height: size,
                    webHtmlElementStrategy: kIsWeb
                        ? WebHtmlElementStrategy.prefer
                        : WebHtmlElementStrategy.never,
                    errorBuilder: (_, _, _) => _LogoFallback(initials: initials),
                  )
                : _LogoFallback(initials: initials, showIcon: true),
          ),
          if (upload.isUploading)
            Positioned.fill(
              child: ClipOval(
                child: ColoredBox(
                  color: Colors.black.withValues(alpha: 0.45),
                  child: const Center(
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            )
          else
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: EmployerUiTheme.accent,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: const Icon(
                Icons.camera_alt_rounded,
                color: Colors.white,
                size: 16,
              ),
            ),
        ],
      ),
    );
  }
}

class _LogoFallback extends StatelessWidget {
  const _LogoFallback({required this.initials, this.showIcon = false});

  final String initials;
  final bool showIcon;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: showIcon
          ? const Icon(Icons.storefront_outlined, color: Colors.white, size: 36)
          : Text(
              initials,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 30,
                fontWeight: FontWeight.w800,
              ),
            ),
    );
  }
}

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
          const Icon(
            Icons.add_circle_outline_rounded,
            color: Color(0xFF94A3B8),
            size: 16,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
            ),
          ),
        ],
      ),
    );
  }
}
