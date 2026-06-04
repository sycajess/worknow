import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/job_taxonomy/hospitality_skill.dart';
import '../../../core/job_taxonomy/hospitality_skills.dart';
import '../../../core/job_taxonomy/job_taxonomy_providers.dart';
import '../../../core/theme/worknow_banani_palette.dart';

enum OnboardingSkillsDisplayMode {
  /// After CV parse — only chips for skills already selected (extracted/added).
  extractedOnly,

  /// Manual path — 10 starter chips plus any added via search.
  manualStarters,
}

/// Onboarding skills with inline animated add-skill input.
class OnboardingHospitalitySkillsSection extends ConsumerStatefulWidget {
  const OnboardingHospitalitySkillsSection({
    required this.mode,
    required this.selected,
    required this.onToggle,
    required this.onSkillAdded,
    this.accentColor = WorkNowBananiPalette.primary,
    this.chipBackgroundColor = WorkNowBananiPalette.input,
    this.selectedFillColor,
    super.key,
  });

  final OnboardingSkillsDisplayMode mode;
  final Set<String> selected;
  final ValueChanged<String> onToggle;
  final ValueChanged<String> onSkillAdded;
  final Color accentColor;
  final Color chipBackgroundColor;
  final Color? selectedFillColor;

  @override
  ConsumerState<OnboardingHospitalitySkillsSection> createState() =>
      _OnboardingHospitalitySkillsSectionState();
}

class _OnboardingHospitalitySkillsSectionState
    extends ConsumerState<OnboardingHospitalitySkillsSection> {
  final TextEditingController _queryController = TextEditingController();
  final FocusNode _queryFocus = FocusNode();
  bool _isAdding = false;

  @override
  void dispose() {
    _queryController.dispose();
    _queryFocus.dispose();
    super.dispose();
  }

  void _openInlineInput() {
    setState(() => _isAdding = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _queryFocus.requestFocus();
    });
  }

  void _closeInlineInput() {
    setState(() {
      _isAdding = false;
      _queryController.clear();
    });
  }

  void _submitSkill(String raw) {
    final skill = raw.trim();
    if (skill.isEmpty) return;
    final exists = widget.selected.any(
      (s) => s.trim().toLowerCase() == skill.toLowerCase(),
    );
    if (exists) {
      _closeInlineInput();
      return;
    }
    widget.onSkillAdded(skill);
    _closeInlineInput();
  }

  List<HospitalitySkill> _suggestions(
    String query,
    List<HospitalitySkill> catalog,
  ) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return const <HospitalitySkill>[];
    return catalog
        .where(
          (skill) =>
              skill.label.toLowerCase().contains(q) &&
              !_containsIgnoreCase(widget.selected, skill.label),
        )
        .take(8)
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(hospitalitySkillsCatalogProvider);
    final fill =
        widget.selectedFillColor ?? widget.accentColor.withValues(alpha: 0.2);
    final query = _queryController.text;
    final suggestions = _suggestions(query, catalog);

    final visibleLabels = switch (widget.mode) {
      OnboardingSkillsDisplayMode.extractedOnly => widget.selected.toList()
        ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase())),
      OnboardingSkillsDisplayMode.manualStarters =>
        _manualVisibleLabels(widget.selected),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.mode == OnboardingSkillsDisplayMode.extractedOnly &&
            widget.selected.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              'No skills were detected from your resume. Tap + to add skills.',
              style: TextStyle(
                color: WorkNowBananiPalette.mutedForeground.withValues(alpha: 0.95),
                fontSize: 13,
                height: 1.35,
              ),
            ),
          ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (final label in visibleLabels)
              _skillChip(
                label: label,
                catalog: catalog,
                fill: fill,
                isSelected: _containsIgnoreCase(widget.selected, label),
                onToggle: widget.onToggle,
              ),
            _AnimatedInlineAddSkill(
              isExpanded: _isAdding,
              accentColor: widget.accentColor,
              controller: _queryController,
              focusNode: _queryFocus,
              onOpen: _openInlineInput,
              onClose: _closeInlineInput,
              onChanged: (_) => setState(() {}),
              onSubmitted: _submitSkill,
            ),
          ],
        ),
        if (_isAdding && query.trim().isNotEmpty) ...[
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final suggestion in suggestions)
                ActionChip(
                  label: Text(suggestion.displayLabel),
                  backgroundColor: widget.chipBackgroundColor,
                  side: BorderSide(
                    color: widget.accentColor.withValues(alpha: 0.35),
                  ),
                  labelStyle: const TextStyle(color: Color(0xFFE2E8F0)),
                  onPressed: () => _submitSkill(suggestion.label),
                ),
              if (suggestions.isEmpty)
                ActionChip(
                  label: Text('Add "${query.trim()}"'),
                  backgroundColor: widget.accentColor.withValues(alpha: 0.12),
                  side: BorderSide(
                    color: widget.accentColor.withValues(alpha: 0.5),
                  ),
                  labelStyle: const TextStyle(color: Colors.white),
                  onPressed: () => _submitSkill(query),
                ),
            ],
          ),
        ],
      ],
    );
  }

  static List<String> _manualVisibleLabels(Set<String> selected) {
    final starters = HospitalitySkills.manualOnboardingStarters;
    final extras = selected
        .where((s) => !starters.any((t) => t.toLowerCase() == s.toLowerCase()))
        .toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return [...starters, ...extras];
  }

  static bool _containsIgnoreCase(Set<String> set, String label) {
    final lower = label.toLowerCase();
    return set.any((s) => s.toLowerCase() == lower);
  }

  Widget _skillChip({
    required String label,
    required List<HospitalitySkill> catalog,
    required Color fill,
    required bool isSelected,
    required ValueChanged<String> onToggle,
  }) {
    HospitalitySkill? match;
    for (final s in catalog) {
      if (s.label.toLowerCase() == label.toLowerCase()) {
        match = s;
        break;
      }
    }
    final skill = match ?? HospitalitySkill.fromLabel(label);

    return FilterChip(
      label: Text(skill.displayLabel),
      selected: isSelected,
      selectedColor: fill,
      checkmarkColor: widget.accentColor,
      backgroundColor: widget.chipBackgroundColor,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : const Color(0xFFE2E8F0),
        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
        fontSize: 13,
      ),
      side: BorderSide(
        color: isSelected
            ? widget.accentColor.withValues(alpha: 0.55)
            : Colors.transparent,
      ),
      onSelected: (_) => onToggle(skill.label),
    );
  }
}

