import 'package:flutter/material.dart';

import '../theme/worker_profile_summary_theme.dart';

/// Tappable field that opens a bottom sheet — avoids [DropdownButtonFormField]
/// layout/hit-test issues inside scrollable profile forms.
class WorkerProfileChoiceField extends StatefulWidget {
  const WorkerProfileChoiceField({
    required this.label,
    required this.hint,
    required this.value,
    required this.options,
    required this.onChanged,
    this.enableSearch = false,
    super.key,
  });

  final String label;
  final String hint;
  final String? value;
  final List<WorkerProfileChoiceOption> options;
  final ValueChanged<String?> onChanged;
  final bool enableSearch;

  @override
  State<WorkerProfileChoiceField> createState() => _WorkerProfileChoiceFieldState();
}

class WorkerProfileChoiceOption {
  const WorkerProfileChoiceOption({
    required this.value,
    required this.label,
  });

  final String? value;
  final String label;
}

class _WorkerProfileChoiceFieldState extends State<WorkerProfileChoiceField> {
  String _query = '';

  String get _displayText {
    if (widget.value == null || widget.value!.isEmpty) {
      return widget.hint;
    }
    for (final option in widget.options) {
      if (option.value == widget.value) {
        return option.label;
      }
    }
    return widget.value!;
  }

  List<WorkerProfileChoiceOption> _filteredOptions() {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) {
      return widget.options;
    }
    return widget.options
        .where(
          (o) =>
              o.label.toLowerCase().contains(q) ||
              (o.value?.toLowerCase().contains(q) ?? false),
        )
        .toList(growable: false);
  }

  Future<void> _openPicker() async {
    _query = '';
    final picked = await showModalBottomSheet<String?>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final filtered = _filteredOptions();
            final bottom = MediaQuery.paddingOf(context).bottom;

            return Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, bottom + 12),
              child: Align(
                alignment: Alignment.bottomCenter,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.sizeOf(context).height * 0.6,
                  ),
                  child: Material(
                    color: WorkerProfileDarkTheme.cardSurface,
                    borderRadius: BorderRadius.circular(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 14, 8, 0),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  widget.label,
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                    color: WorkerProfileDarkTheme.textPrimary,
                                  ),
                                ),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.close_rounded,
                                  color: WorkerProfileDarkTheme.textMuted,
                                ),
                                onPressed: () => Navigator.pop(sheetContext),
                              ),
                            ],
                          ),
                        ),
                        if (widget.enableSearch) ...[
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                            child: TextField(
                              onChanged: (v) =>
                                  setModalState(() => _query = v),
                              style: const TextStyle(
                                color: WorkerProfileDarkTheme.textPrimary,
                              ),
                              decoration: InputDecoration(
                                hintText: 'Search…',
                                hintStyle: const TextStyle(
                                  color: WorkerProfileDarkTheme.textDim,
                                ),
                                prefixIcon: const Icon(
                                  Icons.search_rounded,
                                  color: WorkerProfileDarkTheme.textMuted,
                                ),
                                filled: true,
                                fillColor: WorkerProfileDarkTheme.cardElevated,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(
                                    color: WorkerProfileDarkTheme.borderSubtle,
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(
                                    color: WorkerProfileDarkTheme.borderSubtle,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                        Flexible(
                          child: ListView(
                            shrinkWrap: true,
                            children: [
                              for (final option in filtered)
                                ListTile(
                                  title: Text(
                                    option.label,
                                    style: TextStyle(
                                      fontWeight: widget.value == option.value
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color: widget.value == option.value
                                          ? WorkerProfileDarkTheme.accentBlue
                                          : WorkerProfileDarkTheme.textPrimary,
                                    ),
                                  ),
                                  trailing: widget.value == option.value
                                      ? const Icon(
                                          Icons.check_rounded,
                                          color: WorkerProfileDarkTheme.accentBlue,
                                        )
                                      : null,
                                  onTap: () =>
                                      Navigator.pop(sheetContext, option.value),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    if (!mounted || picked == widget.value) {
      return;
    }
    widget.onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final hasValue = widget.value != null && widget.value!.isNotEmpty;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          widget.label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: WorkerProfileDarkTheme.textMuted,
          ),
        ),
        const SizedBox(height: 8),
        Material(
          color: WorkerProfileDarkTheme.cardElevated,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            onTap: _openPicker,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: WorkerProfileDarkTheme.borderSubtle),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      _displayText,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: hasValue
                            ? WorkerProfileDarkTheme.textPrimary
                            : WorkerProfileDarkTheme.textDim,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.unfold_more_rounded,
                    color: WorkerProfileDarkTheme.textMuted,
                    size: 22,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
