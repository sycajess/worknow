import '../domain/models/shift_log.dart';

/// In-memory cache of a worker's shift logs for fast Work tab reopen.
final class WorkerShiftLogsListCache {
  WorkerShiftLogsListCache._();

  static final WorkerShiftLogsListCache instance =
      WorkerShiftLogsListCache._();

  static const Duration ttl = Duration(minutes: 15);

  final Map<String, _Entry> _entries = <String, _Entry>{};

  List<ShiftLog>? get(String workerUid) {
    final entry = _entries[workerUid.trim()];
    if (entry == null) return null;
    if (DateTime.now().difference(entry.insertedAt) > ttl) {
      _entries.remove(workerUid.trim());
      return null;
    }
    return List<ShiftLog>.from(entry.shifts);
  }

  void put(String workerUid, List<ShiftLog> shifts) {
    final uid = workerUid.trim();
    if (uid.isEmpty) return;
    _entries[uid] = _Entry(
      shifts: List<ShiftLog>.from(shifts),
      insertedAt: DateTime.now(),
    );
  }

  void clearForWorker(String workerUid) {
    _entries.remove(workerUid.trim());
  }
}

class _Entry {
  _Entry({required this.shifts, required this.insertedAt});

  final List<ShiftLog> shifts;
  final DateTime insertedAt;
}
