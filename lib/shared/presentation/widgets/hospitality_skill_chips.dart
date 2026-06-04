import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/job_taxonomy/hospitality_skill.dart';
import '../../../core/job_taxonomy/job_taxonomy_providers.dart';
import '../../../core/theme/worknow_banani_palette.dart';

/// Selectable hospitality skill chips (cached catalog + emoji labels).
class HospitalitySkillChips extends ConsumerWidget {
  const HospitalitySkillChips({
    required this.selected,
    required this.onToggle,
    this.customSkills = const [],
    this.customSkillTrailing,
    this.accentColor = WorkNowBananiPalette.primary,
    this.selectedFillColor,
    this.chipBackgroundColor = const Color(0xFF2B3347),
    super.key,
  });

  final Set<String> selected;
  final ValueChanged<String> onToggle;
  final List<String> customSkills;
  final Widget? customSkillTrailing;
  final Color accentColor;
  final Color? selectedFillColor;
  final Color chipBackgroundColor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final skills = ref.watch(hospitalitySkillsCatalogProvider);
    return _SkillWrap(
      skills: skills,
      selected: selected,
      customSkills: customSkills,
      onToggle: onToggle,
      accentColor: accentColor,
      selectedFillColor: selectedFillColor,
      chipBackgroundColor: chipBackgroundColor,
      trailing: customSkillTrailing,
    );
  }
}

class _SkillWrap extends StatelessWidget {
  const _SkillWrap({
    required this.skills,
    required this.selected,
    required this.customSkills,
    required this.onToggle,
    required this.accentColor,
    required this.selectedFillColor,
    required this.chipBackgroundColor,
    this.trailing,
  });

  final List<HospitalitySkill> skills;
  final Set<String> selected;
  final List<String> customSkills;
  final ValueChanged<String> onToggle;
  final Color accentColor;
  final Color? selectedFillColor;
  final Color chipBackgroundColor;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final fill = selectedFillColor ?? accentColor.withValues(alpha: 0.2);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final skill in skills)
              FilterChip(
                label: Text(skill.displayLabel),
                selected: selected.contains(skill.label),
                selectedColor: fill,
                checkmarkColor: accentColor,
                backgroundColor: chipBackgroundColor,
                labelStyle: TextStyle(
                  color: selected.contains(skill.label) ? Colors.white : const Color(0xFFE2E8F0),
                  fontWeight:
                      selected.contains(skill.label) ? FontWeight.w700 : FontWeight.w500,
                  fontSize: 13,
                ),
                side: BorderSide(
                  color: selected.contains(skill.label)
                      ? accentColor.withValues(alpha: 0.55)
                      : Colors.transparent,
                ),
                onSelected: (_) => onToggle(skill.label),
              ),
            for (final skill in customSkills)
              if (!skills.any((s) => s.label == skill))
                FilterChip(
                  label: Text(HospitalitySkill.fromLabel(skill).displayLabel),
                  selected: selected.contains(skill),
                  selectedColor: fill,
                  checkmarkColor: accentColor,
                  backgroundColor: chipBackgroundColor,
                  labelStyle: TextStyle(
                    color: selected.contains(skill) ? Colors.white : const Color(0xFFE2E8F0),
                    fontWeight:
                        selected.contains(skill) ? FontWeight.w700 : FontWeight.w500,
                    fontSize: 13,
                  ),
                  onSelected: (_) => onToggle(skill),
                ),
          ],
        ),
        if (trailing != null) ...[
          const SizedBox(height: 12),
          trailing!,
        ],
      ],
    );
  }
}
