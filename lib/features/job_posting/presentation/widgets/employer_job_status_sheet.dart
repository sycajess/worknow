import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/worknow_banani_palette.dart';
import '../../../../core/ui/worknow_snackbar.dart';
import 'job_posting_form_theme.dart';
import '../../../auth/presentation/pages/employer_home_page.dart';
import '../../data/employer_job_postings_list_cache.dart';
import '../../domain/models/job_posting_status.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../providers/job_posting_providers.dart';

/// Compact modal for a closed/archived job — preview details and re-open.
Future<void> showEmployerJobStatusSheet(
  BuildContext context, {
  required String jobId,
  required Map<String, dynamic> data,
}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (ctx) => _EmployerJobStatusSheet(jobId: jobId, data: data),
  );
}

class _EmployerJobStatusSheet extends ConsumerStatefulWidget {
  const _EmployerJobStatusSheet({
    required this.jobId,
    required this.data,
  });

  final String jobId;
  final Map<String, dynamic> data;

  @override
  ConsumerState<_EmployerJobStatusSheet> createState() =>
      _EmployerJobStatusSheetState();
}

class _EmployerJobStatusSheetState extends ConsumerState<_EmployerJobStatusSheet> {
  bool _isUpdating = false;

  JobPostingStatus get _status =>
      JobPostingStatus.fromValue(widget.data['status'] as String? ?? 'active');

  String _field(String key) => (widget.data[key] as String? ?? '').trim();

  Future<void> _setActive() async {
    if (_isUpdating || _status.isLive) return;
    setState(() => _isUpdating = true);
    try {
      await ref.read(jobPostingRepositoryProvider).updateStatus(
            jobId: widget.jobId,
            status: JobPostingStatus.active,
          );
      final uid = ref.read(authRepositoryProvider).getCurrentUser()?.uid;
      if (uid != null) {
        EmployerJobPostingsListCache.instance.patchJobStatus(
          uid,
          widget.jobId,
          JobPostingStatus.active,
        );
        ref.invalidate(employerJobPostingsProvider);
      }
      if (!mounted) return;
      Navigator.of(context).pop();
      context.showWorkNowSnackBar(
        'Job is active again — visible to workers on Discover',
        variant: WorkNowSnackBarVariant.success,
      );
    } catch (_) {
      if (!mounted) return;
      context.showWorkNowSnackBar(
        'Could not activate job right now.',
        variant: WorkNowSnackBarVariant.error,
      );
    } finally {
      if (mounted) setState(() => _isUpdating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = _field('title').isEmpty ? 'Job posting' : _field('title');
    final role = _field('role');
    final pay = _field('pay');
    final schedule = _field('schedule');
    final location = _field('location');
    final isLive = _status.isLive;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Container(
        margin: const EdgeInsets.fromLTRB(12, 0, 12, 16),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFE2E8F0),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isLive
                        ? const Color(0xFFECFDF5)
                        : const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.work_rounded,
                    color: isLive
                        ? WorkNowBananiPalette.success
                        : const Color(0xFF94A3B8),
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
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                      if (role.isNotEmpty)
                        Text(
                          role,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFF64748B),
                          ),
                        ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: isLive
                        ? const Color(0xFFECFDF5)
                        : const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _status.employerLabel,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: isLive
                          ? WorkNowBananiPalette.success
                          : const Color(0xFFB45309),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (pay.isNotEmpty) _DetailLine(icon: Icons.payments_outlined, text: pay),
            if (schedule.isNotEmpty)
              _DetailLine(icon: Icons.schedule_rounded, text: schedule),
            if (location.isNotEmpty)
              _DetailLine(icon: Icons.location_on_outlined, text: location),
            if (!isLive) ...[
              const SizedBox(height: 12),
              const Text(
                'This job is closed and hidden from worker Discover. '
                'You can open it again anytime.',
                style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFF64748B),
                  height: 1.4,
                ),
              ),
            ],
            const SizedBox(height: 20),
            if (!isLive)
              FilledButton.icon(
                onPressed: _isUpdating ? null : _setActive,
                icon: _isUpdating
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.play_circle_rounded, size: 20),
                label: Text(
                  _isUpdating ? 'Opening…' : 'Make active',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: WorkNowBananiPalette.success,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.of(context).pop();
                context.go('/employer/jobs/form/${widget.jobId}');
              },
              icon: const Icon(Icons.edit_rounded, size: 18),
              label: const Text(
                'Edit job',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: JobPostingFormTheme.accent,
                side: const BorderSide(color: Color(0xFFE2E8F0)),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                context.go(
                  EmployerHomePage.routeWithTab(EmployerHomePage.tabJobs),
                );
              },
              child: const Text(
                'View in Jobs tab',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 16, color: const Color(0xFF94A3B8)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF475569),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
