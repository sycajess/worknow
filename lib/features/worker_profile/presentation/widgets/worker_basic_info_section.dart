import 'package:flutter/material.dart';

import '../validation/worker_profile_form_validators.dart';
import 'worker_profile_section_card.dart';
import 'worker_profile_text_field.dart';

class WorkerBasicInfoSection extends StatelessWidget {
  const WorkerBasicInfoSection({
    required this.name,
    required this.availability,
    required this.location,
    required this.onNameChanged,
    required this.onAvailabilityChanged,
    required this.onLocationChanged,
    super.key,
  });

  final String name;
  final String availability;
  final String location;
  final ValueChanged<String> onNameChanged;
  final ValueChanged<String> onAvailabilityChanged;
  final ValueChanged<String> onLocationChanged;

  @override
  Widget build(BuildContext context) {
    return WorkerProfileSectionCard(
      title: 'Basic information',
      child: Column(
        children: [
          WorkerProfileTextField(
            label: 'Full name',
            hintText: 'e.g. Ama Boateng',
            initialValue: name,
            onChanged: onNameChanged,
            validator: WorkerProfileFormValidators.name,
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
            hintText: 'e.g. Accra',
            initialValue: location,
            onChanged: onLocationChanged,
            validator: WorkerProfileFormValidators.location,
          ),
        ],
      ),
    );
  }
}
