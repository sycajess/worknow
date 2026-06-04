import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

const _storage = FlutterSecureStorage();

String _workerKey(String uid, String field) =>
    'worknow.worker_nav.$field.${uid.trim()}';

String _employerKey(String uid, String field) =>
    'worknow.employer_nav.$field.${uid.trim()}';

Future<DateTime?> _readSecure(String key) async {
  try {
    final raw = await _storage.read(key: key);
    if (raw == null || raw.isEmpty) return null;
    return DateTime.tryParse(raw);
  } catch (_) {
    return null;
  }
}

Future<void> _writeSecure(String key, DateTime at) async {
  try {
    await _storage.write(key: key, value: at.toUtc().toIso8601String());
  } catch (_) {}
}

Future<void> _deleteSecure(String key) async {
  try {
    await _storage.delete(key: key);
  } catch (_) {}
}

Future<Map<String, DateTime?>> loadWorkerNavSeen(String uid) async {
  final id = uid.trim();
  return {
    'incomingLikes': await _readSecure(_workerKey(id, 'incoming_likes')),
    'chat': await _readSecure(_workerKey(id, 'chat')),
    'work': await _readSecure(_workerKey(id, 'work')),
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
  await _writeSecure(key, at);
}

Future<void> clearWorkerNavSeen(String uid) async {
  final id = uid.trim();
  if (id.isEmpty) return;
  await _deleteSecure(_workerKey(id, 'incoming_likes'));
  await _deleteSecure(_workerKey(id, 'chat'));
  await _deleteSecure(_workerKey(id, 'work'));
}

Future<Map<String, DateTime?>> loadEmployerNavSeen(String uid) async {
  final id = uid.trim();
  return {
    'talentLikes': await _readSecure(_employerKey(id, 'talent_likes')),
    'chat': await _readSecure(_employerKey(id, 'chat')),
    'shifts': await _readSecure(_employerKey(id, 'shifts')),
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
  await _writeSecure(key, at);
}

Future<void> clearEmployerNavSeen(String uid) async {
  final id = uid.trim();
  if (id.isEmpty) return;
  await _deleteSecure(_employerKey(id, 'talent_likes'));
  await _deleteSecure(_employerKey(id, 'chat'));
  await _deleteSecure(_employerKey(id, 'shifts'));
}

/// Unused on native; keeps analyzer happy if imported.
String encodeNavSeenDebug(Map<String, DateTime?> values) =>
    jsonEncode(values);
