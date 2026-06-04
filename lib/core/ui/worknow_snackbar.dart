import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

enum WorkNowSnackBarVariant { info, success, error, warning }

/// Branded snackbars used across employer and worker flows.
abstract final class WorkNowSnackBar {
  static const Duration defaultDuration = Duration(seconds: 3);

  static void show(
    BuildContext context,
    String message, {
    WorkNowSnackBarVariant variant = WorkNowSnackBarVariant.info,
    IconData? icon,
    Duration duration = defaultDuration,
    SnackBarAction? action,
  }) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        build(
          message: message,
          variant: variant,
          icon: icon,
          duration: duration,
          action: action,
        ),
      );
  }

  static SnackBar build({
    required String message,
    WorkNowSnackBarVariant variant = WorkNowSnackBarVariant.info,
    IconData? icon,
    Duration duration = defaultDuration,
    SnackBarAction? action,
    Widget? content,
  }) {
    final style = _styleFor(variant);
    return SnackBar(
      behavior: SnackBarBehavior.floating,
      backgroundColor: style.backgroundColor,
      elevation: 8,
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 20),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: style.borderColor),
      ),
      duration: duration,
      action: action,
      content:
          content ??
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                icon ?? style.icon,
                color: style.iconColor,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: TextStyle(
                    color: style.textColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
    );
  }

  static _SnackStyle _styleFor(WorkNowSnackBarVariant variant) {
    switch (variant) {
      case WorkNowSnackBarVariant.success:
        return const _SnackStyle(
          backgroundColor: Color(0xFF14532D),
          borderColor: Color(0xFF22C55E),
          textColor: Color(0xFFECFDF5),
          iconColor: Color(0xFF6EE7B7),
          icon: Icons.check_circle_rounded,
        );
      case WorkNowSnackBarVariant.error:
        return const _SnackStyle(
          backgroundColor: Color(0xFF4C0519),
          borderColor: Color(0xFFFF5D73),
          textColor: Color(0xFFFFF1F2),
          iconColor: Color(0xFFFDA4AF),
          icon: Icons.error_outline_rounded,
        );
      case WorkNowSnackBarVariant.warning:
        return const _SnackStyle(
          backgroundColor: Color(0xFF451A03),
          borderColor: Color(0xFFF59E0B),
          textColor: Color(0xFFFFFBEB),
          iconColor: Color(0xFFFCD34D),
          icon: Icons.warning_amber_rounded,
        );
      case WorkNowSnackBarVariant.info:
        return const _SnackStyle(
          backgroundColor: AppTheme.elevated,
          borderColor: Color(0xFF3B82F6),
          textColor: AppTheme.textPrimary,
          iconColor: AppTheme.primaryTeal,
          icon: Icons.info_outline_rounded,
        );
    }
  }
}

class _SnackStyle {
  const _SnackStyle({
    required this.backgroundColor,
    required this.borderColor,
    required this.textColor,
    required this.iconColor,
    required this.icon,
  });

  final Color backgroundColor;
  final Color borderColor;
  final Color textColor;
  final Color iconColor;
  final IconData icon;
}

extension WorkNowSnackBarContext on BuildContext {
  void showWorkNowSnackBar(
    String message, {
    WorkNowSnackBarVariant variant = WorkNowSnackBarVariant.info,
    IconData? icon,
    Duration duration = WorkNowSnackBar.defaultDuration,
    SnackBarAction? action,
  }) {
    WorkNowSnackBar.show(
      this,
      message,
      variant: variant,
      icon: icon,
      duration: duration,
      action: action,
    );
  }
}

extension WorkNowSnackBarMessenger on ScaffoldMessengerState {
  void showWorkNowSnackBar(
    String message, {
    WorkNowSnackBarVariant variant = WorkNowSnackBarVariant.info,
    IconData? icon,
    Duration duration = WorkNowSnackBar.defaultDuration,
    SnackBarAction? action,
  }) {
    hideCurrentSnackBar();
    showSnackBar(
      WorkNowSnackBar.build(
        message: message,
        variant: variant,
        icon: icon,
        duration: duration,
        action: action,
      ),
    );
  }
}
