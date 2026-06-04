import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/media/listing_image_fallback.dart';
import '../../../../core/media/listing_image_resolver.dart';
import '../../../../core/media/network_cover_image.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../employer_profile/domain/models/employer_profile.dart';
import '../../../job_posting/domain/models/job_posting.dart';
import '../../../swipe/presentation/utils/swipe_pay_label_formatter.dart';
import '../../../worker_profile/domain/models/worker_profile.dart';
import '../providers/chat_contact_profile_providers.dart';

/// WhatsApp-style profile sheet for the other party in a chat thread.
abstract final class ChatContactProfileSheet {
  static Future<void> show(
    BuildContext context, {
    required String matchId,
    required String workerUid,
    required String employerUid,
    required bool viewerIsWorker,
    required String fallbackDisplayName,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ChatContactProfileSheetBody(
        detailsKey: ChatContactDetailsKey(
          matchId: matchId,
          workerUid: workerUid,
          employerUid: employerUid,
        ),
        viewerIsWorker: viewerIsWorker,
        fallbackDisplayName: fallbackDisplayName,
      ),
    );
  }
}

class _ChatContactProfileSheetBody extends ConsumerWidget {
  const _ChatContactProfileSheetBody({
    required this.detailsKey,
    required this.viewerIsWorker,
    required this.fallbackDisplayName,
  });

  final ChatContactDetailsKey detailsKey;
  final bool viewerIsWorker;
  final String fallbackDisplayName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailsAsync = ref.watch(chatContactDetailsProvider(detailsKey));

    return DraggableScrollableSheet(
      initialChildSize: 0.72,
      minChildSize: 0.45,
      maxChildSize: 0.92,
      builder: (_, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            border: Border.all(color: AppTheme.elevated.withValues(alpha: 0.6)),
          ),
          child: detailsAsync.when(
            loading: () => _SheetScroll(
              controller: scrollController,
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: Center(child: CircularProgressIndicator()),
              ),
            ),
            error: (_, _) => _SheetScroll(
              controller: scrollController,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Could not load profile details.',
                  style: TextStyle(color: AppTheme.textSecondary),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            data: (details) => _SheetScroll(
              controller: scrollController,
              child: viewerIsWorker
                  ? _EmployerContactContent(
                      employer: details.employer,
                      job: details.job,
                      fallbackDisplayName: fallbackDisplayName,
                    )
                  : _WorkerContactContent(
                      worker: details.worker,
                      fallbackDisplayName: fallbackDisplayName,
                    ),
            ),
          ),
        );
      },
    );
  }
}

class _SheetScroll extends StatelessWidget {
  const _SheetScroll({required this.controller, required this.child});

  final ScrollController controller;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ListView(
      controller: controller,
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
      children: [
        Center(
          child: Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppTheme.elevated,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
        const SizedBox(height: 16),
        child,
      ],
    );
  }
}

class _EmployerContactContent extends StatelessWidget {
  const _EmployerContactContent({
    required this.employer,
    required this.job,
    required this.fallbackDisplayName,
  });

  final EmployerProfile? employer;
  final JobPosting? job;
  final String fallbackDisplayName;

  @override
  Widget build(BuildContext context) {
    final companyName = employer?.companyName.trim().isNotEmpty == true
        ? employer!.companyName.trim()
        : fallbackDisplayName.trim();
    final location = employer?.location.trim() ?? '';
    final description = employer?.description.trim() ?? '';
    final contactName = employer?.contactName.trim() ?? '';
    final logoUrl = ListingImageResolver.resolve(
      jobImageUrl: job?.imageUrl,
      companyLogoUrl: employer?.logoUrl,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ProfileHero(
          title: companyName.isNotEmpty ? companyName : 'Company',
          subtitle: location.isNotEmpty ? location : 'Employer',
          imageUrl: logoUrl,
          fallbackLabel: companyName,
          fallbackIcon: Icons.business_rounded,
        ),
        if (description.isNotEmpty) ...[
          const SizedBox(height: 20),
          _SectionTitle('About'),
          const SizedBox(height: 8),
          Text(
            description,
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 14,
              height: 1.45,
            ),
          ),
        ],
        if (contactName.isNotEmpty) ...[
          const SizedBox(height: 20),
          _InfoRow(icon: Icons.person_outline_rounded, label: contactName),
        ],
        if (job case final matchedJob?) ...[
          const SizedBox(height: 24),
          _SectionTitle('Matched job'),
          const SizedBox(height: 10),
          _JobDetailsCard(job: matchedJob),
        ],
      ],
    );
  }
}

