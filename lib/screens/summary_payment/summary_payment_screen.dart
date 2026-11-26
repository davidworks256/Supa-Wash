import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../models/payment_method.dart';
import '../../models/service_type.dart';
import '../../providers/auth_vm.dart';
import '../../providers/order_flow_vm.dart';
import '../../providers/orders_vm.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dims.dart';
import '../../utils/money_formatter.dart';
import '../../widgets/app_card.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/info_banner.dart';
import '../../widgets/radio_card.dart';
import '../../widgets/section_header.dart';
import '../../widgets/summary_tile.dart';
import '../../widgets/sticky_footer_bar.dart';
import '../home/flow_navigator_host.dart';

class SummaryPaymentScreen extends StatelessWidget {
  const SummaryPaymentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final flow = context.watch<OrderFlowVM>();
    final text = Theme.of(context).textTheme;
    final draft = flow.draft;

    return Scaffold(
      backgroundColor: AppColors.surfaceAlt,
      appBar: AppBar(
        title: const Text('Summary & payment'),
        backgroundColor: AppColors.surface,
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
                const StepBadge(label: 'Step 3 of 3 · Confirm'),
                const SizedBox(height: AppDims.md),

                // Order recap
                const SectionHeader(title: 'Your order'),
                AppCard(
                  child: Column(
                    children: [
                      LabeledRow(
                        label: 'Service',
                        value: draft.service.chipLabel,
                      ),
                      LabeledRow(
                        label: 'Items',
                        value: draft.selectedItemLabels.isEmpty
                            ? '—'
                            : draft.selectedItemLabels.join(', '),
                      ),
                      if (draft.notes.trim().isNotEmpty)
                        LabeledRow(label: 'Notes', value: draft.notes.trim()),
                      LabeledRow(
                        label: 'Pickup',
                        value:
                            '${DateFormat('EEE d MMM').format(draft.pickupDate!)}, ${draft.pickupSlot!.label}',
                      ),
                      LabeledRow(
                        label: 'Delivery',
                        value:
                            '${DateFormat('EEE d MMM').format(draft.deliveryDate!)}, ${draft.deliverySlot!.label}',
                      ),
                      LabeledRow(
                        label: 'Address',
                        value: draft.address?.shortLine ?? '—',
                      ),
                      LabeledRow(
                        label: 'Contact',
                        value: '+256 ${draft.contactPhone}',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppDims.xl),

                // Promo
                const SectionHeader(title: 'Promo code'),
                _PromoField(),                if (flow.promoError != null) ...[
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(
                        Icons.error_rounded,
                        size: 15,
                        color: AppColors.error,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        flow.promoError!,
                        style: text.bodySmall?.copyWith(
                          color: AppColors.error,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ] else ...[
                  const SizedBox(height: 6),
                  Text(
                    'Try SAVE15 or FRESH10.',
                    style: text.bodySmall?.copyWith(color: AppColors.faint),
                  ),
                ],
                const SizedBox(height: AppDims.xl),

                // Totals
                const SectionHeader(title: 'Price breakdown'),
                AppCard(
                  child: Column(
                    children: [
                      SummaryTile.row('Subtotal', flow.subtotal),
                      SummaryTile.row('Delivery fee', flow.deliveryFee),
                      if (flow.discount > 0) SummaryTile.discount(flow.discount),
                      SummaryTile.divider(),
                      SummaryTile.total(flow.total),
                    ],
                  ),
                ),
                const SizedBox(height: AppDims.xl),

                // Payment
                const SectionHeader(title: 'Payment method'),
                for (final m in PaymentMethod.values)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppDims.md),
                    child: RadioCard(
                      title: m.title,
                      subtitle: m.subtitle,
                      selected: flow.payment == m,
                      onTap: () => flow.setPayment(m),
                      badges: switch (m) {
                        PaymentMethod.mobileMoney => const [
                            BrandBadge(label: 'MTN', bg: AppColors.mtnGold, fg: AppColors.ink),
                            BrandBadge(label: 'AIRTEL', bg: AppColors.airtelRed, fg: Colors.white),
                          ],
                        PaymentMethod.card => const [
                            BrandBadge(label: 'VISA', bg: AppColors.primaryContainer, fg: AppColors.primaryPressed),
                            BrandBadge(label: 'MC', bg: AppColors.warningContainer, fg: AppColors.warning),
                          ],
                        PaymentMethod.cashOnDelivery => const [],
                      },
                    ),
                  ),
                const SizedBox(height: AppDims.md),
                const InfoBanner(
                  icon: Icons.workspace_premium_outlined,
                  tone: BannerTone.green,
                  message:
                      '100% Eco-Fresh guarantee — if anything is wrong, report it within 48 hours and we make it right.',
                ),
              ],
            ),
          ),
          StickyFooterBar(
            caption: 'Total to pay',
            amount: money(flow.total),
            button: PrimaryButton(
              label: 'Place order · ${money(flow.total)}',
              loading: flow.placing,
              enabled: flow.canPlace,
              onPressed: () => _place(context),
            ),
            helperText: flow.canPlace
                ? null
                : 'Add items, finish the schedule, pick an address and a payment method.',
          ),
        ],
      ),
    );
  }

  Future<void> _place(BuildContext context) async {
    final flow = context.read<OrderFlowVM>();
    final orders = context.read<OrdersVM>();
    final user = context.read<AuthVM>().user!;
    final order = await flow.place(orders.repository, user.id);
    if (order == null) return;
    if (!context.mounted) {
      await orders.add(order);
      return;
    }
    await orders.add(order);
    flow.reset();
    if (!context.mounted) return;
    final host = context.flowHost;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(
          Icons.check_circle_rounded,
          color: AppColors.success,
          size: 44,
        ),
        title: Text('Order #${order.number} placed!'),
        content: Text(
          'A rider collects on ${DateFormat('EEE d MMM').format(order.pickupDate)}, '
          '${order.pickupSlot.label}. Track progress anytime from Home.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              host.popAllFlow();
            },
            child: const Text('Back to home'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              host.showTrackingAfterPlacing(order.number);
            },
            child: const Text('Track order'),
          ),
        ],
      ),
    );
  }
}

/// Promo input with inline Apply — mirrors the wireframe's dark apply button.
class _PromoField extends StatefulWidget {
  const _PromoField();

  @override
  State<_PromoField> createState() => _PromoFieldState();
}

class _PromoFieldState extends State<_PromoField> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final flow = context.read<OrderFlowVM>();
    if (flow.draft.promoCode != null && _controller.text.isEmpty) {
      _controller.text = flow.draft.promoCode!;
    }
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _controller,
            textCapitalization: TextCapitalization.characters,
            decoration: const InputDecoration(hintText: 'Enter code'),
          ),
        ),
        const SizedBox(width: AppDims.md),
        SizedBox(
          height: 52,
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.darkAction,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppDims.input),
              ),
              padding: const EdgeInsets.symmetric(horizontal: AppDims.xl),
            ),
            onPressed: () {
              flow.applyPromo(_controller.text);
              setState(() {});
            },
            child: const Text('Apply'),
          ),
        ),
      ],
    );
  }
}
