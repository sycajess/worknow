import '../domain/models/shift_log.dart';
import '../domain/models/work_contract.dart';
import 'contracts_payroll_repository.dart';
import 'worker_contracts_list_cache.dart';
import 'worker_shift_logs_list_cache.dart';

/// Emits cached contracts (or an immediate empty list) before live Firestore updates.
Stream<List<WorkContract>> watchWorkerContractsWithCache({
  required ContractsPayrollRepository repository,
  required String workerUid,
}) {
  final uid = workerUid.trim();
  final cached = WorkerContractsListCache.instance.get(uid);

  Stream<List<WorkContract>> live() {
    return repository.watchWorkerContracts(uid).map((contracts) {
      WorkerContractsListCache.instance.put(uid, contracts);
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

/// Emits cached shift logs (or an immediate empty list) before live Firestore updates.
Stream<List<ShiftLog>> watchWorkerShiftLogsWithCache({
  required ContractsPayrollRepository repository,
  required String workerUid,
}) {
  final uid = workerUid.trim();
  final cached = WorkerShiftLogsListCache.instance.get(uid);

  Stream<List<ShiftLog>> live() {
    return repository.watchWorkerShiftLogs(uid).map((shifts) {
      WorkerShiftLogsListCache.instance.put(uid, shifts);
      return shifts;
    });
  }

  return Stream.multi((controller) {
    controller.add(cached ?? const <ShiftLog>[]);
    final subscription = live().listen(
      controller.add,
      onError: controller.addError,
    );
    controller.onCancel = subscription.cancel;
  });
}