class _WorkerContactContent extends StatelessWidget {
  const _WorkerContactContent({
    required this.worker,
    required this.fallbackDisplayName,
  });

  final WorkerProfile? worker;
  final String fallbackDisplayName;

  @override
  Widget build(BuildContext context) {
    final displayName = worker != null
        ? worker!.displayName.trim()
        : fallbackDisplayName.trim();
    final roles = worker != null
        ? worker!.roleInterests
            .map((r) => r.trim())
            .where((r) => r.isNotEmpty)
            .toList()
        : <String>[];
    final skills = worker != null
        ? worker!.skills
            .map((s) => s.trim())
            .where((s) => s.isNotEmpty)
            .toList()
        : <String>[];
    final availability = worker?.availability.trim() ?? '';
    final location = worker?.location.trim() ?? '';
    final photoUrl = worker?.photoUrl?.trim() ?? '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ProfileHero(
          title: displayName.isNotEmpty ? displayName : 'Worker',
          subtitle: roles.isNotEmpty ? roles.join(' · ') : 'Candidate',
          imageUrl: photoUrl.isEmpty ? null : photoUrl,
          fallbackLabel: displayName,
          fallbackIcon: Icons.person_rounded,
        ),
        if (availability.isNotEmpty) ...[
          const SizedBox(height: 20),
          _InfoRow(
            icon: Icons.schedule_rounded,
            label: availability,
          ),
        ],
        if (location.isNotEmpty) ...[
          const SizedBox(height: 12),
          _InfoRow(icon: Icons.location_on_outlined, label: location),
        ],
        if (skills.isNotEmpty) ...[
          const SizedBox(height: 20),
          _SectionTitle('Skills'),
          const SizedBox(height: 10),
          _ChipWrap(labels: skills),
        ],
        if (roles.isNotEmpty) ...[
          const SizedBox(height: 20),
          _SectionTitle('Role interests'),
          const SizedBox(height: 10),
          _ChipWrap(labels: roles),
        ],
      ],
    );
  }
}

class _ProfileHero extends StatelessWidget {
  const _ProfileHero({
    required this.title,
    required this.subtitle,
    required this.imageUrl,
    required this.fallbackLabel,
    required this.fallbackIcon,
  });

  final String title;
  final String subtitle;
  final String? imageUrl;
  final String fallbackLabel;
  final IconData fallbackIcon;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ClipOval(
          child: SizedBox(
            width: 96,
            height: 96,
            child: imageUrl != null
                ? NetworkCoverImage(
                    url: imageUrl!,
                    errorPlaceholder: ListingImageFallback(
                      label: fallbackLabel,
                      icon: fallbackIcon,
                    ),
                  )
                : ListingImageFallback(
                    label: fallbackLabel,
                    icon: fallbackIcon,
                  ),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 22,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}

class _JobDetailsCard extends StatelessWidget {
  const _JobDetailsCard({required this.job});

  final JobPosting job;

  @override
  Widget build(BuildContext context) {
    final title = job.title.trim();
    final pay = SwipePayLabelFormatter.forDisplay(job.pay);
    final schedule = job.schedule.trim();
    final location = job.location.trim();
    final description = job.description.trim();
    final skills = job.requiredSkills.trim();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.background,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(color: AppTheme.elevated.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title.isNotEmpty)
            Text(
              title,
              style: const TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          if (pay.isNotEmpty) ...[
            const SizedBox(height: 8),
            _InfoRow(icon: Icons.payments_outlined, label: pay),
          ],
          if (schedule.isNotEmpty) ...[
            const SizedBox(height: 8),
            _InfoRow(icon: Icons.calendar_today_outlined, label: schedule),
          ],
          if (location.isNotEmpty) ...[
            const SizedBox(height: 8),
            _InfoRow(icon: Icons.place_outlined, label: location),
          ],
          if (description.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              description,
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ],
          if (skills.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              'Skills: $skills',
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 13,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label.toUpperCase(),
      style: const TextStyle(
        color: AppTheme.textMuted,
        fontSize: 11,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.6,
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: AppTheme.primaryTeal),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 14,
            ),
          ),
        ),
      ],
    );
  }
}

class _ChipWrap extends StatelessWidget {
  const _ChipWrap({required this.labels});

  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final label in labels)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppTheme.primaryTeal.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppTheme.primaryTeal.withValues(alpha: 0.25),
              ),
            ),
            child: Text(
              label,
              style: const TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }
}
