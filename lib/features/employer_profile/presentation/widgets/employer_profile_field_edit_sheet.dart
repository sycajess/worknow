import 'package:flutter/material.dart';

import '../../../../core/theme/employer_ui_theme.dart';
import '../../../../core/ui/worknow_snackbar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/cache/employer_profile_memory_cache.dart';
import '../../domain/models/employer_profile.dart';
import '../providers/employer_profile_providers.dart';
import '../validation/employer_profile_form_validators.dart';

enum EmployerProfileEditableField {
  companyName,
  location,
  description,
  contactName,
  contactEmail,
  contactPhone,
}

/// Opens a focused bottom sheet to edit one employer profile field.
Future<bool?> showEmployerProfileFieldEditSheet({
  required BuildContext context,
  required WidgetRef ref,
  required EmployerProfile profile,
  required EmployerProfileEditableField field,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetContext) {
      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: _EmployerProfileFieldEditSheet(
          profile: profile,
          field: field,
        ),
      );
    },
  );
}

class _EmployerProfileFieldEditSheet extends ConsumerStatefulWidget {
  const _EmployerProfileFieldEditSheet({
    required this.profile,
    required this.field,
  });

  final EmployerProfile profile;
  final EmployerProfileEditableField field;

  @override
  ConsumerState<_EmployerProfileFieldEditSheet> createState() =>
      _EmployerProfileFieldEditSheetState();
}

class _EmployerProfileFieldEditSheetState
    extends ConsumerState<_EmployerProfileFieldEditSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;
  bool _isSaving = false;

  _FieldMeta get _meta => _fieldMeta(widget.field);

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: _meta.initialValue(widget.profile));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    try {
      final repository = ref.read(employerProfileRepositoryProvider);
      final value = _controller.text.trim();
      final updated = _meta.apply(widget.profile, value).copyWith(
        updatedAt: DateTime.now(),
      );
      await repository.upsert(updated);
      EmployerProfileMemoryCache.instance.put(updated.uid, updated);
      ref.invalidate(employerProfileByCurrentUserProvider);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;
      context.showWorkNowSnackBar(
        'Unable to save. Check your connection and try again.',
        variant: WorkNowSnackBarVariant.error,
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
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
                    color: const Color(0xFFE2E8F0),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                _meta.title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1E293B),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _meta.subtitle,
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFF64748B),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _controller,
                maxLines: _meta.maxLines,
                autofocus: true,
                style: const TextStyle(color: Color(0xFF1E293B)),
                decoration: InputDecoration(
                  labelText: _meta.label,
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: _meta.validator,
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isSaving
                          ? null
                          : () => Navigator.of(context).pop(false),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: _isSaving ? null : _save,
                      style: FilledButton.styleFrom(
                        backgroundColor: EmployerUiTheme.accent,
                        foregroundColor: EmployerUiTheme.onAccent,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _isSaving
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
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FieldMeta {
  const _FieldMeta({
    required this.title,
    required this.subtitle,
    required this.label,
    required this.maxLines,
    required this.initialValue,
    required this.validator,
    required this.apply,
  });

  final String title;
  final String subtitle;
  final String label;
  final int maxLines;
  final String Function(EmployerProfile profile) initialValue;
  final String? Function(String? value) validator;
  final EmployerProfile Function(EmployerProfile profile, String value) apply;
}

_FieldMeta _fieldMeta(EmployerProfileEditableField field) {
  switch (field) {
    case EmployerProfileEditableField.companyName:
      return _FieldMeta(
        title: 'Company name',
        subtitle: 'Shown on your profile and job listings',
        label: 'Company name',
        maxLines: 1,
        initialValue: (p) => p.companyName,
        validator: (v) =>
            EmployerProfileFormValidators.requiredField(v, label: 'Company name'),
        apply: (p, v) => p.copyWith(companyName: v),
      );
    case EmployerProfileEditableField.location:
      return _FieldMeta(
        title: 'Business location',
        subtitle: 'Used for candidate matching in your area',
        label: 'City, state, or address',
        maxLines: 2,
        initialValue: (p) => p.location,
        validator: (v) =>
            EmployerProfileFormValidators.requiredField(v, label: 'Location'),
        apply: (p, v) => p.copyWith(location: v),
      );
    case EmployerProfileEditableField.description:
      return _FieldMeta(
        title: 'Company description',
        subtitle: 'Tell workers about your business',
        label: 'Description',
        maxLines: 5,
        initialValue: (p) => p.description,
        validator: (_) => null,
        apply: (p, v) => p.copyWith(description: v),
      );
    case EmployerProfileEditableField.contactName:
      return _FieldMeta(
        title: 'Contact name',
        subtitle: 'Primary hiring contact for your company',
        label: 'Contact name',
        maxLines: 1,
        initialValue: (p) => p.contactName,
        validator: (v) => EmployerProfileFormValidators.requiredField(
          v,
          label: 'Contact name',
        ),
        apply: (p, v) => p.copyWith(contactName: v),
      );
    case EmployerProfileEditableField.contactEmail:
      return _FieldMeta(
        title: 'Contact email',
        subtitle: 'Email workers can reach you at',
        label: 'Email',
        maxLines: 1,
        initialValue: (p) => p.contactEmail,
        validator: EmployerProfileFormValidators.email,
        apply: (p, v) => p.copyWith(contactEmail: v),
      );
    case EmployerProfileEditableField.contactPhone:
      return _FieldMeta(
        title: 'Contact phone',
        subtitle: 'Phone number for hiring inquiries',
        label: 'Phone',
        maxLines: 1,
        initialValue: (p) => p.contactPhone,
        validator: (v) =>
            EmployerProfileFormValidators.requiredField(v, label: 'Phone'),
        apply: (p, v) => p.copyWith(contactPhone: v),
      );
  }
}