class _AnimatedInlineAddSkill extends StatelessWidget {
  const _AnimatedInlineAddSkill({
    required this.isExpanded,
    required this.accentColor,
    required this.controller,
    required this.focusNode,
    required this.onOpen,
    required this.onClose,
    required this.onChanged,
    required this.onSubmitted,
  });

  final bool isExpanded;
  final Color accentColor;
  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onOpen;
  final VoidCallback onClose;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      width: isExpanded ? 230 : 44,
      height: 44,
      decoration: BoxDecoration(
        color: accentColor.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: accentColor.withValues(alpha: 0.55),
          width: 1.5,
        ),
      ),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 180),
        switchInCurve: Curves.easeOut,
        switchOutCurve: Curves.easeIn,
        child: isExpanded
            ? Row(
                key: const ValueKey('inline-input'),
                children: [
                  const SizedBox(width: 10),
                  Icon(Icons.add_rounded, color: accentColor, size: 22),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: controller,
                      focusNode: focusNode,
                      autofocus: false,
                      keyboardType: TextInputType.text,
                      textInputAction: TextInputAction.done,
                      style: const TextStyle(
                        color: Color(0xFFE2E8F0),
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                      decoration: const InputDecoration(
                        hintText: 'Add skill',
                        hintStyle: TextStyle(
                          color: WorkNowBananiPalette.mutedForeground,
                          fontSize: 13,
                        ),
                        isDense: true,
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                      ),
                      onChanged: onChanged,
                      onSubmitted: onSubmitted,
                    ),
                  ),
                  InkWell(
                    borderRadius: BorderRadius.circular(999),
                    onTap: onClose,
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8),
                      child: Icon(
                        Icons.close_rounded,
                        color: WorkNowBananiPalette.mutedForeground,
                        size: 18,
                      ),
                    ),
                  ),
                ],
              )
            : Material(
                key: const ValueKey('plus-only'),
                color: Colors.transparent,
                child: InkWell(
                  onTap: onOpen,
                  customBorder: const CircleBorder(),
                  child: Center(
                    child: Icon(Icons.add_rounded, color: accentColor, size: 26),
                  ),
                ),
              ),
      ),
    );
  }
}
