import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/user_safe_error.dart';
import '../../../../core/ui/worknow_snackbar.dart';
import '../../domain/models/worker_profile.dart';
import '../providers/worker_profile_providers.dart';
import '../theme/worker_profile_summary_theme.dart';
import '../validation/worker_profile_form_validators.dart';

enum WorkerProfileQuickEditField {
  skills,
  availability,
  location,
}

Future<void> showWorkerProfileQuickEditSheet({
  required BuildContext context,
  required WidgetRef ref,
  required WorkerProfile profile,
  required WorkerProfileQuickEditField field,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => _WorkerProfileQuickEditSheet(
      parentRef: ref,
      profile: profile,
      field: field,
      onClose: () => Navigator.of(sheetContext).pop(),
    ),
  );
}

class _WorkerProfileQuickEditSheet extends ConsumerStatefulWidget {
  const _WorkerProfileQuickEditSheet({
    required this.parentRef,
    required this.profile,
    required this.field,
    required this.onClose,
  });

  final WidgetRef parentRef;
  final WorkerProfile profile;
  final WorkerProfileQuickEditField field;
  final VoidCallback onClose;

  @override
  ConsumerState<_WorkerProfileQuickEditSheet> createState() =>
      _WorkerProfileQuickEditSheetState();
}

class _WorkerProfileQuickEditSheetState
    extends ConsumerState<_WorkerProfileQuickEditSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: _initialText());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _initialText() {
    return switch (widget.field) {
      WorkerProfileQuickEditField.skills => widget.profile.skills.join(', '),
      WorkerProfileQuickEditField.availability => widget.profile.availability,
      WorkerProfileQuickEditField.location => widget.profile.location,
    };
  }

  String get _title => switch (widget.field) {
        WorkerProfileQuickEditField.skills => 'Edit skills',
        WorkerProfileQuickEditField.availability => 'Edit availability',
        WorkerProfileQuickEditField.location => 'Edit location',
      };

  String get _hint => switch (widget.field) {
        WorkerProfileQuickEditField.skills =>
          'e.g. Barista, Customer service, Retail',
        WorkerProfileQuickEditField.availability =>
          'e.g. Weekdays evenings, weekends',
        WorkerProfileQuickEditField.location => 'e.g. London, Manchester',
      };

  String get _label => switch (widget.field) {
        WorkerProfileQuickEditField.skills => 'Skills',
        WorkerProfileQuickEditField.availability => 'Availability',
        WorkerProfileQuickEditField.location => 'Location',
      };

  String? Function(String?) get _validator => switch (widget.field) {
        WorkerProfileQuickEditField.skills => (v) =>
            WorkerProfileFormValidators.commaSeparatedList(
              v,
              label: 'Skills',
            ),
        WorkerProfileQuickEditField.availability =>
          WorkerProfileFormValidators.availability,
        WorkerProfileQuickEditField.location =>
          WorkerProfileFormValidators.location,
      };

  int get _maxLines => widget.field == WorkerProfileQuickEditField.skills ? 4 : 2;

  List<String> _parseSkills(String raw) {
    return raw
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList(growable: false);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _saving = true);
    try {
      final now = DateTime.now();
      final trimmed = _controller.text.trim();
      final updated = switch (widget.field) {
        WorkerProfileQuickEditField.skills => widget.profile.copyWith(
            skills: _parseSkills(trimmed),
            updatedAt: now,
          ),
        WorkerProfileQuickEditField.availability => widget.profile.copyWith(
            availability: trimmed,
            updatedAt: now,
          ),
        WorkerProfileQuickEditField.location => widget.profile.copyWith(
            location: trimmed,
            updatedAt: now,
          ),
      };

      await widget.parentRef
          .read(workerProfileRepositoryProvider)
          .upsert(updated);
      widget.parentRef.invalidate(workerProfileByCurrentUserProvider);

      if (!mounted) {
        return;
      }
      widget.onClose();
      context.showWorkNowSnackBar(
        '$_label updated',
        variant: WorkNowSnackBarVariant.success,
      );
    } catch (error, stackTrace) {
      if (!mounted) {
        return;
      }
      context.showWorkNowSnackBar(
        userSafeErrorMessage(
          fallbackMessage: 'Unable to save $_label right now.',
          context: 'worker_profile_quick_edit_${widget.field.name}',
          error: error,
          stackTrace: stackTrace,
        ),
        variant: WorkNowSnackBarVariant.error,
      );
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final safeBottom = MediaQuery.paddingOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              WorkerProfileDarkTheme.bgMid,
              WorkerProfileDarkTheme.bgDeep,
            ],
          ),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(20, 12, 20, 16 + safeBottom),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: WorkerProfileDarkTheme.borderSubtle,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _title,
                          style: const TextStyle(
                            fontSize: 20,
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
                        tooltip: 'Close',
                        onPressed: _saving ? null : widget.onClose,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _controller,
                    validator: _validator,
                    maxLines: _maxLines,
                    textCapitalization: widget.field ==
                            WorkerProfileQuickEditField.location
                        ? TextCapitalization.words
                        : TextCapitalization.sentences,
                    style: const TextStyle(
                      color: WorkerProfileDarkTheme.textPrimary,
                    ),
                    decoration: InputDecoration(
                      labelText: _label,
                      hintText: _hint,
                      labelStyle: const TextStyle(
                        color: WorkerProfileDarkTheme.textMuted,
                      ),
                      hintStyle: const TextStyle(
                        color: WorkerProfileDarkTheme.textDim,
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
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: WorkerProfileDarkTheme.accentBlue,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: _saving ? null : _save,
                    style: FilledButton.styleFrom(
                      backgroundColor: WorkerProfileDarkTheme.accentBlue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: _saving
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text('Save'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
