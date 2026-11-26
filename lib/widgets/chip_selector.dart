import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_dims.dart';

/// Horizontal selectable chips with optional disabled entries and a trailing
/// picker chip (calendar icon). Used for service types, dates, time slots
/// and history filters.
class ChipSelector<T> extends StatelessWidget {
  const ChipSelector({
    super.key,
    required this.items,
    required this.labelOf,
    required this.selected,
    required this.onSelected,
    this.isDisabled,
    this.iconOf,
    this.trailingLabel,
    this.onTrailingTap,
    this.trailingIcon = Icons.calendar_today_rounded,
  });

  final List<T> items;
  final String Function(T) labelOf;
  final T? selected;
  final ValueChanged<T> onSelected;
  final bool Function(T)? isDisabled;
  final IconData? Function(T)? iconOf;

  /// Optional extra chip ("Pick date") rendered after the list.
  final String? trailingLabel;
  final VoidCallback? onTrailingTap;
  final IconData trailingIcon;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppDims.md,
      runSpacing: AppDims.md,
      children: [
        for (final item in items)
          _chip(
            label: labelOf(item),
            icon: iconOf?.call(item),
            isSelected: item == selected,
            disabled: isDisabled?.call(item) ?? false,
            onTap: () => onSelected(item),
          ),
        if (trailingLabel != null)
          _pickerChip(trailingLabel!, trailingIcon, onTrailingTap),
      ],
    );
  }

  Widget _chip({
    required String label,
    IconData? icon,
    required bool isSelected,
    required bool disabled,
    required VoidCallback onTap,
  }) {
    final text = isSelected
        ? const TextStyle(
            fontFamily: AppDims.fontFamily,
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          )
        : TextStyle(
            fontFamily: AppDims.fontFamily,
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: disabled ? AppColors.faint : AppColors.ink,
          );
    return GestureDetector(
      onTap: disabled ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(AppDims.chip),
          border: Border.all(
            color: isSelected
                ? AppColors.primaryPressed
                : disabled
                    ? AppColors.borderSoft
                    : AppColors.border,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 16, color: isSelected ? Colors.white : AppColors.muted),
              const SizedBox(width: AppDims.sm),
            ],
            Text(label, style: text),
          ],
        ),
      ),
    );
  }

  Widget _pickerChip(String label, IconData icon, VoidCallback? onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppDims.chip),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: AppColors.ink),
            const SizedBox(width: AppDims.sm),
            Text(
              label,
              style: const TextStyle(
                fontFamily: AppDims.fontFamily,
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
