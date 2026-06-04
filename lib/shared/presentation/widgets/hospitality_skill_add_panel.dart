import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/job_taxonomy/hospitality_skill.dart';
import '../../../core/job_taxonomy/job_taxonomy_providers.dart';
import '../../../core/theme/worknow_banani_palette.dart';

/// Compact in-page skill picker panel (no full-width side drawer).
Future<void> showHospitalitySkillAddPanel(
  BuildContext context, {
  required Set<String> selectedSkills,
  required ValueChanged<String> onSkillAdded,
}) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Close',
    barrierColor: Colors.black.withValues(alpha: 0.55),
    transitionDuration: const Duration(milliseconds: 180),
    pageBuilder: (context, animation, secondaryAnimation) {
      return const SizedBox.shrink();
    },
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final width = MediaQuery.sizeOf(context).width;
      final panelWidth = width >= 700 ? 460.0 : width * 0.94;
      final panelHeight = width >= 700 ? 430.0 : 400.0;

      return Center(
        child: FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.97, end: 1.0).animate(
              CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
            ),
            child: SizedBox(
              width: panelWidth,
              height: panelHeight,
              child: _HospitalitySkillAddPanel(
                selectedSkills: selectedSkills,
                onSkillAdded: (skill) {
                  onSkillAdded(skill);
                  Navigator.of(context).pop();
                },
                onClose: () => Navigator.of(context).pop(),
              ),
            ),
          ),
        ),
      );
    },
  );
}

class _HospitalitySkillAddPanel extends ConsumerStatefulWidget {
  const _HospitalitySkillAddPanel({
    required this.selectedSkills,
    required this.onSkillAdded,
    required this.onClose,
  });

  final Set<String> selectedSkills;
  final ValueChanged<String> onSkillAdded;
  final VoidCallback onClose;

  @override
  ConsumerState<_HospitalitySkillAddPanel> createState() =>
      _HospitalitySkillAddPanelState();
}

class _HospitalitySkillAddPanelState
    extends ConsumerState<_HospitalitySkillAddPanel> {
  final _queryController = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _queryController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  bool _isSelected(String label) {
    final lower = label.trim().toLowerCase();
    return widget.selectedSkills
        .any((s) => s.trim().toLowerCase() == lower);
  }

  List<HospitalitySkill> _suggestions(
    String query,
    List<HospitalitySkill> catalog,
  ) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return const [];

    return catalog
        .where((skill) => !_isSelected(skill.label))
        .where((skill) => skill.label.toLowerCase().contains(q))
        .take(12)
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(hospitalitySkillsCatalogProvider);
    final query = _queryController.text;
    final suggestions = _suggestions(query, catalog);
    final trimmed = query.trim();
    final canAddCustom = trimmed.isNotEmpty && !_isSelected(trimmed);
    final exactCatalogMatch = catalog.any(
      (s) => s.label.trim().toLowerCase() == trimmed.toLowerCase(),
    );

    return Material(
      color: WorkNowBananiPalette.background,
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: SafeArea(
        top: false,
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 12, 0),
              child: Row(
                children: [
                  IconButton(
                    onPressed: widget.onClose,
                    icon: const Icon(Icons.close_rounded, color: Colors.white),
                  ),
                  const Expanded(
                    child: Text(
                      'Add skill',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: TextField(
                controller: _queryController,
                focusNode: _focusNode,
                style: const TextStyle(color: Colors.white, fontSize: 16),
                decoration: InputDecoration(
                  hintText: 'Type to search, e.g. Bar…',
                  hintStyle: TextStyle(
                    color: WorkNowBananiPalette.mutedForeground.withValues(alpha: 0.85),
                  ),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: WorkNowBananiPalette.primary,
                  ),
                  filled: true,
                  fillColor: WorkNowBananiPalette.input,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(
                      color: WorkNowBananiPalette.carbonBorder.withValues(alpha: 0.8),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(
                      color: WorkNowBananiPalette.primary,
                      width: 1.5,
                    ),
                  ),
                ),
                textInputAction: TextInputAction.done,
                onChanged: (_) => setState(() {}),
                onSubmitted: (value) {
                  final skill = value.trim();
                  if (skill.isNotEmpty && !_isSelected(skill)) {
                    widget.onSkillAdded(skill);
                  }
                },
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
                children: [
                  if (trimmed.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 24,
                      ),
                      child: Text(
                        'Start typing to see suggestions from our hospitality catalog.',
                        style: TextStyle(
                          color: WorkNowBananiPalette.mutedForeground.withValues(alpha: 0.9),
                          fontSize: 14,
                          height: 1.4,
                        ),
                      ),
                    ),
                  for (final skill in suggestions)
                    _SuggestionTile(
                      label: skill.displayLabel,
                      onTap: () => widget.onSkillAdded(skill.label),
                    ),
                  if (canAddCustom && (!exactCatalogMatch || suggestions.isEmpty))
                    _SuggestionTile(
                      label: 'Add "$trimmed"',
                      leading: const Icon(
                        Icons.add_rounded,
                        color: WorkNowBananiPalette.primary,
                      ),
                      emphasized: true,
                      onTap: () => widget.onSkillAdded(trimmed),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SuggestionTile extends StatelessWidget {
  const _SuggestionTile({
    required this.label,
    required this.onTap,
    this.leading,
    this.emphasized = false,
  });

  final String label;
  final VoidCallback onTap;
  final Widget? leading;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: emphasized
            ? WorkNowBananiPalette.primary.withValues(alpha: 0.12)
            : WorkNowBananiPalette.input,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Row(
              children: [
                if (leading != null) ...[
                  leading!,
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      color: emphasized ? Colors.white : const Color(0xFFE2E8F0),
                      fontSize: 15,
                      fontWeight: emphasized ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
                Icon(
                  Icons.north_west_rounded,
                  size: 18,
                  color: emphasized
                      ? WorkNowBananiPalette.primary
                      : WorkNowBananiPalette.mutedForeground,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
