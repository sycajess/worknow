import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/repositories/employer_billing_repository.dart';
import '../../data/services/employer_stripe_billing_service.dart';
import '../../domain/models/employer_billing.dart';

final employerBillingRepositoryProvider = Provider<EmployerBillingRepository>(
  (ref) => EmployerBillingRepository(ref.watch(firebaseFirestoreProvider)),
);

final employerStripeBillingServiceProvider =
    Provider<EmployerStripeBillingService>(
  (ref) => EmployerStripeBillingService(),
);

final employerBillingByCurrentUserProvider = StreamProvider<EmployerBilling?>(
  (ref) {
    final uid = ref.watch(authRepositoryProvider).getCurrentUser()?.uid;
    if (uid == null || uid.trim().isEmpty) {
      return Stream.value(null);
    }
    return ref.watch(employerBillingRepositoryProvider).watchByUid(uid);
  },
);
