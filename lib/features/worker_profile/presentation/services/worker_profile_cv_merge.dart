import '../../../onboarding/services/cv_resume_autofill_parser.dart';
import '../../domain/models/worker_profile.dart';

/// Merges parsed CV fields into an existing [WorkerProfile] (non-destructive).
WorkerProfile mergeCvAutofillIntoWorkerProfile(
  WorkerProfile profile,
  CvResumeAutofillResult parsed,
) {
  final skills = <String>{
    ...profile.skills,
    ...parsed.matchedSuggestedSkills,
    ...parsed.extraSkillPhrases,
  }.toList(growable: false);

  String pickString(String? parsedValue, String current) {
    final trimmed = parsedValue?.trim() ?? '';
    return trimmed.isNotEmpty ? trimmed : current;
  }

  String pickAvailability(String? parsedValue, String current) {
    final trimmed = parsedValue?.trim() ?? '';
    return trimmed.isNotEmpty ? trimmed : current;
  }

  return profile.copyWith(
    firstName: pickString(parsed.firstName, profile.firstName),
    middleName: pickString(parsed.middleName, profile.middleName),
    lastName: pickString(parsed.lastName, profile.lastName),
    location: pickString(parsed.location, profile.location),
    availability: pickAvailability(parsed.availability, profile.availability),
    skills: skills,
    updatedAt: DateTime.now(),
  );
}
