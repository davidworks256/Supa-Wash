import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_dims.dart';

/// Blue-outlined pill button ("Track order", "Reorder", "Call rider").
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.trailingIcon,
    this.height = 52,
    this.foregroundColor = AppColors.primary,
    this.outlineColor = AppColors.primary,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final IconData? trailingIcon;
  final double height;
  final Color foregroundColor;
  final Color outlineColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          foregroundColor: foregroundColor,
          side: BorderSide(color: outlineColor, width: 1.4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDims.pill),
          ),
          textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: foregroundColor,
          ),
        ),
        onPressed: onPressed,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[Icon(icon, size: 20), const SizedBox(width: AppDims.sm)],
            Flexible(
              child: Text(label, overflow: TextOverflow.ellipsis),
            ),
            if (trailingIcon != null) ...[
              const SizedBox(width: AppDims.sm),
              Icon(trailingIcon, size: 20),
            ],
          ],
        ),
      ),
    );
  }
}

/// Red-outlined pill for destructive actions ("Log out").
class DangerButton extends StatelessWidget {
  const DangerButton({super.key, required this.label, this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.error,
          side: const BorderSide(color: AppColors.error, width: 1.4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDims.pill),
          ),
          textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: AppColors.error,
          ),
        ),
        onPressed: onPressed,
        child: Text(label),
      ),
    );
  }
}

/// Dashed-border ghost row/button ("+ Add new address", "Cancel order").
class GhostDashedButton extends StatelessWidget {
  const GhostDashedButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon = Icons.add_rounded,
    this.enabled = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData icon;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final fg = enabled ? AppColors.primary : AppColors.faint;
    return InkWell(
      borderRadius: BorderRadius.circular(AppDims.input),
      onTap: enabled ? onPressed : null,
      child: CustomPaint(
        painter: _DashedRRect(
          radius: AppDims.input,
          color: enabled ? AppColors.primary : AppColors.border,
        ),
        child: Container(
          height: 52,
          alignment: Alignment.center,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 20, color: fg),
              const SizedBox(width: AppDims.sm),
              Flexible(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: fg,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashedRRect extends CustomPainter {
  _DashedRRect({required this.radius, required this.color});

  final double radius;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.4
      ..style = PaintingStyle.stroke;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(1, 1, size.width - 2, size.height - 2),
          Radius.circular(radius),
        ),
      );
    _drawDashed(canvas, path, paint, 7, 5);
  }

  static void _drawDashed(
    Canvas canvas,
    Path path,
    Paint paint,
    double dash,
    double gap,
  ) {
    for (final metric in path.computeMetrics()) {
      var start = 0.0;
      while (start < metric.length) {
        canvas.drawPath(metric.extractPath(start, start + dash), paint);
        start += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedRRect old) =>
      old.color != color || old.radius != radius;
}
