import 'employer_subscription_status.dart';

class EmployerBilling {
  const EmployerBilling({
    required this.uid,
    required this.status,
    this.stripeCustomerId,
    this.stripeSubscriptionId,
    this.priceId,
    this.currentPeriodEnd,
    this.cancelAtPeriodEnd = false,
    this.updatedAt,
  });

  final String uid;
  final EmployerSubscriptionStatus status;
  final String? stripeCustomerId;
  final String? stripeSubscriptionId;
  final String? priceId;
  final DateTime? currentPeriodEnd;
  final bool cancelAtPeriodEnd;
  final DateTime? updatedAt;

  bool get hasPaidAccess => status.isPaidAccess;

  bool get canOpenBillingPortal =>
      (stripeCustomerId?.trim().isNotEmpty ?? false) &&
      (hasPaidAccess || status == EmployerSubscriptionStatus.pastDue);
}
