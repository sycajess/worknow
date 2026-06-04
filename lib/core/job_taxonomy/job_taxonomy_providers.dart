import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_config.dart';
import '../../features/auth/presentation/providers/auth_providers.dart';
import 'hospitality_skill.dart';
import 'hospitality_skills_catalog_notifier.dart';
import 'hospitality_skills_repository.dart';
import 'job_taxonomy.dart';
import 'job_taxonomy_repository.dart';

final jobTaxonomyRepositoryProvider = Provider<JobTaxonomyRepository>((ref) {
  return JobTaxonomyRepository(ref.watch(firebaseFirestoreProvider));
});

final hospitalitySkillsRepositoryProvider =
    Provider<HospitalitySkillsRepository>((ref) {
  return HospitalitySkillsRepository(
    taxonomyRepository: ref.watch(jobTaxonomyRepositoryProvider),
  );
});

/// Roles, sectors & skills — remote when `config/job_taxonomy` exists, else bundled.
final jobTaxonomyProvider = FutureProvider.autoDispose<JobTaxonomy>((ref) async {
  return ref.watch(jobTaxonomyRepositoryProvider).fetch();
});

/// Cached hospitality skills catalog (instant bundled → disk → API refresh).
final hospitalitySkillsCatalogProvider =
    StateNotifierProvider<HospitalitySkillsCatalogNotifier, List<HospitalitySkill>>(
  (ref) {
    return HospitalitySkillsCatalogNotifier(
      repository: ref.watch(hospitalitySkillsRepositoryProvider),
      config: ref.watch(appConfigProvider),
    );
  },
);

/// Same list as [hospitalitySkillsCatalogProvider] — no async spinner on chips.
final hospitalitySkillsProvider = Provider<List<HospitalitySkill>>(
  (ref) => ref.watch(hospitalitySkillsCatalogProvider),
);
