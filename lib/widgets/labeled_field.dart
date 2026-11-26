import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_dims.dart';

/// Label above a field with optional trailing hint ("Optional", "At least 8
/// characters") and error text below. Wraps TextField for consistent spacing.
class LabeledField extends StatelessWidget {
  const LabeledField({
    super.key,
    required this.label,
    this.hint,
    this.errorText,
    this.child,
    this.textStyle,
  });

  final String label;
  final String? hint;
  final String? errorText;
  final Widget? child;
  final TextStyle? textStyle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(label, style: textStyle ?? _labelStyle(context)),
            ),
            if (hint != null)
              Text(hint!, style: _labelStyle(context).copyWith(color: AppColors.muted)),
          ],
        ),
        const SizedBox(height: AppDims.sm),
        child ?? const SizedBox.shrink(),
        if (errorText != null) ...[
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Icons.error_rounded, size: 15, color: AppColors.error),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  errorText!,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  static TextStyle _labelStyle(BuildContext context) =>
      Theme.of(context).textTheme.titleSmall!.copyWith(
        fontWeight: FontWeight.w600,
      );
}

/// Password field with show/hide eye toggle. Obscure state is local view
/// state, not VM state.
class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.errorText,
    this.textInputAction = TextInputAction.done,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String label;
  final String? hint;
  final String? errorText;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onSubmitted;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _obscured = true;

  @override
  Widget build(BuildContext context) {
    return LabeledField(
      label: widget.label,
      hint: widget.hint,
      errorText: widget.errorText,
      child: TextField(
        controller: widget.controller,
        obscureText: _obscured,
        textInputAction: widget.textInputAction,
        onSubmitted: widget.onSubmitted,
        decoration: InputDecoration(
          suffixIcon: IconButton(
            icon: Icon(
              _obscured ? Icons.visibility_off_rounded : Icons.visibility_rounded,
              color: AppColors.muted,
            ),
            onPressed: () => setState(() => _obscured = !_obscured),
            tooltip: _obscured ? 'Show password' : 'Hide password',
          ),
        ),
      ),
    );
  }
}
