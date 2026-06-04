import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../core/theme/worknow_banani_palette.dart';
import '../../../core/ui/banani_responsive.dart';
import 'banani_onboarding_widgets.dart';
import 'banani_responsive_page.dart';

/// Full-screen Banani auth shell with back navigation.
class BananiAuthScaffold extends StatelessWidget {
  const BananiAuthScaffold({
    super.key,
    required this.body,
    this.onBack,
    this.bottom,
  });

  final Widget body;
  final VoidCallback? onBack;
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: WorkNowBananiPalette.background,
      body: BananiResponsivePage(
        maxWidth: BananiBreakpoints.flowMaxWidth(context),
        padding: BananiBreakpoints.pagePadding(context),
        child: BananiResponsiveAuthFrame(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (onBack != null) BananiBackButton(onPressed: onBack!),
              Expanded(child: body),
              ?bottom,
            ],
          ),
        ),
      ),
    );
  }
}

class BananiAuthField extends StatelessWidget {
  const BananiAuthField({
    super.key,
    required this.label,
    required this.controller,
    this.hintText,
    this.obscureText = false,
    this.keyboardType,
    this.validator,
    this.prefixIcon,
    this.suffixIcon,
    this.onToggleObscure,
  });

  final String label;
  final TextEditingController controller;
  final String? hintText;
  final bool obscureText;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final IconData? prefixIcon;
  final IconData? suffixIcon;
  final VoidCallback? onToggleObscure;

  static const BorderRadius _pillRadius = BorderRadius.all(Radius.circular(999));

  InputBorder _fieldBorder(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: _pillRadius,
      borderSide: BorderSide(color: color, width: width),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: const TextStyle(
            color: WorkNowBananiPalette.mutedForeground,
            fontSize: 12,
            fontWeight: FontWeight.w600,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          obscureText: obscureText,
          keyboardType: keyboardType,
          validator: validator,
          style: const TextStyle(
            color: WorkNowBananiPalette.foreground,
            fontSize: 16,
          ),
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: TextStyle(
              color: WorkNowBananiPalette.mutedForeground.withValues(alpha: 0.62),
              fontSize: 16,
            ),
            filled: true,
            fillColor: WorkNowBananiPalette.input,
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            prefixIcon: prefixIcon != null
                ? Icon(prefixIcon, size: 20, color: WorkNowBananiPalette.mutedForeground)
                : null,
            suffixIcon: suffixIcon != null
                ? IconButton(
                    onPressed: onToggleObscure,
                    icon: Icon(
                      suffixIcon,
                      size: 20,
                      color: WorkNowBananiPalette.mutedForeground,
                    ),
                  )
                : null,
            border: _fieldBorder(WorkNowBananiPalette.border),
            enabledBorder: _fieldBorder(WorkNowBananiPalette.border),
            focusedBorder: _fieldBorder(WorkNowBananiPalette.primary, width: 1.5),
            errorBorder: _fieldBorder(WorkNowBananiPalette.primary),
            focusedErrorBorder: _fieldBorder(WorkNowBananiPalette.primary, width: 1.5),
          ),
        ),
      ],
    );
  }
}

/// Vertically centers auth content with slightly more space below than above.
class BananiAuthCenteredBody extends StatelessWidget {
  const BananiAuthCenteredBody({
    super.key,
    required this.child,
    this.scrollController,
  });

  final Widget child;
  final ScrollController? scrollController;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final height = constraints.maxHeight;
        return SingleChildScrollView(
          controller: scrollController,
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: height),
            child: Align(
              alignment: const Alignment(0, -0.06),
              child: Padding(
                padding: EdgeInsets.only(
                  top: height * 0.04,
                  bottom: height * 0.1,
                ),
                child: child,
              ),
            ),
          ),
        );
      },
    );
  }
}

class BananiAuthDivider extends StatelessWidget {
  const BananiAuthDivider({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Divider(color: WorkNowBananiPalette.border, height: 1)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            label.toUpperCase(),
            style: const TextStyle(
              color: WorkNowBananiPalette.mutedForeground,
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
            ),
          ),
        ),
        const Expanded(child: Divider(color: WorkNowBananiPalette.border, height: 1)),
      ],
    );
  }
}

class BananiGoogleAuthButton extends StatelessWidget {
  const BananiGoogleAuthButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: isLoading ? null : onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: WorkNowBananiPalette.input,
          foregroundColor: WorkNowBananiPalette.foreground,
          side: const BorderSide(color: WorkNowBananiPalette.border),
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(WorkNowBananiPalette.radiusMd),
          ),
        ),
        child: isLoading
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const FaIcon(
                    FontAwesomeIcons.google,
                    size: 16,
                    color: Color(0xFFEA4335),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    label,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
      ),
    );
  }
}

class BananiAuthLinkRow extends StatelessWidget {
  const BananiAuthLinkRow({
    super.key,
    required this.prompt,
    required this.actionLabel,
    required this.onTap,
  });

  final String prompt;
  final String actionLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            prompt,
            style: const TextStyle(
              color: WorkNowBananiPalette.mutedForeground,
              fontSize: 14,
            ),
          ),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: Text(
              actionLabel,
              style: const TextStyle(
                color: WorkNowBananiPalette.primary,
                fontSize: 14,
                fontWeight: FontWeight.w800,
                decoration: TextDecoration.underline,
                decorationColor: WorkNowBananiPalette.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class BananiAuthCheckboxTile extends StatelessWidget {
  const BananiAuthCheckboxTile({
    super.key,
    required this.value,
    required this.onChanged,
    required this.child,
  });

  final bool value;
  final ValueChanged<bool?> onChanged;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: WorkNowBananiPalette.input.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(WorkNowBananiPalette.radiusMd),
        border: Border.all(color: WorkNowBananiPalette.border.withValues(alpha: 0.4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 20,
            height: 20,
            child: Checkbox(
              value: value,
              onChanged: onChanged,
              activeColor: WorkNowBananiPalette.primary,
              checkColor: Colors.white,
              side: const BorderSide(color: WorkNowBananiPalette.primary),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(child: child),
        ],
      ),
    );
  }
}
