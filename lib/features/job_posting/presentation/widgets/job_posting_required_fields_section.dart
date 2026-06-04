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
    required this.requiredSkills,
    required this.onTitleChanged,
    required this.onRoleChanged,
    required this.onPayChanged,
    required this.onScheduleChanged,
    required this.onLocationChanged,
    required this.onDescriptionChanged,
    required this.onRequiredSkillsChanged,
    super.key,
  });

  final String title;
  final String role;
  final String pay;
  final String schedule;
  final String location;
  final String description;
  final String requiredSkills;
  final ValueChanged<String> onTitleChanged;
  final ValueChanged<String> onRoleChanged;
  final ValueChanged<String> onPayChanged;
  final ValueChanged<String> onScheduleChanged;
  final ValueChanged<String> onLocationChanged;
  final ValueChanged<String> onDescriptionChanged;
  final ValueChanged<String> onRequiredSkillsChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        JobPostingSectionCard(
          title: 'Role & title',
          icon: Icons.work_rounded,
          child: Column(
            children: [
              JobPostingTextField(
                label: 'Job title',
                prefixIcon: Icons.badge_outlined,
                initialValue: title,
                onChanged: onTitleChanged,
                hintText: 'e.g. Lead Barista, Line Cook',
                validator: (v) => JobPostingFormValidators.requiredField(
                  v,
                  label: 'Job title',
                ),
              ),
              const SizedBox(height: 12),
              JobPostingTextField(
                label: 'Role',
                prefixIcon: Icons.person_outline_rounded,
                initialValue: role,
                onChanged: onRoleChanged,
                hintText: 'e.g. Barista, Server, Host',
                validator: (v) =>
                    JobPostingFormValidators.requiredField(v, label: 'Role'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        JobPostingSectionCard(
          title: 'Pay & schedule',
          icon: Icons.payments_rounded,
          child: Column(
            children: [
              JobPostingTextField(
                label: 'Pay',
                prefixIcon: Icons.attach_money_rounded,
                initialValue: pay,
                onChanged: onPayChanged,
                hintText: r'e.g. $24/hr or $4,500/month',
                validator: (v) =>
                    JobPostingFormValidators.requiredField(v, label: 'Pay'),
              ),
              const SizedBox(height: 12),
              JobPostingTextField(
                label: 'Schedule',
                prefixIcon: Icons.schedule_rounded,
                initialValue: schedule,
                onChanged: onScheduleChanged,
                hintText: 'e.g. Fri–Sun • 8am–4pm',
                validator: (v) =>
                    JobPostingFormValidators.requiredField(v, label: 'Schedule'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        JobPostingSectionCard(
          title: 'Location & details',
          icon: Icons.location_on_rounded,
          child: Column(
            children: [
              JobPostingTextField(
                label: 'Location',
                prefixIcon: Icons.place_outlined,
                initialValue: location,
                onChanged: onLocationChanged,
                hintText: 'City, neighborhood, or lat/lng',
                validator: (v) =>
                    JobPostingFormValidators.requiredField(v, label: 'Location'),
              ),
              const SizedBox(height: 12),
              JobPostingTextField(
                label: 'Description',
                prefixIcon: Icons.description_outlined,
                initialValue: description,
                onChanged: onDescriptionChanged,
                maxLines: 4,
                hintText: 'Culture, perks, vibe at your venue…',
                validator: (v) => JobPostingFormValidators.requiredField(
                  v,
                  label: 'Description',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        JobPostingSectionCard(
          title: 'Skills',
          icon: Icons.star_rounded,
          subtitle: 'Separate skills with commas.',
          child: JobPostingTextField(
            label: 'Required skills',
            prefixIcon: Icons.psychology_alt_outlined,
            initialValue: requiredSkills,
            onChanged: onRequiredSkillsChanged,
            hintText: 'e.g. Customer service, Barista, POS',
            maxLines: 2,
            validator: (v) => JobPostingFormValidators.requiredField(
              v,
              label: 'Required skills',
            ),
          ),
        ),
      ],
    );
  }
}
