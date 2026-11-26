import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/order.dart';
import '../../models/order_status.dart';
import '../../models/service_type.dart';
import '../../providers/orders_vm.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dims.dart';
import '../../utils/date_formatter.dart';
import '../../utils/money_formatter.dart';
import '../home/flow_navigator_host.dart';
import '../../repositories/order_repository.dart';

class OrderHistoryScreen extends StatelessWidget {
  const OrderHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<OrdersVM>();
    final text = Theme.of(context).textTheme;
    final list = orders.filteredOrders;

    return Scaffold(
      backgroundColor: AppColors.surfaceAlt,
      appBar: AppBar(
        title: const Text('My orders'),
        backgroundColor: AppColors.surface,
      ),
      body: Column(
        children: [
          SizedBox(
            height: 52,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppDims.pagePadding),
              children: [
                for (final f in OrderFilter.values)
                  Padding(
                    padding: const EdgeInsets.only(right: AppDims.sm),
                    child: ChoiceChip(
                      label: Text(f.label),
                      selected: orders.filter == f,
                      onSelected: (_) => orders.filter = f,
                      showCheckmark: false,
                      backgroundColor: AppColors.surface,
                      selectedColor: AppColors.primaryContainer,
                      side: const BorderSide(color: AppColors.borderSoft),
                      labelStyle: TextStyle(
                        fontFamily: AppDims.fontFamily,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: orders.filter == f
                            ? AppColors.primaryPressed
                            : AppColors.body,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppDims.pill),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: list.isEmpty
                ? Center(
                    child: Text(
                      'No ${orders.filter == OrderFilter.all ? "orders yet" : "${orders.filter.name} orders"}.',
                      style: text.bodySmall,
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      AppDims.pagePadding,
                      AppDims.md,
                      AppDims.pagePadding,
                      AppDims.xxl,
                    ),
                    itemCount: list.length,
                    separatorBuilder: (_, _) => const SizedBox(height: AppDims.md),
                    itemBuilder: (context, i) =>
                        _OrderCard(order: list[i], repo: context.read<OrdersVM>().repository),
                  ),
          ),
        ],
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order, required this.repo});

  final Order order;
  final OrderRepository repo;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final active = order.status.isActive;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDims.card),
        border: Border.all(
          color: active ? AppColors.primary.withValues(alpha: 0.45) : AppColors.borderSoft,
        ),
      ),
      padding: const EdgeInsets.all(AppDims.cardPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Order #${order.number}',
                style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              _chip(context, order),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            'Placed ${shortDate(order.placedAt)} · ${order.service.chipLabel} · ${order.itemCount} items',
            style: text.bodySmall,
          ),
          const SizedBox(height: AppDims.md),
          Text(
            order.lines.map((l) => l.summaryLabel).join(', '),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text.bodyLarge,
          ),
          const SizedBox(height: AppDims.md),
          Row(
            children: [
              Icon(Icons.schedule_rounded, size: 15, color: AppColors.faint),
              const SizedBox(width: 4),
              Text(
                'Pickup ${shortDate(order.pickupDate)} · Deliver ${shortDate(order.deliveryDate)}',
                style: text.bodySmall?.copyWith(fontSize: 12),
              ),
              const Spacer(),
              Text(
                money(order.totalUgx),
                style: text.titleSmall?.copyWith(fontSize: 15),
              ),
            ],
          ),
          const SizedBox(height: AppDims.md),
          Row(
            children: [
              if (active) ...[
                Expanded(
                  child: FilledButton.tonalIcon(
                    onPressed: () => context.flowHost.openTrack(order.number),
                    icon: const Icon(Icons.location_searching_rounded, size: 18),
                    label: const Text('Track order'),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primaryContainer,
                      foregroundColor: AppColors.primaryPressed,
                      minimumSize: const Size(0, 44),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppDims.input),
                      ),
                    ),
                  ),
                ),
              ] else ...[
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _reorder(context, order),
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: const Text('Reorder'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary, width: 1.3),
                      minimumSize: const Size(0, 44),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppDims.input),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppDims.sm),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => context.flowHost.openTrack(order.number),
                    icon: const Icon(Icons.receipt_long_rounded, size: 18),
                    label: const Text('View details'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.body,
                      side: const BorderSide(color: AppColors.border),
                      minimumSize: const Size(0, 44),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppDims.input),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _chip(BuildContext context, Order order) {
    final (bg, fg) = order.status.isActive
        ? (AppColors.primary, Colors.white)
        : order.status == OrderStatus.delivered
        ? (AppColors.successContainer, AppColors.successDark)
        : (AppColors.surfaceAlt, AppColors.muted);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppDims.md, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppDims.pill),
      ),
      child: Text(
        order.status.chipLabel,
        style: TextStyle(
          fontFamily: AppDims.fontFamily,
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
      ),
    );
  }

  void _reorder(BuildContext context, Order order) {
    context.flowHost.startReorder(order);
  }
}
