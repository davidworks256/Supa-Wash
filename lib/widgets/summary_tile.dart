import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_dims.dart';
import '../utils/money_formatter.dart';
import 'radio_card.dart';

/// Row inside the payment-breakdown card. Variants: normal, discount (green +
/// PROMO badge), divider, total (bold, larger).
class SummaryTile extends StatelessWidget {
  const SummaryTile._({
    required this.label,
    required this.valueText,
    this.isDiscount = false,
    this.isTotal = false,
    this.aboveDivider = false,
  });

  factory SummaryTile.row(String label, int ugx) =>
      SummaryTile._(label: label, valueText: money(ugx));

  factory SummaryTile.discount(int ugx) => SummaryTile._(
    label: 'Discount',
    valueText: '- ${money(ugx)}',
    isDiscount: true,
  );

  factory SummaryTile.divider() => const SummaryTile._(
    label: '',
    valueText: '',
    aboveDivider: true,
  );

  factory SummaryTile.total(int ugx) =>
      SummaryTile._(label: 'Total', valueText: money(ugx), isTotal: true);

  final String label;
  final String valueText;
  final bool isDiscount;
  final bool isTotal;
  final bool aboveDivider;

  @override
  Widget build(BuildContext context) {
    if (aboveDivider) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppDims.md),
        child: Container(height: 2, color: AppColors.ink),
      );
    }
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: isTotal ? 6 : 7),
      child: Row(
        children: [
          Text(
            label,
            style: isTotal
                ? text.titleLarge?.copyWith(fontSize: 18)
                : isDiscount
                    ? text.bodyLarge!.copyWith(color: AppColors.success)
                    : text.bodyLarge!.copyWith(color: AppColors.body),
          ),
          if (isDiscount) ...[
            const SizedBox(width: AppDims.sm),
            const BrandBadge(label: 'PROMO', bg: AppColors.successContainer, fg: AppColors.successDark),
          ],
          const Spacer(),
          Text(
            valueText,
            style: isTotal
                ? text.titleLarge?.copyWith(fontSize: 20)
                : isDiscount
                    ? text.titleSmall?.copyWith(color: AppColors.success)
                    : text.titleSmall,
          ),
        ],
      ),
    );
  }
}
