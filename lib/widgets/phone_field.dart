import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/app_dims.dart';

/// Phone input with +256 prefix (flag emoji or "UG" chip) and digits-only
/// formatting. [controller] holds the bare local digits, e.g. "772123456".
class PhoneField extends StatelessWidget {
  const PhoneField({
    super.key,
    required this.controller,
    this.showFlag = true,
    this.textInputAction = TextInputAction.next,
    this.onChanged,
    this.onSubmitted,
    this.errorText,
  });

  final TextEditingController controller;
  final bool showFlag;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.phone,
      textInputAction: textInputAction,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      decoration: InputDecoration(
        errorText: null, // rendered by parent LabeledField for consistent style
        prefixIcon: Padding(
          padding: const EdgeInsets.only(left: AppDims.md, right: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(showFlag ? '🇺🇬' : '', style: const TextStyle(fontSize: 20)),
              const SizedBox(width: 6),
              const Text(
                '+256',
                style: TextStyle(
                  fontFamily: AppDims.fontFamily,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
              Container(
                height: 22,
                width: 1,
                margin: const EdgeInsets.symmetric(horizontal: AppDims.md),
                color: AppColors.borderSoft,
              ),
            ],
          ),
        ),
        prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
      ),
    );
  }
}
