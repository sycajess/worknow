import 'package:flutter/material.dart';

import '../validation/employer_profile_form_validators.dart';
import 'employer_profile_section_card.dart';
import 'employer_profile_text_field.dart';

class EmployerContactSection extends StatelessWidget {
  const EmployerContactSection({
    required this.contactName,
    required this.contactEmail,
    required this.contactPhone,
    required this.onContactNameChanged,
    required this.onContactEmailChanged,
    required this.onContactPhoneChanged,
    super.key,
  });

  final String contactName;
  final String contactEmail;
  final String contactPhone;
  final ValueChanged<String> onContactNameChanged;
  final ValueChanged<String> onContactEmailChanged;
  final ValueChanged<String> onContactPhoneChanged;

  @override
  Widget build(BuildContext context) {
    return EmployerProfileSectionCard(
      title: 'Contact basics',
      child: Column(
        children: [
          EmployerProfileTextField(
            label: 'Contact name',
            initialValue: contactName,
            onChanged: onContactNameChanged,
            validator: (v) => EmployerProfileFormValidators.requiredField(
              v,
              label: 'Contact name',
            ),
          ),
          const SizedBox(height: 10),
          EmployerProfileTextField(
            label: 'Contact email',
            initialValue: contactEmail,
            onChanged: onContactEmailChanged,
            validator: EmployerProfileFormValidators.email,
          ),
          const SizedBox(height: 10),
          EmployerProfileTextField(
            label: 'Contact phone',
            initialValue: contactPhone,
            onChanged: onContactPhoneChanged,
            validator: (v) => EmployerProfileFormValidators.requiredField(
              v,
              label: 'Contact phone',
            ),
          ),
        ],
      ),
    );
  }
}

