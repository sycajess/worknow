import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/models/employer_billing.dart';
import '../../domain/models/employer_subscription_status.dart';

abstract final class EmployerBillingMapper {
  static EmployerBilling? fromMap(
    Map<String, dynamic>? data, {
    required String id,
  }) {
    if (data == null) return null;
    final uid = (data['uid'] as String? ?? id).trim();
    if (uid.isEmpty) return null;

    return EmployerBilling(
      uid: uid,
      status: EmployerSubscriptionStatusX.fromFirestore(
        data['status'] as String?,
      ),
      stripeCustomerId: _trim(data['stripeCustomerId']),
      stripeSubscriptionId: _trim(data['stripeSubscriptionId']),
      priceId: _trim(data['priceId']),
      currentPeriodEnd: _timestamp(data['currentPeriodEnd']),
      cancelAtPeriodEnd: data['cancelAtPeriodEnd'] == true,
      updatedAt: _timestamp(data['updatedAt']),
    );
  }

  static String? _trim(dynamic raw) {
    final value = (raw as String? ?? '').trim();
    return value.isEmpty ? null : value;
  }

  static DateTime? _timestamp(dynamic raw) {
    if (raw is Timestamp) return raw.toDate();
    if (raw is DateTime) return raw;
    return null;
  }
}
