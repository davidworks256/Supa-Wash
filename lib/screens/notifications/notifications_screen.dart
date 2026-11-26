import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/order.dart';
import '../../models/order_status.dart';
import '../../providers/orders_vm.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dims.dart';
import '../../utils/date_formatter.dart';
import '../../widgets/empty_state.dart';
import '../home/flow_navigator_host.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final updates = [
      for (final order in context.watch<OrdersVM>().orders)
        for (final entry in order.reachedAt.entries)
          _OrderUpdate(order: order, status: entry.key, timestamp: entry.value),
    ]..sort((a, b) => b.timestamp.compareTo(a.timestamp));

    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: updates.isEmpty
          ? const EmptyState(
              icon: Icons.notifications_none_rounded,
              title: "You're all caught up",
              message: 'Order updates will appear here.',
            )
          : ListView.separated(
              padding: const EdgeInsets.all(AppDims.pagePadding),
              itemCount: updates.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppDims.sm),
              itemBuilder: (context, index) {
                final update = updates[index];
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppColors.primaryContainer,
                      child: Icon(update.icon, color: AppColors.primary),
                    ),
                    title: Text(update.title),
                    subtitle: Text(timestampLabel(update.timestamp)),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () =>
                        context.flowHost.openTrack(update.order.number),
                  ),
                );
              },
            ),
    );
  }
}

class _OrderUpdate {
  const _OrderUpdate({
    required this.order,
    required this.status,
    required this.timestamp,
  });

  final Order order;
  final OrderStatus status;
  final DateTime timestamp;

  String get title => switch (status) {
    OrderStatus.placed => 'Order #${order.number} placed',
    OrderStatus.pickedUp => 'Order #${order.number} picked up',
    OrderStatus.washing => 'Order #${order.number} is being washed',
    OrderStatus.ready => 'Order #${order.number} is ready',
    OrderStatus.outForDelivery => 'Order #${order.number} is on its way',
    OrderStatus.delivered => 'Order #${order.number} delivered',
    OrderStatus.cancelled => 'Order #${order.number} cancelled',
  };

  IconData get icon => switch (status) {
    OrderStatus.placed => Icons.receipt_long_rounded,
    OrderStatus.pickedUp => Icons.local_shipping_rounded,
    OrderStatus.washing => Icons.local_laundry_service_rounded,
    OrderStatus.ready => Icons.checkroom_rounded,
    OrderStatus.outForDelivery => Icons.delivery_dining_rounded,
    OrderStatus.delivered => Icons.check_circle_outline_rounded,
    OrderStatus.cancelled => Icons.cancel_outlined,
  };
}
