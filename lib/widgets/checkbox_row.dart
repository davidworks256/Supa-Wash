import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_dims.dart';

/// Square checkbox row: "Order updates ☑", "Promotions ☐". Also used for the
/// T&C agreement line with link spans.
class CheckboxRow extends StatelessWidget {
  const CheckboxRow({
    super.key,
    required this.checked,
    required this.onChanged,
    this.label,
    this.richLabel,
  });

  final bool checked;
  final ValueChanged<bool?> onChanged;
  final String? label;
  final InlineSpan? richLabel;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onChanged(!checked),
      borderRadius: BorderRadius.circular(AppDims.chip),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Expanded(
              child: richLabel != null
                  ? RichText(text: richLabel!, textDirection: TextDirection.ltr)
                  : Text(label ?? '', style: Theme.of(context).textTheme.bodyLarge),
            ),
            SizedBox(
              width: 26,
              height: 26,
              child: Checkbox(
                value: checked,
                onChanged: onChanged,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Chevron settings row ("Help and contact support >", "Terms and privacy >").
class NavChevronRow extends StatelessWidget {
  const NavChevronRow({
    super.key,
    required this.title,
    this.onTap,
    this.icon,
    this.subtitle,
  });

  final String title;
  final VoidCallback? onTap;
  final IconData? icon;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            if (icon != null) ...[
              Icon(icon, size: 20, color: AppColors.muted),
              const SizedBox(width: AppDims.md),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: text.bodyLarge),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: text.bodySmall?.copyWith(fontSize: 12),
                    ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.faint),
          ],
        ),
      ),
    );
  }
}
