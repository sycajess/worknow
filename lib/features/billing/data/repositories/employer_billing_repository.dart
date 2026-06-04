import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/models/employer_billing.dart';
import '../mappers/employer_billing_mapper.dart';

class EmployerBillingRepository {
  EmployerBillingRepository(this._firestore);

  final FirebaseFirestore _firestore;

  Stream<EmployerBilling?> watchByUid(String uid) {
    final trimmed = uid.trim();
    if (trimmed.isEmpty) {
      return Stream.value(null);
    }
    return _firestore
        .collection('employer_billing')
        .doc(trimmed)
        .snapshots()
        .map(
          (snap) => EmployerBillingMapper.fromMap(snap.data(), id: snap.id),
        );
  }
}
