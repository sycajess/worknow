import '../domain/models/shift_log.dart';
import 'contracts_payroll_repository.dart';
import 'employer_shift_logs_list_cache.dart';

/// Emits cached shift logs (or an immediate empty list) before live Firestore updates.
Stream<List<ShiftLog>> watchEmployerShiftLogsWithCache({
  required ContractsPayrollRepository repository,
  required String employerUid,
}) {
  final uid = employerUid.trim();
  final cached = EmployerShiftLogsListCache.instance.get(uid);

  Stream<List<ShiftLog>> live() {
    return repository.watchEmployerShiftLogs(uid).map((shifts) {
      EmployerShiftLogsListCache.instance.put(uid, shifts);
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
