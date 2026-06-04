import '../domain/models/shift_log.dart';

/// In-memory cache of an employer's shift logs for fast Shifts tab reopen.
final class EmployerShiftLogsListCache {
  EmployerShiftLogsListCache._();

  static final EmployerShiftLogsListCache instance =
      EmployerShiftLogsListCache._();

  static const Duration ttl = Duration(minutes: 15);

  final Map<String, _Entry> _entries = <String, _Entry>{};

  List<ShiftLog>? get(String employerUid) {
    final entry = _entries[employerUid.trim()];
    if (entry == null) return null;
    if (DateTime.now().difference(entry.insertedAt) > ttl) {
      _entries.remove(employerUid.trim());
      return null;
    }
    return List<ShiftLog>.from(entry.shifts);
  }

  void put(String employerUid, List<ShiftLog> shifts) {
    final uid = employerUid.trim();
    if (uid.isEmpty) return;
    _entries[uid] = _Entry(
      shifts: List<ShiftLog>.from(shifts),
      insertedAt: DateTime.now(),
    );
  }

  void clearForEmployer(String employerUid) {
    _entries.remove(employerUid.trim());
  }
}

class _Entry {
  _Entry({required this.shifts, required this.insertedAt});

  final List<ShiftLog> shifts;
  final DateTime insertedAt;
}
