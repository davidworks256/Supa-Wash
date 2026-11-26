import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/service_type.dart';
import '../../providers/auth_vm.dart';
import '../../providers/order_flow_vm.dart';
import '../../providers/orders_vm.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dims.dart';
import '../../utils/money_formatter.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/buttons/secondary_button.dart';
import '../../widgets/info_banner.dart';
import '../../widgets/service_tile.dart';
import '../../widgets/status_chip.dart';
import 'flow_navigator_host.dart';

class HomeTab extends StatelessWidget {
  const HomeTab({
    super.key,
    required this.onSeeAllOrders,
    required this.onOpenNotifications,
    required this.onTrackOrder,
  });

  final VoidCallback onSeeAllOrders;
  final VoidCallback onOpenNotifications;

  /// Opens the tracking page for an active order (shell's nested navigator).
  final void Function(int orderNumber) onTrackOrder;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthVM>();
    final orders = context.watch<OrdersVM>();
    final flow = context.read<OrderFlowVM>();
    final text = Theme.of(context).textTheme;
    final user = auth.user!;
    final active = orders.activeOrder;

    return Scaffold(
      backgroundColor: AppColors.surfaceAlt,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppDims.pagePadding,
            AppDims.md,
            AppDims.pagePadding,
            AppDims.xxl,
          ),
          children: [
            // Greeting row
            Row(
              children: [
                CircleAvatar(
                  radius: 21,
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  child: Text(
                    user.initials,
                    style: text.titleSmall?.copyWith(color: Colors.white),
                  ),
                ),
                const SizedBox(width: AppDims.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_greeting(), style: text.bodySmall),
                      Text(
                        'Hi ${user.firstName}!',
                        style: text.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton.outlined(
                  onPressed: onOpenNotifications,
                  icon: const Icon(Icons.notifications_none_rounded),
                  color: AppColors.body,
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.surface,
                    side: const BorderSide(color: AppColors.borderSoft),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppDims.lg),
            InfoBanner(
              icon: Icons.check_circle_outline_rounded,
              tone: BannerTone.blue,
              message:
                  'Now serving Kololo, Ntinda, Nakasero, Bukoto & Bugolobi. 24-hour pickup available.',
            ),
            const SizedBox(height: AppDims.xl),

            // Active order card
            if (active != null) ...[
              _ActiveOrderCard(
                orderNumber: active.number,
                onTrackOrder: onTrackOrder,
                onSeeAllOrders: onSeeAllOrders,
              ),
              const SizedBox(height: AppDims.xl),
            ],

            // Services
            Text(
              'Our services',
              style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: AppDims.md),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: AppDims.lg,
              crossAxisSpacing: AppDims.md,
              childAspectRatio: 0.86,
              children: [
                for (final s in ServiceType.values)
                  ServiceTile(
                    service: s,
                    onTap: () {
                      flow.reset();
                      flow.setService(s);
                      context.flowHost.openNewOrder();
                    },
                  ),
              ],
            ),
            const SizedBox(height: AppDims.xxl),

            // How it works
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
                    'How SupaWash works',
                    style: text.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppDims.lg),
                  const _HowRow(
                    icon: Icons.local_laundry_service_rounded,
                    title: 'We pick up',
                    body: 'A rider collects your laundry at your chosen slot.',
                  ),
                  _HowRow(
                    icon: Icons.eco_rounded,
                    title: 'We wash & press',
                    body: 'Eco-friendly products, sorted by fabric and colour.',
                    isLast: true,
                  ),
                  const SizedBox(height: AppDims.lg),
                  PrimaryButton(
                    label: 'Start your first order',
                    trailingIcon: Icons.arrow_forward_rounded,
                    onPressed: () {
                      flow.reset();
                      context.flowHost.openNewOrder();
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppDims.lg),
            Center(
              child: Text(
                'SUPAWASH • FRESHNESS, DELIVERED',
                style: text.labelSmall?.copyWith(letterSpacing: 1.6),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }
}

class _ActiveOrderCard extends StatelessWidget {
  const _ActiveOrderCard({
    required this.orderNumber,
    required this.onTrackOrder,
    required this.onSeeAllOrders,
  });

  final int orderNumber;
  final void Function(int orderNumber) onTrackOrder;
  final VoidCallback onSeeAllOrders;

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<OrdersVM>();
    final order = orders.byNumber(orderNumber);
    if (order == null) return const SizedBox.shrink();
    final text = Theme.of(context).textTheme;
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, AppColors.primaryPressed],
        ),
        borderRadius: BorderRadius.circular(AppDims.card),
        boxShadow: const [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      padding: const EdgeInsets.all(AppDims.cardPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Current order',
                style: text.titleMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: onSeeAllOrders,
                style: TextButton.styleFrom(foregroundColor: Colors.white),
                child: const Text('See all'),
              ),
            ],
          ),
          Row(
            children: [
              Text(
                'Order #${order.number}',
                style: text.titleMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              StatusChip(label: order.status.chipLabel, filled: true),
            ],
          ),
          const SizedBox(height: AppDims.sm),
          Text(
            '${order.service.chipLabel} • ${order.itemCount} items • ${money(order.totalUgx)}',
            style: text.bodyMedium?.copyWith(
              color: Colors.white.withValues(alpha: 0.85),
            ),
          ),
          const SizedBox(height: AppDims.lg),
          ProgressSegments(
            labels: const [
              'Order',
              'Pickup',
              'Wash',
              'Ready',
              'Delivery',
              'Done',
            ],
            completedCount: order.status.stepIndex + 1,
            onDarkBackground: true,
          ),
          const SizedBox(height: AppDims.lg),
          SecondaryButton(
            label: 'Track order',
            icon: Icons.location_searching_rounded,
            height: 46,
            trailingIcon: Icons.arrow_forward_rounded,
            foregroundColor: Colors.white,
            outlineColor: Colors.white,
            onPressed: () => onTrackOrder(order.number),
          ),
        ],
      ),
    );
  }
}

class _HowRow extends StatelessWidget {
  const _HowRow({
    required this.icon,
    required this.title,
    required this.body,
    this.isLast = false,
  });

  final IconData icon;
  final String title;
  final String body;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : AppDims.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: const BoxDecoration(
              color: AppColors.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 19, color: AppColors.primary),
          ),
          const SizedBox(width: AppDims.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(body, style: text.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
