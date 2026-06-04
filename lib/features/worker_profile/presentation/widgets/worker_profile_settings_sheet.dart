import 'package:flutter/material.dart';

import '../../../../core/ui/worknow_snackbar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../auth/presentation/controllers/auth_action_controller.dart';
import '../pages/worker_profile_form_page.dart';
import '../theme/worker_profile_summary_theme.dart';

/// Account settings: edit profile, notifications, sign out.
Future<void> showWorkerProfileSettingsSheet(
  BuildContext context,
  WidgetRef ref,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => _WorkerProfileSettingsSheet(
      parentRef: ref,
      onClose: () => Navigator.of(sheetContext).pop(),
    ),
  );
}

class _WorkerProfileSettingsSheet extends ConsumerStatefulWidget {
  const _WorkerProfileSettingsSheet({
    required this.parentRef,
    required this.onClose,
  });

  final WidgetRef parentRef;
  final VoidCallback onClose;

  @override
  ConsumerState<_WorkerProfileSettingsSheet> createState() =>
      _WorkerProfileSettingsSheetState();
}

class _WorkerProfileSettingsSheetState
    extends ConsumerState<_WorkerProfileSettingsSheet> {
  bool _notificationsEnabled = true;
  bool _signingOut = false;

  Future<void> _onNotificationsChanged(bool enabled) async {
    if (enabled) {
      _setNotificationsEnabled(true);
      return;
    }

    final confirmed = await _confirmDisableNotifications(context);
    if (confirmed == true && mounted) {
      _setNotificationsEnabled(false);
    }
  }

  void _setNotificationsEnabled(bool enabled) {
    setState(() => _notificationsEnabled = enabled);
    context.showWorkNowSnackBar(
      enabled ? 'Notifications enabled' : 'Notifications disabled',
      variant: enabled
          ? WorkNowSnackBarVariant.success
          : WorkNowSnackBarVariant.info,
    );
  }

  Future<bool?> _confirmDisableNotifications(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: WorkerProfileDarkTheme.cardSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Turn off notifications?',
          style: TextStyle(
            color: WorkerProfileDarkTheme.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: const Text(
          'You won\'t receive alerts for new matches, messages, or '
          'schedule updates while notifications are off.',
          style: TextStyle(
            color: WorkerProfileDarkTheme.textSecondary,
            height: 1.45,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text(
              'Cancel',
              style: TextStyle(color: WorkerProfileDarkTheme.textMuted),
            ),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: WorkerProfileDarkTheme.accentBlue,
            ),
            child: const Text('Turn off'),
          ),
        ],
      ),
    );
  }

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
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Container(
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
          padding: EdgeInsets.fromLTRB(20, 12, 20, 16 + bottomInset),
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
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: WorkerProfileDarkTheme.tintedIconBox(
                      WorkerProfileDarkTheme.textMuted,
                    ),
                    child: const Icon(
                      Icons.settings_rounded,
                      color: WorkerProfileDarkTheme.textMuted,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Settings',
                      style: TextStyle(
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
                    onPressed: widget.onClose,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                'Manage your account and app preferences.',
                style: TextStyle(
                  fontSize: 13,
                  color: WorkerProfileDarkTheme.textMuted,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 16),
              _SettingsTile(
                icon: Icons.edit_rounded,
                iconColor: WorkerProfileDarkTheme.accentViolet,
                label: 'Edit Profile',
                subtitle: 'Update your name, skills, and info',
                onTap: () {
                  widget.onClose();
                  context.go(WorkerProfileFormPage.routePath);
                },
              ),
              const _SettingsDivider(),
              _SettingsTile(
                icon: Icons.notifications_rounded,
                iconColor: WorkerProfileDarkTheme.accentCyan,
                label: 'Notifications',
                subtitle: _notificationsEnabled ? 'Enabled' : 'Disabled',
                trailing: Switch.adaptive(
                  value: _notificationsEnabled,
                  onChanged: _onNotificationsChanged,
                  activeThumbColor: WorkerProfileDarkTheme.accentViolet,
                  activeTrackColor: WorkerProfileDarkTheme.accentViolet
                      .withValues(alpha: 0.35),
                ),
              ),
              const _SettingsDivider(),
              _SettingsTile(
                icon: Icons.logout_rounded,
                iconColor: const Color(0xFFF87171),
                label: 'Sign Out',
                subtitle: 'Log out of your account',
                labelColor: const Color(0xFFF87171),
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
    required this.label,
    this.subtitle,
    this.onTap,
    this.trailing,
    this.labelColor,
    this.isLoading = false,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String? subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;
  final Color? labelColor;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: WorkerProfileDarkTheme.cardSurface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: WorkerProfileDarkTheme.tintedIconBox(iconColor),
                child: Icon(icon, color: iconColor, size: 18),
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
                        color:
                            labelColor ?? WorkerProfileDarkTheme.textPrimary,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        style: const TextStyle(
                          fontSize: 12,
                          color: WorkerProfileDarkTheme.textMuted,
                        ),
                      ),
                  ],
                ),
              ),
              if (isLoading)
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: WorkerProfileDarkTheme.accentGold,
                  ),
                )
              else if (trailing != null)
                trailing!
              else if (onTap != null)
                const Icon(
                  Icons.chevron_right_rounded,
                  color: WorkerProfileDarkTheme.textDim,
                  size: 22,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingsDivider extends StatelessWidget {
  const _SettingsDivider();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 6),
      child: Divider(
        height: 1,
        indent: 46,
        color: WorkerProfileDarkTheme.divider,
      ),
    );
  }
}
