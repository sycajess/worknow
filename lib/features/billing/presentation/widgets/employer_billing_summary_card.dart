import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../worker_profile/presentation/theme/worker_profile_summary_theme.dart';
import '../../domain/models/employer_subscription_status.dart';
import '../pages/employer_billing_page.dart';
import '../providers/employer_billing_providers.dart';

/// Company tab entry point for employer monthly plan.
class EmployerBillingSummaryCard extends ConsumerWidget {
  const EmployerBillingSummaryCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final billingAsync = ref.watch(employerBillingByCurrentUserProvider);

    return billingAsync.when(
      loading: () => const _CardShell(
        child: SizedBox(
          height: 48,
          child: Center(
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      ),
      error: (_, _) => _CardShell(
        child: _RowContent(
          title: 'Monthly',
          subtitle: 'Tap to manage',
          statusLabel: '—',
          statusColor: const Color(0xFF94A3B8),
          onTap: () => context.go(EmployerBillingPage.routePath),
        ),
      ),
      data: (billing) {
        final status = billing?.status ?? EmployerSubscriptionStatus.none;
        final statusColor = status.isPaidAccess
            ? const Color(0xFF22C55E)
            : status == EmployerSubscriptionStatus.pastDue
                ? const Color(0xFFF59E0B)
                : const Color(0xFF94A3B8);
        return _CardShell(
          child: _RowContent(
            title: 'Monthly',
            subtitle: status.isPaidAccess
                ? 'Active'
                : 'Subscribe to unlock full employer access',
            statusLabel: status.displayLabel,
            statusColor: statusColor,
            onTap: () => context.go(EmployerBillingPage.routePath),
          ),
        );
      },
    );
  }
}

class _CardShell extends StatelessWidget {
  const _CardShell({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: WorkerProfileDarkTheme.cardSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: WorkerProfileDarkTheme.borderSubtle),
      ),
      child: child,
    );
  }
}

class _RowContent extends StatelessWidget {
  const _RowContent({
    required this.title,
    required this.subtitle,
    required this.statusLabel,
    required this.statusColor,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String statusLabel;
  final Color statusColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFF0F766E).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.payments_rounded,
                  color: Color(0xFF2DD4BF),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: Color(0xFF94A3B8),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    statusLabel,
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: Color(0xFF64748B),
                    size: 22,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
