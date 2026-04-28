import 'package:flutter/material.dart';

import '../validation/job_posting_form_validators.dart';
import 'job_posting_section_card.dart';
import 'job_posting_text_field.dart';

class JobPostingRequiredFieldsSection extends StatelessWidget {
  const JobPostingRequiredFieldsSection({
    required this.title,
    required this.role,
    required this.pay,
    required this.schedule,
    required this.location,
    required this.description,
    required this.onTitleChanged,
    required this.onRoleChanged,
    required this.onPayChanged,
    required this.onScheduleChanged,
    required this.onLocationChanged,
    required this.onDescriptionChanged,
    super.key,
  });

  final String title;
  final String role;
  final String pay;
  final String schedule;
  final String location;
  final String description;
  final ValueChanged<String> onTitleChanged;
  final ValueChanged<String> onRoleChanged;
  final ValueChanged<String> onPayChanged;
  final ValueChanged<String> onScheduleChanged;
  final ValueChanged<String> onLocationChanged;
  final ValueChanged<String> onDescriptionChanged;

  @override
  Widget build(BuildContext context) {
    return JobPostingSectionCard(
      title: 'Job details',
      child: Column(
        children: [
          JobPostingTextField(
            label: 'Job title',
            initialValue: title,
            onChanged: onTitleChanged,
            validator: (v) =>
                JobPostingFormValidators.requiredField(v, label: 'Job title'),
          ),
          const SizedBox(height: 10),
          JobPostingTextField(
            label: 'Role',
            initialValue: role,
            onChanged: onRoleChanged,
            validator: (v) =>
                JobPostingFormValidators.requiredField(v, label: 'Role'),
          ),
          const SizedBox(height: 10),
          JobPostingTextField(
            label: 'Pay',
            initialValue: pay,
            onChanged: onPayChanged,
            validator: (v) =>
                JobPostingFormValidators.requiredField(v, label: 'Pay'),
          ),
          const SizedBox(height: 10),
          JobPostingTextField(
            label: 'Schedule',
            initialValue: schedule,
            onChanged: onScheduleChanged,
            validator: (v) =>
                JobPostingFormValidators.requiredField(v, label: 'Schedule'),
          ),
          const SizedBox(height: 10),
          JobPostingTextField(
            label: 'Location',
            initialValue: location,
            onChanged: onLocationChanged,
            validator: (v) =>
                JobPostingFormValidators.requiredField(v, label: 'Location'),
          ),
          const SizedBox(height: 10),
          JobPostingTextField(
            label: 'Description',
            initialValue: description,
            onChanged: onDescriptionChanged,
            maxLines: 3,
            validator: (v) =>
                JobPostingFormValidators.requiredField(v, label: 'Description'),
          ),
        ],
      ),
    );
  }
}
