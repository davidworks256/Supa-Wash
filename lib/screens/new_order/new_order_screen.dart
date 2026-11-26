import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/service_type.dart';
import '../../providers/order_flow_vm.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dims.dart';
import '../home/flow_navigator_host.dart';
import '../../utils/money_formatter.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/chip_selector.dart';
import '../../widgets/info_banner.dart';
import '../../widgets/section_header.dart';
import '../../widgets/stepper_row.dart';
import '../../widgets/sticky_footer_bar.dart';

class NewOrderScreen extends StatelessWidget {
  const NewOrderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final flow = context.watch<OrderFlowVM>();
    final text = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.surfaceAlt,
      appBar: AppBar(
        title: const Text('New order'),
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
                const StepBadge(label: 'Step 1 of 3 · Items'),
                const SizedBox(height: AppDims.md),
                Text(
                  'What are we washing today?',
                  style: text.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppDims.lg),
                const SectionHeader(title: 'Service type'),
                ChipSelector<ServiceType>(
                  items: ServiceType.values,
                  selected: flow.draft.service,
                  labelOf: (s) => s.chipLabel,
                  iconOf: (s) => s.icon,
                  onSelected: flow.setService,
                ),
                const SizedBox(height: AppDims.xl),
                SectionHeader(
                  title: 'Add items',
                  trailing: flow.hasItems ? '${flow.itemCount} selected' : null,
                ),
                const SizedBox(height: AppDims.sm),
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppDims.card),
                    border: Border.all(color: AppColors.borderSoft),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDims.cardPadding,
                    vertical: AppDims.sm,
                  ),
                  child: Column(
                    children: [
                      for (final item in flow.catalog)
                        StepperRow(
                          name: item.name,
                          unitPriceUgx: item.unitPriceUgx,
                          qty: flow.qtyOf(item.id),
                          onChanged: (q) => flow.setQty(item.id, q),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppDims.md),
                InfoBanner(
                  icon: Icons.scale_rounded,
                  tone: BannerTone.dashed,
                  message:
                      'Wash & fold is priced per piece. A full 5kg bag is about UGX 20,000 — mix pieces freely.',
                ),
                const SizedBox(height: AppDims.xl),
                const SectionHeader(title: 'Special instructions'),
                const SizedBox(height: AppDims.sm),
                TextField(
                  maxLines: 3,
                  onChanged: flow.setNotes,
                  decoration: const InputDecoration(
                    hintText:
                        'e.g. Starch the shirts, cold wash for colours, separate baby clothes…',
                  ),
                ),
              ],
            ),
          ),
          StickyFooterBar(
            caption: flow.hasItems
                ? '${flow.itemCount} items · subtotal'
                : 'Pick at least one item',
            amount: flow.hasItems ? money(flow.subtotal) : null,
            button: PrimaryButton(
              label: 'Schedule pickup',
              trailingIcon: Icons.arrow_forward_rounded,
              enabled: flow.hasItems,
              onPressed: () =>
                  context.flowHost.openSchedule(),
            ),
          ),
        ],
      ),
    );
  }
}
