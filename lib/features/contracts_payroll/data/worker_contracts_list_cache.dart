import '../domain/models/work_contract.dart';

/// In-memory cache of a worker's contracts for fast Work tab reopen.
final class WorkerContractsListCache {
  WorkerContractsListCache._();

  static final WorkerContractsListCache instance =
      WorkerContractsListCache._();

  static const Duration ttl = Duration(minutes: 15);

  final Map<String, _Entry> _entries = <String, _Entry>{};

  List<WorkContract>? get(String workerUid) {
    final entry = _entries[workerUid.trim()];
    if (entry == null) return null;
    if (DateTime.now().difference(entry.insertedAt) > ttl) {
      _entries.remove(workerUid.trim());
      return null;
    }
    return List<WorkContract>.from(entry.contracts);
  }

  void put(String workerUid, List<WorkContract> contracts) {
    final uid = workerUid.trim();
    if (uid.isEmpty) return;
    _entries[uid] = _Entry(
      contracts: List<WorkContract>.from(contracts),
      insertedAt: DateTime.now(),
    );
  }

  void clearForWorker(String workerUid) {
    _entries.remove(workerUid.trim());
  }
}

class _Entry {
  _Entry({required this.contracts, required this.insertedAt});

  final List<WorkContract> contracts;
  final DateTime insertedAt;
}
