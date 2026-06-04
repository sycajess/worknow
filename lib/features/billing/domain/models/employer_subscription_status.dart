/// Stripe subscription status mirrored in `employer_billing/{uid}`.
enum EmployerSubscriptionStatus {
  none,
  active,
  trialing,
  pastDue,
  canceled,
  incomplete,
  unpaid,
  incompleteExpired,
}

extension EmployerSubscriptionStatusX on EmployerSubscriptionStatus {
  static EmployerSubscriptionStatus fromFirestore(String? raw) {
    switch ((raw ?? '').trim().toLowerCase()) {
      case 'active':
        return EmployerSubscriptionStatus.active;
      case 'trialing':
        return EmployerSubscriptionStatus.trialing;
      case 'past_due':
        return EmployerSubscriptionStatus.pastDue;
      case 'canceled':
        return EmployerSubscriptionStatus.canceled;
      case 'incomplete':
        return EmployerSubscriptionStatus.incomplete;
      case 'unpaid':
        return EmployerSubscriptionStatus.unpaid;
      case 'incomplete_expired':
        return EmployerSubscriptionStatus.incompleteExpired;
      default:
        return EmployerSubscriptionStatus.none;
    }
  }

  String get firestoreValue => switch (this) {
        EmployerSubscriptionStatus.none => 'none',
        EmployerSubscriptionStatus.active => 'active',
        EmployerSubscriptionStatus.trialing => 'trialing',
        EmployerSubscriptionStatus.pastDue => 'past_due',
        EmployerSubscriptionStatus.canceled => 'canceled',
        EmployerSubscriptionStatus.incomplete => 'incomplete',
        EmployerSubscriptionStatus.unpaid => 'unpaid',
        EmployerSubscriptionStatus.incompleteExpired => 'incomplete_expired',
      };

  bool get isPaidAccess =>
      this == EmployerSubscriptionStatus.active ||
      this == EmployerSubscriptionStatus.trialing;

  String get displayLabel => switch (this) {
        EmployerSubscriptionStatus.none => 'Not subscribed',
        EmployerSubscriptionStatus.active => 'Active',
        EmployerSubscriptionStatus.trialing => 'Trial',
        EmployerSubscriptionStatus.pastDue => 'Payment due',
        EmployerSubscriptionStatus.canceled => 'Canceled',
        EmployerSubscriptionStatus.incomplete => 'Setup incomplete',
        EmployerSubscriptionStatus.unpaid => 'Unpaid',
        EmployerSubscriptionStatus.incompleteExpired => 'Expired',
      };
}
