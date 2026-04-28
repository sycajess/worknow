import 'package:flutter/material.dart';

import '../validation/employer_profile_form_validators.dart';
import 'employer_profile_section_card.dart';
import 'employer_profile_text_field.dart';

class EmployerCompanySection extends StatelessWidget {
  const EmployerCompanySection({
    required this.companyName,
    required this.location,
    required this.description,
    required this.onCompanyNameChanged,
    required this.onLocationChanged,
    required this.onDescriptionChanged,
    super.key,
  });

  final String companyName;
  final String location;
  final String description;
  final ValueChanged<String> onCompanyNameChanged;
  final ValueChanged<String> onLocationChanged;
  final ValueChanged<String> onDescriptionChanged;

  @override
  Widget build(BuildContext context) {
    return EmployerProfileSectionCard(
      title: 'Company information',
      child: Column(
        children: [
          EmployerProfileTextField(
            label: 'Company name',
            initialValue: companyName,
            onChanged: onCompanyNameChanged,
            validator: (v) => EmployerProfileFormValidators.requiredField(
              v,
              label: 'Company name',
            ),
          ),
          const SizedBox(height: 10),
          EmployerProfileTextField(
            label: 'Location',
            initialValue: location,
            onChanged: onLocationChanged,
            validator: (v) => EmployerProfileFormValidators.requiredField(
              v,
              label: 'Location',
            ),
          ),
          const SizedBox(height: 10),
          EmployerProfileTextField(
            label: 'Description',
            initialValue: description,
            onChanged: onDescriptionChanged,
            maxLines: 3,
            validator: (v) => EmployerProfileFormValidators.requiredField(
              v,
              label: 'Description',
            ),
          ),
        ],
      ),
    );
  }
}
