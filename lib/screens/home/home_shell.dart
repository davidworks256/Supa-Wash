import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/order.dart';
import '../../providers/auth_vm.dart';
import '../../providers/order_flow_vm.dart';
import '../../providers/orders_vm.dart';
import '../../providers/profile_vm.dart';
import '../../repositories/order_repository.dart';
import '../../theme/app_colors.dart';
import '../history/order_history_screen.dart';
import '../notifications/notifications_screen.dart';
import '../new_order/new_order_screen.dart';
import '../profile/profile_screen.dart';
import '../schedule_address/schedule_address_screen.dart';
import '../summary_payment/summary_payment_screen.dart';
import '../track_order/track_order_screen.dart';
import 'flow_navigator_host.dart';
import 'home_tab.dart';

/// Bottom-nav container (Home / History / Profile). Owns the session-scoped
/// view models — orders, profile, and the shared order draft — behind a nested
/// Navigator so the flow screens (new order / schedule / summary / track) are
/// pushed INSIDE this widget's MultiProvider. They must never go on the root
/// Navigator: if a shell rebuild ever re-created this subtree while those
/// routes were mounted above it, their provider lookups would fail. With the
/// nested stack the scope can only be torn down together with the routes
/// inside it.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _FlowPage<T extends Widget> extends Page<T> {
  const _FlowPage({required super.name, required this.child});

  final T child;

  @override
  Route<T> createRoute(BuildContext context) =>
      MaterialPageRoute(builder: (_) => child, settings: this);
}

class _HomeShellState extends State<HomeShell> implements FlowHost {
  int _index = 0;
  final GlobalKey<NavigatorState> _flowNavKey = GlobalKey<NavigatorState>();

  late final OrderRepository _repo;
  late final String _userId = context.read<AuthVM>().user!.id;

  OrdersVM? _ordersVM;
  ProfileVM? _profileVM;
  OrderFlowVM? _flowVM;
  final List<_FlowPage<Widget>> _pages = [];

  @override
  void initState() {
    super.initState();
    _repo = OrderRepository(context.read<SharedPreferences>());
    WidgetsBinding.instance.addPostFrameCallback((_) => _seed());
  }

  Future<void> _seed() async {
    final repo = _repo;
    final hadOrders = repo.load().isNotEmpty;
    await repo.ensureSeed(_userId);
    if (!mounted || hadOrders) return;
    _ordersVM?.rebase(repo);
    _profileVM?.rebase(repo);
  }

  @override
  void dispose() {
    _ordersVM?.dispose();
    _profileVM?.dispose();
    _flowVM?.dispose();
    super.dispose();
  }

  NavigatorState get _flowNavigator => _flowNavKey.currentState!;

  @override
  int get tabIndex => _index;

  @override
  OrderRepository get repository => _repo;

  @override
  void selectTab(int i) => setState(() => _index = i);

  void _push(_FlowPage<Widget> page) {
    setState(() => _pages.add(page));
  }

  @override
  void openNewOrder() {
    _flowVM!.reset();
    _push(const _FlowPage(name: 'newOrder', child: NewOrderScreen()));
  }

  @override
  void openNotifications() => _push(
    const _FlowPage(name: 'notifications', child: NotificationsScreen()),
  );

  @override
  void startReorder(Order order) {
    _flowVM!.startReorder(order);
    _push(const _FlowPage(name: 'newOrder', child: NewOrderScreen()));
  }

  @override
  void openSchedule() =>
      _push(const _FlowPage(name: 'schedule', child: ScheduleAddressScreen()));

  @override
  void openSummary() =>
      _push(const _FlowPage(name: 'summary', child: SummaryPaymentScreen()));

  @override
  void openTrack(int orderNumber) => _push(
    _FlowPage(
      name: 'track#$orderNumber',
      child: TrackOrderScreen(orderNumber: orderNumber),
    ),
  );

  @override
  void popFlow() => _flowNavigator.pop();

  @override
  void popAllFlow() {
    if (_pages.isNotEmpty) setState(_pages.clear);
  }

  /// After placing an order: clear the whole flow stack back to the tabs and
  /// open tracking on top of them.
  @override
  void showTrackingAfterPlacing(int orderNumber) {
    setState(_pages.clear);
    openTrack(orderNumber);
  }

  void _onDidRemovePage(Page<dynamic> page) {
    setState(() => _pages.remove(page));
  }

  @override
  Widget build(BuildContext context) {
    final orders = _ordersVM ??= OrdersVM(_repo, _userId);
    final profile = _profileVM ??= ProfileVM(_repo);
    final flow = _flowVM ??= OrderFlowVM();
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: orders),
        ChangeNotifierProvider.value(value: profile),
        ChangeNotifierProvider.value(value: flow),
      ],
      child: FlowHostScope(
        host: this,
        tabIndex: _index,
        child: PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && _flowNavigator.canPop()) _flowNavigator.pop();
          },
          child: Navigator(
            key: _flowNavKey,
            pages: [
              const _FlowPage(name: 'tabs', child: _TabsView()),
              ..._pages,
            ],
            onDidRemovePage: _onDidRemovePage,
          ),
        ),
      ),
    );
  }
}

class _TabsView extends StatelessWidget {
  const _TabsView();

  @override
  Widget build(BuildContext context) {
    final shell = context.flowHost;
    return Scaffold(
      body: IndexedStack(
        index: shell.tabIndex,
        children: [
          HomeTab(
            onSeeAllOrders: () => shell.selectTab(1),
            onOpenNotifications: shell.openNotifications,
            onTrackOrder: shell.openTrack,
          ),
          const OrderHistoryScreen(),
          ProfileScreen(repo: shell.repository),
        ],
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.borderSoft)),
        ),
        child: SafeArea(
          top: false,
          maintainBottomViewPadding: true,
          child: NavigationBar(
            height: 66,
            backgroundColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
            indicatorColor: AppColors.primaryContainer,
            elevation: 0,
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            selectedIndex: shell.tabIndex,
            onDestinationSelected: shell.selectTab,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined, color: AppColors.muted),
                selectedIcon: Icon(
                  Icons.home_rounded,
                  color: AppColors.primary,
                ),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Icon(Icons.receipt_long_outlined, color: AppColors.muted),
                selectedIcon: Icon(
                  Icons.receipt_long_rounded,
                  color: AppColors.primary,
                ),
                label: 'History',
              ),
              NavigationDestination(
                icon: Icon(
                  Icons.person_outline_rounded,
                  color: AppColors.muted,
                ),
                selectedIcon: Icon(
                  Icons.person_rounded,
                  color: AppColors.primary,
                ),
                label: 'Profile',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
