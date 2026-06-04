import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import '../config/app_config.dart';
import 'hospitality_skill.dart';
import 'hospitality_skills.dart';
import 'job_taxonomy.dart';
import 'job_taxonomy_repository.dart';

enum HospitalitySkillsSource { api, firestore, asset, bundled }

class HospitalitySkillsResult {
  const HospitalitySkillsResult({
    required this.skills,
    required this.source,
  });

  final List<HospitalitySkill> skills;
  final HospitalitySkillsSource source;
}

/// Loads hospitality skills from API → Firestore taxonomy → bundled asset → constants.
class HospitalitySkillsRepository {
  HospitalitySkillsRepository({
    required JobTaxonomyRepository taxonomyRepository,
    http.Client? httpClient,
  })  : _taxonomyRepository = taxonomyRepository,
        _http = httpClient ?? http.Client();

  final JobTaxonomyRepository _taxonomyRepository;
  final http.Client _http;

  static const String skillsPath = '/v1/taxonomy/hospitality-skills';
  static const String assetPath = 'assets/data/hospitality_skills.json';

  Future<HospitalitySkillsResult> fetch({required AppConfig config}) async {
    final fromApi = await _fetchFromApi(config.apiBaseUrl);
    if (fromApi.isNotEmpty) {
      return HospitalitySkillsResult(
        skills: HospitalitySkills.mergeRemoteEntries(fromApi),
        source: HospitalitySkillsSource.api,
      );
    }

    final taxonomy = await _taxonomyRepository.fetch();
    if (taxonomy.source == JobTaxonomySource.remote &&
        taxonomy.skills.isNotEmpty) {
      return HospitalitySkillsResult(
        skills: HospitalitySkills.mergeRemoteSkills(taxonomy.skills),
        source: HospitalitySkillsSource.firestore,
      );
    }

    final fromAsset = await _fetchFromAsset();
    if (fromAsset.isNotEmpty) {
      return HospitalitySkillsResult(
        skills: HospitalitySkills.mergeRemoteEntries(fromAsset),
        source: HospitalitySkillsSource.asset,
      );
    }

    return HospitalitySkillsResult(
      skills: List<HospitalitySkill>.from(HospitalitySkills.bundled),
      source: HospitalitySkillsSource.bundled,
    );
  }

  Future<List<HospitalitySkill>> _fetchFromApi(String baseUrl) async {
    final trimmed = baseUrl.trim();
    if (trimmed.isEmpty || trimmed.contains('.local')) {
      return const [];
    }
    try {
      final uri = Uri.parse(trimmed).replace(
        path: skillsPath,
        queryParameters: const {},
      );
      final response = await _http
          .get(uri, headers: const {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 10));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        return const [];
      }
      return _parseSkillsJson(response.body);
    } catch (_) {
      return const [];
    }
  }

  Future<List<HospitalitySkill>> _fetchFromAsset() async {
    try {
      final raw = await rootBundle.loadString(assetPath);
      return _parseSkillsJson(raw);
    } catch (_) {
      return const [];
    }
  }

  static List<HospitalitySkill> _parseSkillsJson(String body) {
    final decoded = jsonDecode(body);
    if (decoded is Map<String, dynamic>) {
      final skills = decoded['skills'];
      if (skills is List) {
        return skills
            .map(HospitalitySkill.fromJson)
            .whereType<HospitalitySkill>()
            .toList(growable: false);
      }
    }
    if (decoded is List) {
      return decoded
          .map(HospitalitySkill.fromJson)
          .whereType<HospitalitySkill>()
          .toList(growable: false);
    }
    return const [];
  }
}
