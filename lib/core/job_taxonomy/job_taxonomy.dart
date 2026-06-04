import 'hospitality_skills.dart';
import 'job_roles.dart';
import 'work_sectors.dart';

/// Roles, sectors, and skills for filters and forms — bundled defaults or remote (Firestore).
class JobTaxonomy {
  const JobTaxonomy({
    required this.roles,
    required this.sectors,
    required this.skills,
    this.source = JobTaxonomySource.bundled,
  });

  factory JobTaxonomy.defaults() {
    return JobTaxonomy(
      roles: List<String>.from(JobRoles.defaults),
      sectors: List<WorkSectorOption>.from(WorkSectors.defaults),
      skills: List<String>.from(HospitalitySkills.defaults),
      source: JobTaxonomySource.bundled,
    );
  }

  factory JobTaxonomy.fromMap(Map<String, dynamic> map) {
    final rolesRaw = map['roles'];
    final sectorsRaw = map['sectors'];
    final skillsRaw = map['skills'];
    final roles = rolesRaw is List
        ? rolesRaw.whereType<String>().toList(growable: false)
        : <String>[];
    final sectors = sectorsRaw is List
        ? sectorsRaw
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList(growable: false)
        : <Map<String, dynamic>>[];
    final skills = skillsRaw is List
        ? skillsRaw.whereType<String>().toList(growable: false)
        : <String>[];

    return JobTaxonomy(
      roles: JobRoles.mergeRemote(roles),
      sectors: WorkSectors.mergeRemote(sectors),
      skills: HospitalitySkills.mergeRemote(skills),
      source: JobTaxonomySource.remote,
    );
  }

  final List<String> roles;
  final List<WorkSectorOption> sectors;
  final List<String> skills;
  final JobTaxonomySource source;

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'roles': roles,
      'sectors': sectors
          .map((s) => <String, dynamic>{'id': s.id, 'label': s.label})
          .toList(growable: false),
      'skills': skills,
      'industry': AppBranding.industryName,
      'updatedAt': DateTime.now().toUtc().toIso8601String(),
    };
  }
}

enum JobTaxonomySource { bundled, remote }
