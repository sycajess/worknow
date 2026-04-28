import 'package:flutter/material.dart';

import '../validation/worker_profile_form_validators.dart';
import 'worker_profile_section_card.dart';
import 'worker_profile_text_field.dart';

class WorkerSkillsInterestsSection extends StatelessWidget {
  const WorkerSkillsInterestsSection({
    required this.roleInterestsInput,
    required this.skillsInput,
    required this.onRoleInterestsChanged,
    required this.onSkillsChanged,
    super.key,
  });

  final String roleInterestsInput;
  final String skillsInput;
  final ValueChanged<String> onRoleInterestsChanged;
  final ValueChanged<String> onSkillsChanged;

  @override
  Widget build(BuildContext context) {
    return WorkerProfileSectionCard(
      title: 'Interests and skills',
      child: Column(
        children: [
          WorkerProfileTextField(
            label: 'Role interests',
            hintText: 'Barista, Retail, Care Assistant',
            initialValue: roleInterestsInput,
            onChanged: onRoleInterestsChanged,
            validator: (value) => WorkerProfileFormValidators.commaSeparatedList(
              value,
              label: 'Role interests',
            ),
          ),
          const SizedBox(height: 10),
          WorkerProfileTextField(
            label: 'Skills',
            hintText: 'Customer service, POS systems, Cash handling',
            initialValue: skillsInput,
            onChanged: onSkillsChanged,
            validator: (value) => WorkerProfileFormValidators.commaSeparatedList(
              value,
              label: 'Skills',
            ),
          ),
        ],
      ),
    );
  }
}
