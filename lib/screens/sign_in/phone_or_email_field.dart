import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';

/// Sign-in identifier: phone digits while typing, or any email address.
class PhoneOrEmailField extends StatelessWidget {
  const PhoneOrEmailField({
    super.key,
    required this.controller,
    this.textInputAction = TextInputAction.next,
    this.onChanged,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  static bool _looksLikeEmail(String v) => v.contains('@');

  @override
  Widget build(BuildContext context) {
    final isEmail = _looksLikeEmail(controller.text);
    return TextField(
      controller: controller,
      keyboardType: isEmail ? TextInputType.emailAddress : TextInputType.phone,
      textInputAction: textInputAction,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      decoration: InputDecoration(
        hintText: '0772 123 456 or you@example.com',
        prefixIcon: Icon(
          isEmail ? Icons.alternate_email_rounded : Icons.person_outline_rounded,
          color: AppColors.muted,
        ),
      ),
    );
  }
}
