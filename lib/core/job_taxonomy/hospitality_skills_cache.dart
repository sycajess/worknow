import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'hospitality_skill.dart';

/// Persists the hospitality skills catalog on device for instant UI.
class HospitalitySkillsCache {
  HospitalitySkillsCache({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  static const _key = 'hospitality_skills_catalog_v1';

  final FlutterSecureStorage _storage;

  Future<List<HospitalitySkill>> read() async {
    try {
      final raw = await _storage.read(key: _key);
      if (raw == null || raw.trim().isEmpty) return const [];
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .map(HospitalitySkill.fromJson)
          .whereType<HospitalitySkill>()
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  Future<void> write(List<HospitalitySkill> skills) async {
    if (skills.isEmpty) return;
    final payload = jsonEncode(skills.map((s) => s.toJson()).toList());
    await _storage.write(key: _key, value: payload);
  }
}
