import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../models/time_slot.dart';
import '../../providers/order_flow_vm.dart';
import '../../providers/profile_vm.dart';
import '../../repositories/schedule_rules.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dims.dart';
import '../../utils/validators.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/chip_selector.dart';
import '../../widgets/info_banner.dart';
import '../../widgets/labeled_field.dart';
import '../../widgets/phone_field.dart';
import '../../widgets/radio_card.dart';
import '../../widgets/section_header.dart';
import '../../widgets/sticky_footer_bar.dart';
import '../profile/profile_screen.dart' show showAddressEditor;
import '../home/flow_navigator_host.dart';

class ScheduleAddressScreen extends StatefulWidget {
  const ScheduleAddressScreen({super.key});

  @override
  State<ScheduleAddressScreen> createState() => _ScheduleAddressScreenState();
}

class _ScheduleAddressScreenState extends State<ScheduleAddressScreen> {
  late final TextEditingController _phone = TextEditingController(
    text: context.read<OrderFlowVM>().draft.contactPhone,
  );
  String? _phoneError;

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool pickup}) async {
    final flow = context.read<OrderFlowVM>();
    final now = DateTime.now();
    final suggested = ScheduleRules.suggestedDates(now);
    final picked = await showDatePicker(
      context: context,
      initialDate: pickup
          ? (flow.pickupDate ?? suggested.first)
          : (flow.deliveryDate ?? suggested.last),
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.copyWith(year: now.year + 1),
    );
    if (picked == null) return;
    final date = DateTime(picked.year, picked.month, picked.day);
    if (pickup) {
      flow.setPickupDate(date);
    } else {
      flow.setDeliveryDate(date);
    }
  }

  @override
  Widget build(BuildContext context) {
    final flow = context.watch<OrderFlowVM>();
    final profile = context.watch<ProfileVM>();
    final text = Theme.of(context).textTheme;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final afternoon = TimeSlot.byId('afternoon')!;
    final slotFullNote =
        flow.pickupDate != null && ScheduleRules.isSlotFull(flow.pickupDate!, afternoon);

    final deliveryQuick = flow.pickupDate == null
        ? ScheduleRules.suggestedDates(now)
        : [
            flow.pickupDate!.add(const Duration(days: 2)),
            flow.pickupDate!.add(const Duration(days: 3)),
          ];

    return Scaffold(
      backgroundColor: AppColors.surfaceAlt,
      appBar: AppBar(
        title: const Text('Schedule & address'),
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
                const StepBadge(label: 'Step 2 of 3 · Schedule'),
                const SizedBox(height: AppDims.md),
                const InfoBanner(
                  icon: Icons.schedule_rounded,
                  tone: BannerTone.grey,
                  message:
                      'Minimum turnaround is 48 hours — from the end of your pickup slot to the start of delivery.',
                ),
                const SizedBox(height: AppDims.xl),

                // ---- Pickup ------------------------------------------
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Pickup',
                        style: text.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (flow.pickupDate != null)
                      Text(
                        DateFormat('EEE d MMM').format(flow.pickupDate!),
                        style: text.bodySmall?.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: AppDims.sm),
                ChipSelector<DateTime>(
                  items: [today, tomorrow],
                  selected: flow.pickupDate,
                  labelOf: (d) => d == today
                      ? 'Today'
                      : d == tomorrow
                      ? 'Tomorrow'
                      : DateFormat('EEE d MMM').format(d),
                  onSelected: flow.setPickupDate,
                  trailingLabel: 'Pick date',
                  onTrailingTap: () => _pickDate(pickup: true),
                ),
                const SizedBox(height: AppDims.md),
                ChipSelector<TimeSlot>(
                  items: TimeSlot.standard,
                  selected: flow.pickupSlot,
                  labelOf: (s) => s.label,
                  isDisabled: (s) =>
                      flow.pickupDate != null &&
                      ScheduleRules.isSlotFull(flow.pickupDate!, s),
                  onSelected: flow.setPickupSlot,
                ),
                if (slotFullNote) ...[
                  const SizedBox(height: 6),
                  Text(
                    'Afternoon collection is fully booked for tomorrow.',
                    style: text.bodySmall?.copyWith(color: AppColors.warning),
                  ),
                ],

                const SizedBox(height: AppDims.xl),

                // ---- Delivery ----------------------------------------
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Delivery',
                        style: text.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (flow.deliveryDate != null)
                      Text(
                        DateFormat('EEE d MMM').format(flow.deliveryDate!),
                        style: text.bodySmall?.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: AppDims.sm),
                ChipSelector<DateTime>(
                  items: deliveryQuick,
                  selected: flow.deliveryDate,
                  labelOf: (d) => DateFormat('EEE d MMM').format(d),
                  onSelected: flow.setDeliveryDate,
                  trailingLabel: 'Pick date',
                  onTrailingTap: () => _pickDate(pickup: false),
                ),
                const SizedBox(height: AppDims.md),
                ChipSelector<TimeSlot>(
                  items: TimeSlot.standard,
                  selected: flow.deliverySlot,
                  labelOf: (s) => s.label,
                  onSelected: flow.setDeliverySlot,
                ),
                if (flow.scheduleProblem != null &&
                    (flow.pickupDate != null || flow.deliveryDate != null)) ...[
                  const SizedBox(height: AppDims.md),
                  InfoBanner(
                    icon: Icons.error_outline_rounded,
                    tone: BannerTone.blue,
                    message: flow.scheduleProblem!,
                  ),
                ],

                const SizedBox(height: AppDims.xxl),

                // ---- Address -----------------------------------------
                SectionHeader(
                  title: 'Pickup address',
                  trailing: 'Add new',
                  onTrailingTap: () => showAddressEditor(context, profile),
                ),
                const SizedBox(height: AppDims.sm),
                for (final a in profile.addresses)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppDims.md),
                    child: RadioCard(
                      title: a.label,
                      subtitle: a.lines,
                      selected: flow.draft.address?.id == a.id,
                      onTap: () => flow.setAddress(a),
                      badges: a.isDefault
                          ? const [
                              BrandBadge(
                                label: 'DEFAULT',
                                bg: AppColors.successContainer,
                                fg: AppColors.successDark,
                              ),
                            ]
                          : const [],
                    ),
                  ),
                if (profile.addresses.isEmpty)
                  const InfoBanner(
                    icon: Icons.location_off_outlined,
                    tone: BannerTone.grey,
                    message: 'No saved addresses yet — tap "Add new" above.',
                  ),

                const SizedBox(height: AppDims.xl),

                // ---- Contact phone ------------------------------------
                LabeledField(
                  label: 'Contact phone',
                  hint: 'For the rider',
                  errorText: _phoneError,
                  child: PhoneField(
                    controller: _phone,
                    onChanged: (v) {
                      flow.setContactPhone(v.trim());
                      if (_phoneError != null &&
                          Validators.ugPhone(v) == null) {
                        setState(() => _phoneError = null);
                      }
                    },
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Riders use this number when they arrive for collection.',
                  style: text.bodySmall?.copyWith(color: AppColors.faint),
                ),
              ],
            ),
          ),
          StickyFooterBar(
            caption: flow.scheduleComplete && flow.draft.address != null
                ? 'Schedule ready'
                : flow.scheduleProblem ?? 'Choose a pickup address',
            button: PrimaryButton(
              label: 'Review order',
              trailingIcon: Icons.arrow_forward_rounded,
              enabled: flow.scheduleComplete && flow.draft.address != null,
              onPressed: () {
                final err = Validators.ugPhone(_phone.text);
                if (err != null) {
                  setState(() => _phoneError = err);
                  return;
                }
                context.flowHost.openSummary();
              },
            ),
          ),
        ],
      ),
    );
  }
}
