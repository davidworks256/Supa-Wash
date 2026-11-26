import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/order.dart';
import '../../models/order_status.dart';
import '../../providers/orders_vm.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dims.dart';
import '../../utils/contact_launcher.dart';
import '../../utils/money_formatter.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/buttons/secondary_button.dart';
import '../../widgets/info_banner.dart';
import '../../widgets/order_timeline.dart';
import '../../widgets/status_chip.dart';
import '../../widgets/sticky_footer_bar.dart';

class TrackOrderScreen extends StatelessWidget {
  const TrackOrderScreen({super.key, required this.orderNumber});

  final int orderNumber;

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<OrdersVM>();
    final order = orders.byNumber(orderNumber);
    if (order == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Track order')),
        body: Center(
          child: Text(
            'Order #$orderNumber could not be found.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ),
      );
    }

    final theme = Theme.of(context);
    final text = theme.textTheme;
    final status = order.status;
    final isLive = status.isActive;

    return Scaffold(
      backgroundColor: AppColors.surfaceAlt,
      appBar: AppBar(
        title: GestureDetector(
          onLongPress: () => orders.debugAdvance(order.number),
          child: Text('Order ${order.number}'),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppDims.lg),
            child: StatusChip(
              label: status.chipLabel,
              filled: isLive,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppDims.pagePadding,
                AppDims.lg,
                AppDims.pagePadding,
                AppDims.xxl,
              ),
              children: [
                _HeadlineCard(order: order),
                const SizedBox(height: AppDims.lg),
                if (isLive) ...[
                  InfoBanner(
                    tone: BannerTone.blue,
                    icon: Icons.bolt_rounded,
                    message:
                        "We'll notify you the moment your clothes are ready for delivery.",
                  ),
                  const SizedBox(height: AppDims.lg),
                ],
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppDims.card),
                    border: Border.all(color: AppColors.borderSoft),
                  ),
                  padding: const EdgeInsets.all(AppDims.cardPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Progress',
                            style: text.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '${(status.stepIndex + 1).clamp(1, OrderStatus.timelineSteps.length)} of ${OrderStatus.timelineSteps.length} steps',
                            style: text.bodySmall,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppDims.lg),
                      ProgressSegments(
                        labels: [
                          for (final s in OrderStatus.timelineSteps)
                            s.timelineLabel,
                        ],
                        completedCount: status.isCancelled
                            ? 0
                            : status.stepIndex + 1,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppDims.lg),
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppDims.card),
                    border: Border.all(color: AppColors.borderSoft),
                  ),
                  padding: const EdgeInsets.all(AppDims.cardPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Timeline',
                        style: text.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: AppDims.md),
                      OrderTimeline(reachedAt: order.reachedAt, current: status),
                    ],
                  ),
                ),
                if (order.riderName != null) ...[
                  const SizedBox(height: AppDims.lg),
                  _RiderCard(order: order),
                ],
                const SizedBox(height: AppDims.lg),
                _DetailsCard(order: order),
                const SizedBox(height: AppDims.lg),
                _ItemsCard(order: order),
              ],
            ),
          ),
          StickyFooterBar(
            caption: 'Total paid',
            amount: money(order.totalUgx),
            button: Row(
              children: [
                if (order.cancellableNow) ...[
                  Expanded(
                    child: SecondaryButton(
                      label: 'Cancel',
                      icon: Icons.close_rounded,
                      onPressed: () => _confirmCancel(context, orders, order),
                    ),
                  ),
                  const SizedBox(width: AppDims.sm),
                ],
                Expanded(
                  child: SecondaryButton(
                    label: 'Call rider',
                    icon: Icons.call_rounded,
                    onPressed: () => callPhone(context, order.riderPhone),
                  ),
                ),
                const SizedBox(width: AppDims.sm),
                Expanded(
                  child: PrimaryButton(
                    label: 'Chat on WhatsApp',
                    icon: Icons.chat_bubble_outline_rounded,
                    onPressed: () => openWhatsApp(
                      context,
                      order.riderPhone ?? order.contactPhone,
                      'Hi ${order.riderName ?? 'SupaWash'}, about order #${order.number}…',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmCancel(
    BuildContext context,
    OrdersVM orders,
    Order order,
  ) async {
    final navigator = Navigator.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Cancel order #${order.number}?'),
        content: const Text(
          'The rider has not started washing yet, so you will not be charged. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Keep order'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Cancel order'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await orders.cancel(order.number);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Order #${order.number} cancelled. No charge made.')),
    );
    navigator.pop();
  }
}

class _HeadlineCard extends StatelessWidget {
  const _HeadlineCard({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final status = order.status;
    final (icon, headline, sub) = switch (status) {
      OrderStatus.placed => (
        Icons.receipt_long_rounded,
        'Order placed',
        'A rider will collect your laundry on ${_day(order.pickupDate)}, ${order.pickupSlot.label}.',
      ),
      OrderStatus.pickedUp => (
        Icons.shopping_bag_rounded,
        'Picked up by our rider',
        'Your clothes are on the way to our Kololo facility.',
      ),
      OrderStatus.washing => (
        Icons.water_drop_rounded,
        'In the wash',
        'Eco-friendly detergent, sorted by colour and fabric.',
      ),
      OrderStatus.ready => (
        Icons.check_circle_rounded,
        'Ready for delivery',
        'Estimated delivery ${_day(order.deliveryDate)}, ${order.deliverySlot.label}.',
      ),
      OrderStatus.outForDelivery => (
        Icons.two_wheeler_rounded,
        'Out for delivery',
        'Your rider is on the way — ${_day(order.deliveryDate)}, ${order.deliverySlot.label}.',
      ),
      OrderStatus.delivered => (
        Icons.home_rounded,
        'Delivered — enjoy the freshness!',
        'Delivered on ${_day(order.reachedAt[OrderStatus.delivered] ?? order.deliveryDate)}. Long press an order in History to reorder.',
      ),
      OrderStatus.cancelled => (
        Icons.cancel_rounded,
        'Order cancelled',
        'This order was cancelled. No charge was made.',
      ),
    };
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: status.isTerminal
              ? const [AppColors.muted, AppColors.ink]
              : const [AppColors.primary, AppColors.splashBottom],
        ),
        borderRadius: BorderRadius.circular(AppDims.card),
      ),
      padding: const EdgeInsets.all(AppDims.cardPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.white, size: 30),
              const SizedBox(width: AppDims.md),
              Expanded(
                child: Text(
                  headline,
                  style: text.titleLarge?.copyWith(color: Colors.white),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDims.sm),
          Text(
            sub,
            style: text.bodyMedium?.copyWith(
              color: Colors.white.withValues(alpha: 0.85),
            ),
          ),
        ],
      ),
    );
  }

  static String _day(DateTime d) => '${d.day}/${d.month}/${d.year % 100}';
}

