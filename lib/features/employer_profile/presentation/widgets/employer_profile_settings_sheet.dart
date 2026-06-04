import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/ui/worknow_snackbar.dart';
import '../theme/employer_profile_form_theme.dart';
import '../../../auth/presentation/controllers/auth_action_controller.dart';
import '../../../billing/presentation/pages/employer_billing_page.dart';
import '../pages/employer_profile_form_page.dart';

Future<void> showEmployerProfileSettingsSheet(
  BuildContext context,
  WidgetRef ref,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => _EmployerProfileSettingsSheet(
      parentRef: ref,
      onClose: () => Navigator.of(sheetContext).pop(),
    ),
  );
}

class _EmployerProfileSettingsSheet extends ConsumerStatefulWidget {
  const _EmployerProfileSettingsSheet({
    required this.parentRef,
    required this.onClose,
  });

  final WidgetRef parentRef;
  final VoidCallback onClose;

  @override
  ConsumerState<_EmployerProfileSettingsSheet> createState() =>
      _EmployerProfileSettingsSheetState();
}

class _EmployerProfileSettingsSheetState
    extends ConsumerState<_EmployerProfileSettingsSheet> {
  bool _notificationsEnabled = true;
  bool _signingOut = false;

  Future<void> _signOut() async {
    if (_signingOut) return;
    setState(() => _signingOut = true);
    // Close the bottom sheet before auth redirect kicks in to avoid
    // navigator lock assertions from overlapping route transitions.
    if (mounted) {
      Navigator.of(context).pop();
    }
    await widget.parentRef.read(authActionControllerProvider.notifier).signOut();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x22000000),
            blurRadius: 24,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(20, 12, 20, 16 + bottom),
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
              const Row(
                children: [
                  Icon(Icons.settings_rounded, color: Color(0xFF64748B)),
                  SizedBox(width: 10),
                  Text(
                    'Settings',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _SettingsTile(
                icon: Icons.edit_rounded,
                iconColor: EmployerProfileFormTheme.accent,
                iconBg: const Color(0xFFF5F3FF),
                label: 'Edit company info',
                subtitle: 'Update name, description, and contact',
                onTap: () {
                  widget.onClose();
                  context.go(EmployerProfileFormPage.routePath);
                },
              ),
              const _SheetDivider(),
              _SettingsTile(
                icon: Icons.payments_rounded,
                iconColor: const Color(0xFF0D9488),
                iconBg: const Color(0xFFCCFBF1),
                label: 'Monthly',
                subtitle: 'Manage your plan',
                onTap: () {
                  widget.onClose();
                  context.go(EmployerBillingPage.routePath);
                },
              ),
              const _SheetDivider(),
              _SettingsTile(
                icon: Icons.notifications_rounded,
                iconColor: EmployerProfileFormTheme.accent,
                iconBg: const Color(0xFFE0F2FE),
                label: 'Notifications',
                subtitle: _notificationsEnabled ? 'Enabled' : 'Disabled',
                trailing: Switch.adaptive(
                  value: _notificationsEnabled,
                  onChanged: (val) {
                    setState(() => _notificationsEnabled = val);
                    context.showWorkNowSnackBar(
                      val
                          ? 'Notifications enabled'
                          : 'Notifications disabled',
                      variant: val
                          ? WorkNowSnackBarVariant.success
                          : WorkNowSnackBarVariant.info,
                    );
                  },
                  activeThumbColor: EmployerProfileFormTheme.accent,
                ),
              ),
              const _SheetDivider(),
              _SettingsTile(
                icon: Icons.logout_rounded,
                iconColor: const Color(0xFFEF4444),
                iconBg: const Color(0xFFFEF2F2),
                label: 'Sign out',
                subtitle: 'Log out of your account',
                labelColor: const Color(0xFFEF4444),
                isLoading: _signingOut,
                onTap: _signingOut ? null : _signOut,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.label,
    this.subtitle,
    this.onTap,
    this.trailing,
    this.labelColor,
    this.isLoading = false,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String label;
  final String? subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;
  final Color? labelColor;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: labelColor ?? const Color(0xFF1E293B),
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (isLoading)
                const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else if (trailing != null)
                trailing!
              else if (onTap != null)
                const Icon(
                  Icons.chevron_right_rounded,
                  color: Color(0xFF94A3B8),
                  size: 22,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SheetDivider extends StatelessWidget {
  const _SheetDivider();

  @override
  Widget build(BuildContext context) {
    return const Divider(height: 1, color: Color(0xFFF1F5F9));
  }
}
