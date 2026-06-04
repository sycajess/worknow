import 'package:flutter_riverpod/flutter_riverpod.dart';

class WorkerOnboardingPrefill {
  const WorkerOnboardingPrefill({
    required this.firstName,
    this.middleName = '',
    required this.lastName,
    required this.skillsInput,
    required this.roleInterestsInput,
    required this.availability,
    required this.location,
    this.documents = const <Map<String, dynamic>>[],
  });

  final String firstName;
  final String middleName;
  final String lastName;
  final String skillsInput;
  final String roleInterestsInput;
  final String availability;
  final String location;

  /// Resume/CV uploaded during onboarding (`url`, `name`, `sizeBytes`, `uploadedAtMs`).
  final List<Map<String, dynamic>> documents;
}

final workerOnboardingPrefillProvider = StateProvider<WorkerOnboardingPrefill?>(
  (ref) => null,
);
