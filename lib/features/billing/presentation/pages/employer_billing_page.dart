import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/errors/user_safe_error.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/ui/app_async_state.dart';
import '../../../../core/ui/worknow_snackbar.dart';
import '../../../auth/presentation/pages/employer_home_page.dart';
import '../../../worker_profile/presentation/theme/worker_profile_summary_theme.dart';
import '../../data/services/employer_stripe_billing_service.dart';
import '../../domain/models/employer_billing.dart';
import '../../domain/models/employer_subscription_status.dart';
import '../providers/employer_billing_providers.dart';

class EmployerBillingPage extends ConsumerStatefulWidget {
  const EmployerBillingPage({super.key});

  static const String routeName = 'employer-billing';
  static const String routePath = '/employer/billing';

  @override
  ConsumerState<EmployerBillingPage> createState() =>
      _EmployerBillingPageState();
}

class _EmployerBillingPageState extends ConsumerState<EmployerBillingPage> {
  bool _checkoutLoading = false;
  bool _portalLoading = false;
  bool _handledCheckoutQuery = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _maybeHandleCheckoutReturn();
  }

  void _maybeHandleCheckoutReturn() {
    if (_handledCheckoutQuery) return;
    final checkout = GoRouterState.of(context).uri.queryParameters['checkout'];
    if (checkout == null) return;
    _handledCheckoutQuery = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (checkout == 'success') {
        WorkNowSnackBar.show(
          context,
          'Thanks! Your monthly subscription will update shortly.',
          variant: WorkNowSnackBarVariant.success,
        );
      } else if (checkout == 'cancel') {
        WorkNowSnackBar.show(
          context,
          'Checkout canceled. You can subscribe anytime.',
          variant: WorkNowSnackBarVariant.info,
        );
      }
      context.go(EmployerBillingPage.routePath);
    });
  }

  Future<void> _startCheckout() async {
    if (_checkoutLoading) return;
    setState(() => _checkoutLoading = true);
    try {
      final url = await ref
          .read(employerStripeBillingServiceProvider)
          .createSubscriptionCheckoutUrl();
      final launched = await launchUrl(url, mode: LaunchMode.externalApplication);
      if (!launched && mounted) {
        WorkNowSnackBar.show(
          context,
          'Could not open checkout.',
          variant: WorkNowSnackBarVariant.error,
        );
      }
    } on EmployerStripeBillingException catch (e) {
      if (mounted) {
        WorkNowSnackBar.show(
          context,
          e.message,
          variant: WorkNowSnackBarVariant.error,
        );
      }
    } catch (error, stackTrace) {
      if (mounted) {
        WorkNowSnackBar.show(
          context,
          userSafeErrorMessage(
            fallbackMessage: 'Could not start checkout. Please try again.',
            context: 'employer_billing_checkout_ui',
            error: error,
            stackTrace: stackTrace,
          ),
          variant: WorkNowSnackBarVariant.error,
        );
      }
    } finally {
      if (mounted) setState(() => _checkoutLoading = false);
    }
  }

  Future<void> _openPortal() async {
    if (_portalLoading) return;
    setState(() => _portalLoading = true);
    try {
      final url = await ref
          .read(employerStripeBillingServiceProvider)
          .createBillingPortalUrl();
      final launched = await launchUrl(url, mode: LaunchMode.externalApplication);
      if (!launched && mounted) {
        WorkNowSnackBar.show(
          context,
          'Could not open billing portal.',
          variant: WorkNowSnackBarVariant.error,
        );
      }
    } on EmployerStripeBillingException catch (e) {
      if (mounted) {
        WorkNowSnackBar.show(
          context,
          e.message,
          variant: WorkNowSnackBarVariant.error,
        );
      }
    } catch (error, stackTrace) {
      if (mounted) {
        WorkNowSnackBar.show(
          context,
          userSafeErrorMessage(
            fallbackMessage: 'Could not open billing portal.',
            context: 'employer_billing_portal_ui',
            error: error,
            stackTrace: stackTrace,
          ),
          variant: WorkNowSnackBarVariant.error,
        );
      }
    } finally {
      if (mounted) setState(() => _portalLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final billingAsync = ref.watch(employerBillingByCurrentUserProvider);

    return Scaffold(
      backgroundColor: WorkerProfileDarkTheme.bgDeep,
      appBar: AppBar(
        backgroundColor: WorkerProfileDarkTheme.cardSurface,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Monthly',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => context.go(
            EmployerHomePage.routeWithTab(EmployerHomePage.tabCompany),
          ),
        ),
      ),
      body: billingAsync.when(
        loading: () => const AppLoadingState(message: 'Loading billing…'),
        error: (error, stackTrace) => AppErrorState(
          message: userSafeErrorMessage(
            fallbackMessage: 'Unable to load billing right now.',
            context: 'employer_billing_page_load',
            error: error,
            stackTrace: stackTrace,
          ),
          onRetry: () => ref.invalidate(employerBillingByCurrentUserProvider),
        ),
        data: (billing) => _BillingBody(
          billing: billing,
          checkoutLoading: _checkoutLoading,
          portalLoading: _portalLoading,
          onSubscribe: _startCheckout,
          onManage: _openPortal,
        ),
      ),
    );
  }
}

