import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_dims.dart';

/// Bottom bar pinned above the safe area: caption left, amount right, then a
/// button. Used by New Order / Schedule / Summary screens.
class StickyFooterBar extends StatelessWidget {
  const StickyFooterBar({
    super.key,
    required this.button,
    this.caption,
    this.amount,
    this.helperText,
  });

  final Widget button;
  final String? caption;
  final String? amount;
  final String? helperText;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.borderSoft)),
      ),
      padding: EdgeInsets.fromLTRB(
        AppDims.pagePadding,
        AppDims.lg,
        AppDims.pagePadding,
        MediaQuery.viewPaddingOf(context).bottom + AppDims.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (caption != null || amount != null)
            Padding(
              padding: const EdgeInsets.only(bottom: AppDims.md),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      caption ?? '',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.muted,
                      ),
                    ),
                  ),
                  if (amount != null)
                    Text(
                      amount!,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                ],
              ),
            ),
          button,
          if (helperText != null) ...[
            const SizedBox(height: AppDims.sm),
            Text(
              helperText!,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.faint,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
