import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/contracts_payroll_repository.dart';
import '../../data/watch_employer_contracts.dart';
import '../../data/watch_employer_shift_logs.dart';
import '../../data/watch_worker_payroll.dart';
import '../../domain/models/shift_log.dart';
import '../../domain/models/work_contract.dart';

final contractsPayrollRepositoryProvider = Provider<ContractsPayrollRepository>(
  (ref) => ContractsPayrollRepository(ref.watch(firebaseFirestoreProvider)),
);

final workerContractsProvider = StreamProvider<List<WorkContract>>((
  ref,
) {
  ref.keepAlive();
  final user = ref.watch(authRepositoryProvider).getCurrentUser();
  if (user == null) return Stream<List<WorkContract>>.value(const []);
  return watchWorkerContractsWithCache(
    repository: ref.watch(contractsPayrollRepositoryProvider),
    workerUid: user.uid,
  );
});

final employerContractsProvider = StreamProvider<List<WorkContract>>((ref) {
  ref.keepAlive();
  final user = ref.watch(authRepositoryProvider).getCurrentUser();
  if (user == null) return Stream.value(const <WorkContract>[]);
  return watchEmployerContractsWithCache(
    repository: ref.watch(contractsPayrollRepositoryProvider),
    employerUid: user.uid,
  );
});

final workerShiftLogsProvider = StreamProvider<List<ShiftLog>>((
  ref,
) {
  ref.keepAlive();
  final user = ref.watch(authRepositoryProvider).getCurrentUser();
  if (user == null) return Stream<List<ShiftLog>>.value(const []);
  return watchWorkerShiftLogsWithCache(
    repository: ref.watch(contractsPayrollRepositoryProvider),
    workerUid: user.uid,
  );
});

final employerShiftLogsProvider = StreamProvider<List<ShiftLog>>((
  ref,
) {
  ref.keepAlive();
  final user = ref.watch(authRepositoryProvider).getCurrentUser();
  if (user == null) return Stream<List<ShiftLog>>.value(const []);
  return watchEmployerShiftLogsWithCache(
    repository: ref.watch(contractsPayrollRepositoryProvider),
    employerUid: user.uid,
  );
});

final contractsByConversationProvider = StreamProvider.autoDispose
    .family<List<WorkContract>, String>((ref, conversationId) {
      return ref
          .watch(contractsPayrollRepositoryProvider)
          .watchContractsByConversation(conversationId);
    });
