import 'package:flutter/material.dart';

import '../models/order_status.dart';
import '../theme/app_colors.dart';
import '../theme/app_dims.dart';
import '../utils/date_formatter.dart';

/// Vertical 6-step order timeline. Done stages show a filled check disc, the
/// current stage a ring + dot with "Live"/"In progress", upcoming stages are
/// greyed with "Timestamp appears when reached".
class OrderTimeline extends StatelessWidget {
  const OrderTimeline({super.key, required this.reachedAt, required this.current});

  final Map<OrderStatus, DateTime> reachedAt;
  final OrderStatus current;

  @override
  Widget build(BuildContext context) {
    final steps = OrderStatus.timelineSteps;
    return Column(
      children: [
        for (var i = 0; i < steps.length; i++)
          _TimelineStep(
            label: steps[i].timelineLabel,
            timestamp: reachedAt[steps[i]],
            state: _stateFor(steps[i], i),
            isLast: i == steps.length - 1,
          ),
      ],
    );
  }

  _StepState _stateFor(OrderStatus step, int index) {
    if (step == current) return _StepState.current;
    if (reachedAt.containsKey(step) && index < current.stepIndex) {
      return _StepState.done;
    }
    if (index < current.stepIndex) return _StepState.done;
    return _StepState.upcoming;
  }
}

enum _StepState { done, current, upcoming }

class _TimelineStep extends StatelessWidget {
  const _TimelineStep({
    required this.label,
    required this.timestamp,
    required this.state,
    required this.isLast,
  });

  final String label;
  final DateTime? timestamp;
  final _StepState state;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final titleStyle = switch (state) {
      _StepState.done => text.titleMedium!,
      _StepState.current => text.titleMedium!.copyWith(color: AppColors.primary),
      _StepState.upcoming => text.titleMedium!.copyWith(color: AppColors.faint),
    };
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 28,
            child: Column(
              children: [
                _disc(),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      color: switch (state) {
                        _StepState.done => AppColors.primary,
                        _ => AppColors.borderSoft,
                      },
                    ),
                  )
                else
                  const SizedBox(height: AppDims.lg),
              ],
            ),
          ),
          const SizedBox(width: AppDims.md),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : AppDims.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(label, style: titleStyle),
                      if (state == _StepState.current) ...[
                        const SizedBox(width: AppDims.sm),
                        const _LiveChip(),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    timestamp != null
                        ? timestampLabel(timestamp!)
                        : state == _StepState.current
                            ? 'In progress'
                            : 'Timestamp appears when reached',
                    style: switch (state) {
                      _StepState.current => text.bodySmall?.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      _StepState.upcoming => text.bodySmall?.copyWith(color: AppColors.faint),
                      _ => text.bodySmall,
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _disc() {
    return switch (state) {
      _StepState.done => Container(
        width: 26,
        height: 26,
        decoration: const BoxDecoration(
          color: AppColors.primary,
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.check_rounded, size: 16, color: Colors.white),
      ),
      _StepState.current => Container(
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white,
          border: Border.all(color: AppColors.primary, width: 2.4),
        ),
        child: const Center(
          child: SizedBox(
            width: 10,
            height: 10,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
      ),
      _StepState.upcoming => Container(
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.borderSoft, width: 2),
        ),
      ),
    };
  }
}

class _LiveChip extends StatelessWidget {
  const _LiveChip();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.primaryContainer,
        borderRadius: BorderRadius.circular(AppDims.pill),
      ),
      child: const Text(
        'Live',
        style: TextStyle(
          fontFamily: AppDims.fontFamily,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: AppColors.primary,
        ),
      ),
    );
  }
}
