import '../domain/models/work_contract.dart';

/// In-memory cache of an employer's contracts for fast Payroll tab reopen.
final class EmployerContractsListCache {
  EmployerContractsListCache._();

  static final EmployerContractsListCache instance =
      EmployerContractsListCache._();

  static const Duration ttl = Duration(minutes: 15);

  final Map<String, _Entry> _entries = <String, _Entry>{};

  List<WorkContract>? get(String employerUid) {
    final entry = _entries[employerUid.trim()];
    if (entry == null) return null;
    if (DateTime.now().difference(entry.insertedAt) > ttl) {
      _entries.remove(employerUid.trim());
      return null;
    }
    return List<WorkContract>.from(entry.contracts);
  }

  void put(String employerUid, List<WorkContract> contracts) {
    final uid = employerUid.trim();
    if (uid.isEmpty) return;
    _entries[uid] = _Entry(
      contracts: List<WorkContract>.from(contracts),
      insertedAt: DateTime.now(),
    );
  }

  void clearForEmployer(String employerUid) {
    _entries.remove(employerUid.trim());
  }
}

class _Entry {
  _Entry({required this.contracts, required this.insertedAt});

  final List<WorkContract> contracts;
  final DateTime insertedAt;
}
