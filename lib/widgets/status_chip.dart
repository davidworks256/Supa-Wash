import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_dims.dart';

/// Status pill. Filled blue = active stage, light grey = delivered/cancelled.
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.label, this.filled = false});

  final String label;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppDims.lg, vertical: 7),
      decoration: BoxDecoration(
        color: filled ? AppColors.primary : AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(AppDims.pill),
        border: filled ? null : Border.all(color: AppColors.borderSoft),
        boxShadow: filled
            ? const [
                BoxShadow(
                  color: AppColors.cardShadow,
                  blurRadius: 12,
                  offset: Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (filled) ...[
            const SizedBox(
              width: 7,
              height: 7,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
              ),
            ),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: TextStyle(
              fontFamily: AppDims.fontFamily,
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: filled ? Colors.white : AppColors.body,
            ),
          ),
        ],
      ),
    );
  }
}

/// Four-segment horizontal progress ("Pickup Washing Ironing Delivery").
class ProgressSegments extends StatelessWidget {
  const ProgressSegments({
    super.key,
    required this.labels,
    required this.completedCount,
    this.onDarkBackground = false,
  });

  final List<String> labels;
  final int completedCount;
  final bool onDarkBackground;

  @override
  Widget build(BuildContext context) {
    final completedColor = onDarkBackground ? Colors.white : AppColors.primary;
    final upcomingColor = onDarkBackground
        ? Colors.white38
        : AppColors.borderSoft;
    return Row(
      children: [
        for (var i = 0; i < labels.length; i++)
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 6,
                  margin: EdgeInsets.only(
                    right: i == labels.length - 1 ? 0 : 8,
                  ),
                  decoration: BoxDecoration(
                    color: i < completedCount ? completedColor : upcomingColor,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  labels[i],
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: AppDims.fontFamily,
                    fontSize: 12.5,
                    fontWeight: i < completedCount
                        ? FontWeight.w700
                        : FontWeight.w500,
                    color: i < completedCount
                        ? completedColor
                        : onDarkBackground
                        ? Colors.white70
                        : AppColors.faint,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
