import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_config.dart';
import 'hospitality_skill.dart';
import 'hospitality_skills.dart';
import 'hospitality_skills_cache.dart';
import 'hospitality_skills_repository.dart';

/// In-memory catalog — bundled instantly, then device cache, then network refresh.
class HospitalitySkillsCatalogNotifier extends StateNotifier<List<HospitalitySkill>> {
  HospitalitySkillsCatalogNotifier({
    required HospitalitySkillsRepository repository,
    required AppConfig config,
    HospitalitySkillsCache? cache,
  })  : _repository = repository,
        _config = config,
        _cache = cache ?? HospitalitySkillsCache(),
        super(List<HospitalitySkill>.from(HospitalitySkills.bundled));

  final HospitalitySkillsRepository _repository;
  final AppConfig _config;
  final HospitalitySkillsCache _cache;
  bool _warming = false;

  Future<void> warmUp() async {
    if (_warming) return;
    _warming = true;
    try {
      final cached = await _cache.read();
      if (cached.isNotEmpty) {
        state = HospitalitySkills.mergeRemoteEntries(cached);
      }
      final result = await _repository.fetch(config: _config);
      if (result.skills.isNotEmpty) {
        state = result.skills;
        await _cache.write(result.skills);
      }
    } finally {
      _warming = false;
    }
  }
}
