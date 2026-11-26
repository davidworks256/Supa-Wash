import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_dims.dart';

/// Card with rotating chevron that expands a body (Track screen "Order
/// details").
class ExpandableCard extends StatefulWidget {
  const ExpandableCard({
    super.key,
    required this.title,
    required this.child,
    this.icon,
    this.surface = true,
  });

  final String title;
  final Widget child;
  final IconData? icon;

  /// false = borderless row for nesting inside an AppCard.
  final bool surface;

  @override
  State<ExpandableCard> createState() => _ExpandableCardState();
}

class _ExpandableCardState extends State<ExpandableCard> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    // Clip.antiAlias with a null decoration would crash in Container.build;
    // clip only when the card surface (and its border radius) is drawn.
    return Container(
      decoration: widget.surface
          ? BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppDims.card),
              border: Border.all(color: AppColors.borderSoft),
            )
          : null,
      clipBehavior: widget.surface ? Clip.antiAlias : Clip.none,
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _open = !_open),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: widget.surface ? AppDims.lg : 0,
                vertical: widget.surface ? AppDims.lg : 12,
              ),
              child: Row(
                children: [
                  if (widget.icon != null) ...[
                    Icon(widget.icon, size: 20, color: AppColors.muted),
                    const SizedBox(width: AppDims.md),
                  ],
                  Expanded(
                    child: Text(
                      widget.title,
                      style: widget.surface
                          ? Theme.of(context).textTheme.titleMedium
                          : Theme.of(context).textTheme.bodyLarge,
                    ),
                  ),
                  AnimatedRotation(
                    turns: _open ? 0.5 : 0,
                    duration: const Duration(milliseconds: 180),
                    child: const Icon(Icons.expand_more_rounded, color: AppColors.muted),
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeInOut,
            alignment: Alignment.topCenter,
            child: _open
                ? Padding(
                    padding: EdgeInsets.fromLTRB(
                      widget.surface ? AppDims.lg : 0,
                      0,
                      widget.surface ? AppDims.lg : 0,
                      AppDims.lg,
                    ),
                    child: widget.child,
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }
}
