import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/address.dart';
import '../../models/order_status.dart';
import '../../providers/auth_vm.dart';
import '../../providers/orders_vm.dart';
import '../../providers/profile_vm.dart';
import '../../repositories/order_repository.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dims.dart';
import '../../utils/money_formatter.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/checkbox_row.dart';
import '../../widgets/expandable_card.dart';
import '../../widgets/labeled_field.dart';
import '../../widgets/app_card.dart';
import 'edit_personal_details_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.repo});

  final OrderRepository repo;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthVM>();
    final profile = context.watch<ProfileVM>();
    final orders = context.watch<OrdersVM>();
    final text = Theme.of(context).textTheme;
    final user = auth.user!;

    final completed = orders.orders
        .where((o) => o.status == OrderStatus.delivered)
        .toList();
    final spent = completed.fold(0, (sum, o) => sum + o.totalUgx);

    return Scaffold(
      backgroundColor: AppColors.surfaceAlt,
      appBar: AppBar(
        title: const Text('Profile'),
        backgroundColor: AppColors.surface,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppDims.pagePadding,
          AppDims.lg,
          AppDims.pagePadding,
          AppDims.xxl,
        ),
        children: [
          // Identity card
          Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.primary, AppColors.primaryPressed],
              ),
              borderRadius: BorderRadius.circular(AppDims.card),
            ),
            padding: const EdgeInsets.all(AppDims.cardPadding),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: Colors.white24,
                  foregroundColor: Colors.white,
                  child: Text(
                    user.initials,
                    style: text.titleLarge?.copyWith(color: Colors.white),
                  ),
                ),
                const SizedBox(width: AppDims.lg),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.fullName,
                        style: text.titleLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '+256 ${user.phone}',
                        style: text.bodyMedium?.copyWith(
                          color: Colors.white.withValues(alpha: 0.85),
                        ),
                      ),
                      if (user.email != null)
                        Text(
                          user.email!,
                          style: text.bodySmall?.copyWith(
                            color: Colors.white.withValues(alpha: 0.75),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppDims.md),

          // Stats
          Row(
            children: [
              _StatTile(
                label: 'Orders',
                value: '${orders.orders.length}',
                icon: Icons.receipt_long_rounded,
              ),
              const SizedBox(width: AppDims.md),
              _StatTile(
                label: 'Completed',
                value: '${completed.length}',
                icon: Icons.task_alt_rounded,
              ),
              const SizedBox(width: AppDims.md),
              _StatTile(
                label: 'Total spent',
                value: money(spent).replaceAll('UGX ', ''),
                icon: Icons.savings_rounded,
              ),
            ],
          ),
          const SizedBox(height: AppDims.xl),

          _sectionLabel(context, 'ACCOUNT'),
          AppCard(
            child: Column(
              children: [
                NavChevronRow(
                  title: 'Edit personal details',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const EditPersonalDetailsScreen(),
                    ),
                  ),
                ),
                const Divider(height: 1),
                NavChevronRow(
                  title: 'Manage addresses',
                  subtitle: '${profile.addresses.length} saved',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => _AddressBookScreen(repo: repo),
                    ),
                  ),
                ),
                const Divider(height: 1),
                NavChevronRow(
                  title: 'Payment methods',
                  subtitle: 'Mobile Money · Cash on delivery',
                  onTap: () {},
                ),
              ],
            ),
          ),
          const SizedBox(height: AppDims.lg),

          _sectionLabel(context, 'PREFERENCES'),
          AppCard(
            child: Column(
              children: [
                CheckboxRow(
                  label: 'Order status updates',
                  checked: profile.orderUpdates,
                  onChanged: (v) => profile.setOrderUpdates(v ?? false),
                ),
                CheckboxRow(
                  label: 'Promotions & offers',
                  checked: profile.promotions,
                  onChanged: (v) => profile.setPromotions(v ?? false),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppDims.lg),

          _sectionLabel(context, 'SUPPORT'),
          AppCard(
            child: Column(
              children: [
                ExpandableCard(
                  title: 'Help & FAQ',
                  icon: Icons.help_outline_rounded,
                  surface: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      _Faq(
                        q: 'How fast is pickup?',
                        a: 'Within Kampala we collect within 24 hours of your booked slot.',
                      ),
                      _Faq(
                        q: 'What detergents do you use?',
                        a: 'Eco-friendly, fabric-safe products. Say "hypoallergenic" in the order notes and we switch.',
                      ),
                      _Faq(
                        q: 'Something shrank or went missing?',
                        a: 'Report it within 48 hours of delivery and we replace or refund at 10x the item price.',
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                NavChevronRow(
                  title: 'Rate SupaWash',
                  icon: Icons.star_outline_rounded,
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Thanks! Rating flow coming soon.'),
                      ),
                    );
                  },
                ),
                const Divider(height: 1),
                NavChevronRow(
                  title: 'About',
                  icon: Icons.info_outline_rounded,
                  onTap: () => showAboutDialog(
                    context: context,
                    applicationName: 'SupaWash',
                    applicationVersion: '1.0.4',
                    applicationLegalese:
                        'Freshness, Delivered.\nMakerere BUC course project — demo build with mock data.',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppDims.xl),
          PrimaryButton(
            label: 'Log out',
            icon: Icons.logout_rounded,
            onPressed: () => _confirmSignOut(context),
          ),
          const SizedBox(height: AppDims.md),
          Center(
            child: Text(
              'SupaWash v1.0.4 · Kampala, Uganda',
              style: text.bodySmall?.copyWith(color: AppColors.faint),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionLabel(BuildContext context, String label) => Padding(
    padding: const EdgeInsets.only(left: 4, bottom: AppDims.sm),
    child: Text(
      label,
      style: Theme.of(
        context,
      ).textTheme.labelSmall?.copyWith(color: AppColors.muted),
    ),
  );

  Future<void> _confirmSignOut(BuildContext context) async {
    final auth = context.read<AuthVM>();
    final yes = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text(
          'You can sign back in anytime with your phone number.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Stay'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Log out'),
          ),
        ],
      ),
    );
    if (yes != true || !context.mounted) return;
    // Root navigator: the whole shell (and its nested flow stack) is
    // discarded on sign-out.
    final navigator = Navigator.of(context, rootNavigator: true);
    await auth.signOut();
    navigator.pushNamedAndRemoveUntil('/sign-in', (_) => false);
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Expanded(
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppDims.input),
          border: Border.all(color: AppColors.borderSoft),
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppDims.md,
          vertical: AppDims.lg,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20, color: AppColors.primary),
            const SizedBox(height: AppDims.sm),
            Text(
              value,
              style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            Text(label, style: text.bodySmall?.copyWith(fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

class _Faq extends StatelessWidget {
  const _Faq({required this.q, required this.a});

  final String q;
  final String a;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppDims.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(q, style: text.titleSmall?.copyWith(fontSize: 14.5)),
          const SizedBox(height: 2),
          Text(a, style: text.bodySmall),
        ],
      ),
    );
  }
}

/// Full-screen address book reached from Profile → Manage addresses.
class _AddressBookScreen extends StatelessWidget {
  const _AddressBookScreen({required this.repo});

  final OrderRepository repo;

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileVM>();
    final text = Theme.of(context).textTheme;
    return Scaffold(
      backgroundColor: AppColors.surfaceAlt,
      appBar: AppBar(title: const Text('Saved addresses')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add-address',
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        onPressed: () => showAddressEditor(context, profile),
        icon: const Icon(Icons.add_location_alt_rounded),
        label: const Text('Add address'),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(
          AppDims.pagePadding,
          AppDims.lg,
          AppDims.pagePadding,
          96,
        ),
        itemCount: profile.addresses.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppDims.md),
        itemBuilder: (context, i) {
          final a = profile.addresses[i];
          return AppCard(
            child: Row(
              children: [
                Icon(
                  a.isDefault ? Icons.home_rounded : Icons.location_on_outlined,
                  color: AppColors.primary,
                ),
                const SizedBox(width: AppDims.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        a.label,
                        style: text.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(a.lines, style: text.bodySmall),
                      if (a.isDefault)
                        Text(
                          'Default for pickup',
                          style: text.bodySmall?.copyWith(
                            color: AppColors.successDark,
                            fontSize: 12,
                          ),
                        ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  icon: const Icon(
                    Icons.more_vert_rounded,
                    color: AppColors.muted,
                  ),
                  onSelected: (v) async {
                    if (v == 'edit') {
                      showAddressEditor(context, profile, existing: a);
                    } else if (v == 'default') {
                      for (final x in profile.addresses) {
                        await profile.updateAddress(
                          Address(
                            id: x.id,
                            label: x.label,
                            lines: x.lines,
                            isDefault: x.id == a.id,
                          ),
                        );
                      }
                    } else if (v == 'delete') {
                      await profile.deleteAddress(a.id);
                    }
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'edit', child: Text('Edit')),
                    PopupMenuItem(
                      value: 'default',
                      child: Text('Make default'),
                    ),
                    PopupMenuItem(value: 'delete', child: Text('Delete')),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Bottom-sheet editor used by Profile's address book and the Schedule step.
Future<void> showAddressEditor(
  BuildContext context,
  ProfileVM profile, {
  Address? existing,
}) async {
  final label = TextEditingController(text: existing?.label ?? '');
  final lines = TextEditingController(text: existing?.lines ?? '');
  var asDefault = existing?.isDefault ?? profile.addresses.isEmpty;
  String? error;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) => StatefulBuilder(
      builder: (sheetContext, setSheetState) => Padding(
        padding: EdgeInsets.fromLTRB(
          AppDims.pagePadding,
          0,
          AppDims.pagePadding,
          MediaQuery.viewInsetsOf(sheetContext).bottom + AppDims.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              existing == null ? 'Add address' : 'Edit address',
              style: Theme.of(
                sheetContext,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: AppDims.lg),
            LabeledField(
              label: 'Label',
              child: TextField(
                controller: label,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  hintText: 'Home, Work, Mum’s place…',
                ),
              ),
            ),
            const SizedBox(height: AppDims.md),
            LabeledField(
              label: 'Street / area',
              child: TextField(
                controller: lines,
                maxLines: 2,
                decoration: const InputDecoration(
                  hintText: 'Plot 14 Bukoto St, Ntinda, near Total Station',
                ),
              ),
            ),
            if (error != null)
              Padding(
                padding: const EdgeInsets.only(top: AppDims.sm),
                child: Text(
                  error!,
                  style: TextStyle(color: AppColors.error, fontSize: 13),
                ),
              ),
            CheckboxRow(
              label: 'Use as default pickup address',
              checked: asDefault,
              onChanged: (v) => setSheetState(() => asDefault = v ?? false),
            ),
            const SizedBox(height: AppDims.sm),
            PrimaryButton(
              label: 'Save address',
              onPressed: () async {
                final l = label.text.trim();
                final s = lines.text.trim();
                if (l.isEmpty || s.length < 8) {
                  setSheetState(
                    () => error = 'Enter a label and a detailed address.',
                  );
                  return;
                }
                final id =
                    existing?.id ??
                    'addr-${DateTime.now().millisecondsSinceEpoch}';
                if (asDefault) {
                  for (final x in profile.addresses.where((x) => x.isDefault)) {
                    await profile.updateAddress(
                      Address(id: x.id, label: x.label, lines: x.lines),
                    );
                  }
                }
                if (existing == null) {
                  await profile.addAddress(
                    Address(id: id, label: l, lines: s, isDefault: asDefault),
                  );
                } else {
                  await profile.updateAddress(
                    Address(id: id, label: l, lines: s, isDefault: asDefault),
                  );
                }
                if (sheetContext.mounted) Navigator.of(sheetContext).pop();
              },
            ),
          ],
        ),
      ),
    ),
  );
}
