// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html show window;

String _workerKey(String uid, String field) =>
    'worknow_worker_nav_${field}_${uid.trim()}';

String _employerKey(String uid, String field) =>
    'worknow_employer_nav_${field}_${uid.trim()}';

DateTime? _readLocal(String key) {
  try {
    final raw = html.window.localStorage[key];
    if (raw == null || raw.isEmpty) return null;
    return DateTime.tryParse(raw);
  } catch (_) {
    return null;
  }
}

void _writeLocal(String key, DateTime at) {
  try {
    html.window.localStorage[key] = at.toUtc().toIso8601String();
  } catch (_) {}
}

void _deleteLocal(String key) {
  try {
    html.window.localStorage.remove(key);
  } catch (_) {}
}

Future<Map<String, DateTime?>> loadWorkerNavSeen(String uid) async {
  final id = uid.trim();
  return {
    'incomingLikes': _readLocal(_workerKey(id, 'incoming_likes')),
    'chat': _readLocal(_workerKey(id, 'chat')),
    'work': _readLocal(_workerKey(id, 'work')),
  };
}

Future<void> saveWorkerNavSeenField(
  String uid,
  String field,
  DateTime at,
) async {
  final id = uid.trim();
  if (id.isEmpty) return;
  final key = switch (field) {
    'incomingLikes' => _workerKey(id, 'incoming_likes'),
    'chat' => _workerKey(id, 'chat'),
    'work' => _workerKey(id, 'work'),
    _ => null,
  };
  if (key == null) return;
  _writeLocal(key, at);
}

Future<void> clearWorkerNavSeen(String uid) async {
  final id = uid.trim();
  if (id.isEmpty) return;
  _deleteLocal(_workerKey(id, 'incoming_likes'));
  _deleteLocal(_workerKey(id, 'chat'));
  _deleteLocal(_workerKey(id, 'work'));
}

Future<Map<String, DateTime?>> loadEmployerNavSeen(String uid) async {
  final id = uid.trim();
  return {
    'talentLikes': _readLocal(_employerKey(id, 'talent_likes')),
    'chat': _readLocal(_employerKey(id, 'chat')),
    'shifts': _readLocal(_employerKey(id, 'shifts')),
  };
}

Future<void> saveEmployerNavSeenField(
  String uid,
  String field,
  DateTime at,
) async {
  final id = uid.trim();
  if (id.isEmpty) return;
  final key = switch (field) {
    'talentLikes' => _employerKey(id, 'talent_likes'),
    'chat' => _employerKey(id, 'chat'),
    'shifts' => _employerKey(id, 'shifts'),
    _ => null,
  };
  if (key == null) return;
  _writeLocal(key, at);
}

Future<void> clearEmployerNavSeen(String uid) async {
  final id = uid.trim();
  if (id.isEmpty) return;
  _deleteLocal(_employerKey(id, 'talent_likes'));
  _deleteLocal(_employerKey(id, 'chat'));
  _deleteLocal(_employerKey(id, 'shifts'));
}

String encodeNavSeenDebug(Map<String, DateTime?> values) => values.toString();
