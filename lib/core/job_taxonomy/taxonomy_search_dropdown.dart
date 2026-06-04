import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Searchable picker for long taxonomy lists (roles, sectors).
class TaxonomySearchDropdown extends StatefulWidget {
  const TaxonomySearchDropdown({
    required this.label,
    required this.hint,
    required this.value,
    required this.options,
    required this.onChanged,
    this.optionLabel,
    super.key,
  });

  final String label;
  final String hint;
  final String? value;
  final List<String> options;
  final ValueChanged<String?> onChanged;

  /// Maps stored value → display label (e.g. sector id → label).
  final String Function(String value)? optionLabel;

  @override
  State<TaxonomySearchDropdown> createState() => _TaxonomySearchDropdownState();
}

class _TaxonomySearchDropdownState extends State<TaxonomySearchDropdown> {
  String _query = '';

  String _displayFor(String? v) {
    if (v == null || v.isEmpty) return widget.hint;
    return widget.optionLabel?.call(v) ?? v;
  }

  List<String> _filteredForQuery(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return widget.options;
    return widget.options
        .where((o) {
          final label = widget.optionLabel?.call(o) ?? o;
          return label.toLowerCase().contains(q) ||
              o.toLowerCase().contains(q);
        })
        .toList(growable: false);
  }

  Future<void> _openPicker() async {
    _query = '';
    final picked = await showModalBottomSheet<String?>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final filtered = _filteredForQuery(_query);
            return Padding(
              padding: EdgeInsets.fromLTRB(
                16,
                16,
                16,
                MediaQuery.paddingOf(context).bottom + 12,
              ),
              child: Align(
                alignment: Alignment.bottomCenter,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.sizeOf(context).height * 0.55,
                  ),
                  child: Material(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 14, 8, 0),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  widget.label,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: AppTheme.textPrimary,
                                  ),
                                ),
                              ),
                              IconButton(
                                onPressed: () => Navigator.pop(context),
                                icon: const Icon(Icons.close_rounded),
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                          child: TextField(
                            autofocus: true,
                            decoration: InputDecoration(
                              hintText: 'Search…',
                              prefixIcon: const Icon(Icons.search_rounded),
                              filled: true,
                              fillColor: AppTheme.background,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: AppTheme.elevated,
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: AppTheme.elevated,
                                ),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                            ),
                            onChanged: (v) =>
                                setModalState(() => _query = v),
                          ),
                        ),
                        Flexible(
                          child: ListView(
                            shrinkWrap: true,
                            children: [
                              ListTile(
                                title: Text(
                                  widget.hint,
                                  style: const TextStyle(
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                                onTap: () => Navigator.pop(context, null),
                              ),
                              ...filtered.map(
                                (option) {
                                  final label =
                                      widget.optionLabel?.call(option) ??
                                      option;
                                  final selected = widget.value == option;
                                  return ListTile(
                                    title: Text(
                                      label,
                                      style: TextStyle(
                                        fontWeight: selected
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                        color: selected
                                            ? AppTheme.primaryTeal
                                            : AppTheme.textPrimary,
                                      ),
                                    ),
                                    trailing: selected
                                        ? const Icon(
                                            Icons.check_rounded,
                                            color: AppTheme.primaryTeal,
                                          )
                                        : null,
                                    onTap: () =>
                                        Navigator.pop(context, option),
                                  );
                                },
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
    if (!mounted) return;
    if (picked != widget.value) {
      widget.onChanged(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Material(
          color: AppTheme.background,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            onTap: _openPicker,
            borderRadius: BorderRadius.circular(14),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppTheme.elevated),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      _displayFor(widget.value),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: widget.value == null
                            ? AppTheme.textSecondary
                            : AppTheme.textPrimary,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.unfold_more_rounded,
                    color: AppTheme.textSecondary,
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
