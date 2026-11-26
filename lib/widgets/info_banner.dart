import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_dims.dart';

enum BannerTone { blue, green, grey, dashed }

/// Soft info box with leading icon: service-area notes, 48h note, the
/// "5kg bag" weight box (dashed variant).
class InfoBanner extends StatelessWidget {
  const InfoBanner({
    super.key,
    required this.icon,
    required this.message,
    this.tone = BannerTone.blue,
    this.richMessage,
  });

  final IconData icon;
  final String message;
  final BannerTone tone;
  final TextSpan? richMessage;

  @override
  Widget build(BuildContext context) {
    final (bg, fg, border) = switch (tone) {
      BannerTone.blue => (
        AppColors.primaryContainer,
        AppColors.primary,
        null as Color?,
      ),
      BannerTone.green => (
        AppColors.successContainer.withValues(alpha: 0.35),
        AppColors.successDark,
        null,
      ),
      BannerTone.grey => (
        AppColors.surfaceAlt,
        AppColors.muted,
        null,
      ),
      BannerTone.dashed => (
        AppColors.primaryContainer.withValues(alpha: 0.45),
        AppColors.ink,
        AppColors.border,
      ),
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppDims.lg),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppDims.input),
        border: border != null
            ? Border.all(color: border, width: 1.2)
            : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 22, color: tone == BannerTone.grey ? AppColors.muted : fg),
          const SizedBox(width: AppDims.md),
          Expanded(
            child: DefaultTextStyle(
              style: Theme.of(context).textTheme.bodyMedium!
                  .copyWith(color: AppColors.body),
              child: richMessage != null
                  ? RichText(text: richMessage!)
                  : Text(message),
            ),
          ),
        ],
      ),
    );
  }
}