class _BillingBody extends StatelessWidget {
  const _BillingBody({
    required this.billing,
    required this.checkoutLoading,
    required this.portalLoading,
    required this.onSubscribe,
    required this.onManage,
  });

  final EmployerBilling? billing;
  final bool checkoutLoading;
  final bool portalLoading;
  final VoidCallback onSubscribe;
  final VoidCallback onManage;

  @override
  Widget build(BuildContext context) {
    final status = billing?.status ?? EmployerSubscriptionStatus.none;
    final hasAccess = billing?.hasPaidAccess ?? false;
    final periodEnd = billing?.currentPeriodEnd;
    final dateLabel = periodEnd != null
        ? DateFormat.yMMMd().format(periodEnd)
        : null;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      children: [
        _PlanCard(status: status, renewsOn: dateLabel),
        const SizedBox(height: 16),
        if (billing?.cancelAtPeriodEnd == true) ...[
          _InfoBanner(
            icon: Icons.info_outline_rounded,
            message:
                'Your subscription will end at the close of the current billing period.',
            color: AppTheme.warning,
          ),
          const SizedBox(height: 16),
        ],
        if (status == EmployerSubscriptionStatus.pastDue) ...[
          const _InfoBanner(
            icon: Icons.warning_amber_rounded,
            message:
                'Your last payment did not go through. Update your payment method in Manage billing.',
            color: AppTheme.error,
          ),
          const SizedBox(height: 16),
        ],
        FilledButton.icon(
          onPressed: checkoutLoading || hasAccess ? null : onSubscribe,
          icon: checkoutLoading
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Icon(Icons.credit_card_rounded),
          label: Text(
            hasAccess ? 'Subscribed' : 'Subscribe',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          style: FilledButton.styleFrom(
            backgroundColor: AppTheme.primaryTeal,
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        if (billing?.canOpenBillingPortal == true) ...[
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: portalLoading ? null : onManage,
            icon: portalLoading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.receipt_long_outlined),
            label: const Text('Manage billing'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: const BorderSide(color: WorkerProfileDarkTheme.borderSubtle),
              minimumSize: const Size.fromHeight(48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
        const SizedBox(height: 24),
        const _ComingSoonCard(),
      ],
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({required this.status, this.renewsOn});

  final EmployerSubscriptionStatus status;
  final String? renewsOn;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.primaryTeal, AppTheme.plumAccent],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'WorkNow Employer',
            style: TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Monthly',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              status.displayLabel,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (renewsOn != null) ...[
            const SizedBox(height: 10),
            Text(
              'Renews on $renewsOn',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.9),
                fontSize: 13,
              ),
            ),
          ],
          const SizedBox(height: 12),
          Text(
            'Hire, match, and message workers on WorkNow.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.85),
              fontSize: 13,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoBanner extends StatelessWidget {
  const _InfoBanner({
    required this.icon,
    required this.message,
    required this.color,
  });

  final IconData icon;
  final String message;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ComingSoonCard extends StatelessWidget {
  const _ComingSoonCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: WorkerProfileDarkTheme.cardSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: WorkerProfileDarkTheme.borderSubtle),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Payouts & bank details',
            style: TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Worker payouts and your bank account setup will be added here later. '
            'For now, this page covers your monthly plan only.',
            style: TextStyle(
              color: Color(0xFF94A3B8),
              fontSize: 13,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
