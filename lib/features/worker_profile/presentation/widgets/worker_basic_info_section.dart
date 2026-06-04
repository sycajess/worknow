import 'package:flutter/material.dart';

import '../validation/worker_profile_form_validators.dart';
import 'worker_profile_section_card.dart';
import 'worker_profile_text_field.dart';

class WorkerBasicInfoSection extends StatelessWidget {
  const WorkerBasicInfoSection({
    required this.firstName,
    required this.middleName,
    required this.lastName,
    required this.availability,
    required this.location,
    required this.onFirstNameChanged,
    required this.onMiddleNameChanged,
    required this.onLastNameChanged,
    required this.onAvailabilityChanged,
    required this.onLocationChanged,
    super.key,
  });

  final String firstName;
  final String middleName;
  final String lastName;
  final String availability;
  final String location;
  final ValueChanged<String> onFirstNameChanged;
  final ValueChanged<String> onMiddleNameChanged;
  final ValueChanged<String> onLastNameChanged;
  final ValueChanged<String> onAvailabilityChanged;
  final ValueChanged<String> onLocationChanged;

  @override
  Widget build(BuildContext context) {
    return WorkerProfileSectionCard(
      title: 'Basic information',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          WorkerProfileTextField(
            label: 'First name',
            hintText: 'e.g. Emily',
            initialValue: firstName,
            onChanged: onFirstNameChanged,
            validator: WorkerProfileFormValidators.firstName,
          ),
          const SizedBox(height: 10),
          WorkerProfileTextField(
            label: 'Middle name ○',
            hintText: 'e.g. Marie',
            initialValue: middleName,
            onChanged: onMiddleNameChanged,
            validator: WorkerProfileFormValidators.middleName,
          ),
          const SizedBox(height: 10),
          WorkerProfileTextField(
            label: 'Last name',
            hintText: 'e.g. Carter',
            initialValue: lastName,
            onChanged: onLastNameChanged,
            validator: WorkerProfileFormValidators.lastName,
          ),
          const SizedBox(height: 10),
          WorkerProfileTextField(
            label: 'Availability',
            hintText: 'e.g. Weekdays evenings',
            initialValue: availability,
            onChanged: onAvailabilityChanged,
            validator: WorkerProfileFormValidators.availability,
          ),
          const SizedBox(height: 10),
          WorkerProfileTextField(
            label: 'Location',
            hintText: 'e.g. London',
            initialValue: location,
            onChanged: onLocationChanged,
            validator: WorkerProfileFormValidators.location,
          ),
        ],
      ),
    );
  }
}
