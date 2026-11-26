import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_dims.dart';

/// Radio-style selectable card with title, subtitle and trailing badges.
/// Used for saved addresses and payment methods.
class RadioCard extends StatelessWidget {
  const RadioCard({
    super.key,
    required this.title,
    this.subtitle,
    this.badges = const [],
    this.selected = false,
    this.onTap,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final List<Widget> badges;
  final bool selected;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        padding: const EdgeInsets.symmetric(
          horizontal: AppDims.lg,
          vertical: AppDims.lg,
        ),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryContainer.withValues(alpha: 0.4) : AppColors.surface,
          borderRadius: BorderRadius.circular(AppDims.card),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.borderSoft,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              color: selected ? AppColors.primary : AppColors.border,
              size: 22,
            ),
            const SizedBox(width: AppDims.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleMedium),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(subtitle!, style: Theme.of(context).textTheme.bodySmall),
                  ],
                ],
              ),
            ),
            for (final badge in badges) ...[
              const SizedBox(width: AppDims.sm),
              badge,
            ],
            if (trailing case final t?) ...[const SizedBox(width: AppDims.sm), t],
          ],
        ),
      ),
    );
  }
}

/// Tiny brand chip (MTN / AIRTEL / VISA / MC / PROMO / DEFAULT).
class BrandBadge extends StatelessWidget {
  const BrandBadge({
    super.key,
    required this.label,
    this.bg = AppColors.surfaceAlt,
    this.fg = AppColors.ink,
  });

  final String label;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppDims.badge),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: AppDims.fontFamily,
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.3,
          color: fg,
        ),
      ),
    );
  }
}
