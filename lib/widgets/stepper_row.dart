import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_dims.dart';
import '../../utils/money_formatter.dart';

/// Item row with circular −/+ steppers: "Shirt / UGX 2,500 each   (−) 2 (+)".
class StepperRow extends StatelessWidget {
  const StepperRow({
    super.key,
    required this.name,
    required this.unitPriceUgx,
    required this.qty,
    required this.onChanged,
  });

  final String name;
  final int unitPriceUgx;
  final int qty;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppDims.md),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 2),
                Text(
                  '${money(unitPriceUgx)} each',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          _StepButton(
            icon: Icons.remove_rounded,
            filled: false,
            semanticLabel: 'Decrease $name quantity',
            onPressed: qty > 0 ? () => onChanged(qty - 1) : null,
          ),
          SizedBox(
            width: 36,
            child: Text(
              '$qty',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: qty == 0 ? AppColors.muted : AppColors.ink,
              ),
            ),
          ),
          _StepButton(
            icon: Icons.add_rounded,
            filled: true,
            semanticLabel: 'Increase $name quantity',
            onPressed: qty < 99 ? () => onChanged(qty + 1) : () => onChanged(qty),
          ),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.icon,
    required this.filled,
    required this.semanticLabel,
    this.onPressed,
  });

  final IconData icon;
  final bool filled;
  final String semanticLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      button: true,
      child: InkWell(
        onTap: onPressed,
        customBorder: const CircleBorder(),
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: filled && onPressed != null
                ? AppColors.primary
                : AppColors.surface,
            border: Border.all(
              color: filled && onPressed != null
                  ? AppColors.primary
                  : AppColors.border,
            ),
          ),
          child: Icon(
            icon,
            size: 20,
            color: filled && onPressed != null
                ? Colors.white
                : onPressed == null
                    ? AppColors.faint
                    : AppColors.ink,
          ),
        ),
      ),
    );
  }
}