class _RiderCard extends StatelessWidget {
  const _RiderCard({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDims.card),
        border: Border.all(color: AppColors.borderSoft),
      ),
      padding: const EdgeInsets.all(AppDims.cardPadding),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: AppColors.primaryContainer,
            child: Text(
              order.riderName
                      ?.split(' ')
                      .map((w) => w.isEmpty ? '' : w[0])
                      .join() ??
                  '?',
              style: text.titleSmall?.copyWith(color: AppColors.primaryPressed),
            ),
          ),
          const SizedBox(width: AppDims.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  order.riderName ?? 'Rider',
                  style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                Text(
                  'Your pickup & delivery rider',
                  style: text.bodySmall,
                ),
              ],
            ),
          ),
          IconButton.outlined(
            onPressed: () => callPhone(context, order.riderPhone),
            icon: const Icon(Icons.call_rounded, color: AppColors.primary),
            style: IconButton.styleFrom(
              minimumSize: const Size.square(AppDims.minTapTarget),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailsCard extends StatelessWidget {
  const _DetailsCard({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDims.card),
        border: Border.all(color: AppColors.borderSoft),
      ),
      padding: const EdgeInsets.all(AppDims.cardPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Order details',
            style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: AppDims.md),
          _line(
            context,
            Icons.home_rounded,
            'Address',
            order.address.shortLine,
          ),
          _line(
            context,
            Icons.location_on_rounded,
            'Pickup',
            '${_day(order.pickupDate)}, ${order.pickupSlot.label}',
          ),
          _line(
            context,
            Icons.flag_rounded,
            'Delivery',
            '${_day(order.deliveryDate)}, ${order.deliverySlot.label}',
          ),
          _line(
            context,
            Icons.payment_rounded,
            'Payment',
            order.payment.title,
          ),
          if (order.notes.trim().isNotEmpty)
            _line(context, Icons.sticky_note_2_rounded, 'Notes', order.notes),
        ],
      ),
    );
  }

  static String _day(DateTime d) => '${d.day}/${d.month}/${d.year % 100}';

  Widget _line(
    BuildContext context,
    IconData icon,
    String label,
    String value,
  ) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.faint),
          const SizedBox(width: AppDims.sm),
          SizedBox(
            width: 76,
            child: Text(label, style: text.bodySmall),
          ),
          Expanded(child: Text(value, style: text.bodyLarge)),
        ],
      ),
    );
  }
}

class _ItemsCard extends StatelessWidget {
  const _ItemsCard({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDims.card),
        border: Border.all(color: AppColors.borderSoft),
      ),
      padding: const EdgeInsets.all(AppDims.cardPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Items (${order.itemCount})',
            style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: AppDims.sm),
          for (final line in order.lines)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      line.summaryLabel,
                      style: text.bodyLarge,
                    ),
                  ),
                  Text(money(line.lineTotal), style: text.titleSmall),
                ],
              ),
            ),
          const Divider(height: AppDims.xl),
          Row(
            children: [
              Expanded(
                child: Text('Subtotal', style: text.bodyLarge),
              ),
              Text(money(order.subtotalUgx), style: text.titleSmall),
            ],
          ),
          Row(
            children: [
              Expanded(child: Text('Delivery fee', style: text.bodyLarge)),
              Text(money(order.deliveryFeeUgx), style: text.titleSmall),
            ],
          ),
          if (order.discountUgx > 0)
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Discount (${order.appliedPromo})',
                    style: text.bodyLarge?.copyWith(color: AppColors.success),
                  ),
                ),
                Text(
                  '- ${money(order.discountUgx)}',
                  style: text.titleSmall?.copyWith(color: AppColors.success),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
