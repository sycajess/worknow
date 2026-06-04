import '../domain/models/work_contract.dart';
import 'contracts_payroll_repository.dart';
import 'employer_contracts_list_cache.dart';

/// Emits cached contracts (or an immediate empty list) before live Firestore updates.
Stream<List<WorkContract>> watchEmployerContractsWithCache({
  required ContractsPayrollRepository repository,
  required String employerUid,
}) {
  final uid = employerUid.trim();
  final cached = EmployerContractsListCache.instance.get(uid);

  Stream<List<WorkContract>> live() {
    return repository.watchEmployerContracts(uid).map((contracts) {
      EmployerContractsListCache.instance.put(uid, contracts);
      return contracts;
    });
  }

  return Stream.multi((controller) {
    controller.add(cached ?? const <WorkContract>[]);
    final subscription = live().listen(
      controller.add,
      onError: controller.addError,
    );
    controller.onCancel = subscription.cancel;
  });
}
