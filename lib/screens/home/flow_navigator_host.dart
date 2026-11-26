import 'package:flutter/material.dart';

import '../../models/order.dart';
import '../../repositories/order_repository.dart';

/// The order-flow stack owned by HomeShell. Screens push onto the shell's
/// NESTED navigator (inside its MultiProvider) instead of the root one, so
/// their provider lookups can never outlive the scope that created them.
abstract interface class FlowHost {
  int get tabIndex;
  OrderRepository get repository;
  void selectTab(int index);
  void openNewOrder();
  void openNotifications();

  /// Opens the new-order screen with a draft prefilled from [order].
  void startReorder(Order order);
  void openSchedule();
  void openSummary();
  void openTrack(int orderNumber);
  void popFlow();

  /// Pops every flow screen off the nested stack, leaving just the tabs.
  void popAllFlow();

  /// After placing an order: clears the flow stack and opens tracking.
  void showTrackingAfterPlacing(int orderNumber);
}

class FlowHostScope extends InheritedWidget {
  const FlowHostScope({
    super.key,
    required this.host,
    required this.tabIndex,
    required super.child,
  });

  final FlowHost host;
  final int tabIndex;

  @override
  bool updateShouldNotify(FlowHostScope old) =>
      old.host != host || old.tabIndex != tabIndex;
}

extension FlowHostContext on BuildContext {
  FlowHost get flowHost {
    final host = dependOnInheritedWidgetOfExactType<FlowHostScope>()?.host;
    assert(
      host != null,
      'Flow screens must live inside HomeShell (nested flow Navigator)',
    );
    return host!;
  }
}
