import 'dart:async';

import 'package:flutter/material.dart';

import '../models/order.dart';
import '../models/order_status.dart';
import '../models/service_type.dart';
import '../repositories/order_repository.dart';

enum OrderFilter { all, active, completed, cancelled }

extension OrderFilterX on OrderFilter {
  String get label => name[0].toUpperCase() + name.substring(1);

  bool matches(OrderStatus status) => switch (this) {
    OrderFilter.all => true,
    OrderFilter.active => status.isActive,
    OrderFilter.completed => status == OrderStatus.delivered,
    OrderFilter.cancelled => status == OrderStatus.cancelled,
  };
}

class OrdersVM extends ChangeNotifier {
  OrdersVM(this._repo, this._userId) {
    _orders = _repo.load().where((o) => o.userId == _userId).toList()
      ..sort((a, b) => b.placedAt.compareTo(a.placedAt));
    _ticker = Timer.periodic(const Duration(seconds: 15), (_) {
      // Re-notify so derived live statuses refresh on tracking/home screens.
      notifyListeners();
    });
  }

  OrderRepository _repo;
  final String _userId;

  late List<Order> _orders;
  Timer? _ticker;

  OrderFilter _filter = OrderFilter.all;
  OrderFilter get filter => _filter;
  set filter(OrderFilter f) {
    _filter = f;
    notifyListeners();
  }

  DateTime get _now => DateTime.now();

  /// Orders with their live-derived status applied.
  List<Order> get orders => [
    for (final o in _orders)
      o.copyWithStatus(_repo.statusAt(o, _now)),
  ];

  List<Order> get filteredOrders =>
      orders.where((o) => _filter.matches(o.status)).toList();

  Order? get activeOrder {
    for (final o in orders) {
      if (o.status.isActive) return o;
    }
    return null;
  }

  Order? byNumber(int number) =>
      orders.where((o) => o.number == number).firstOrNull;

  Future<void> add(Order order) async {
    _orders.insert(0, order);
    await _persist();
    notifyListeners();
  }

  Future<void> cancel(int number) async {
    final idx = _orders.indexWhere((o) => o.number == number);
    if (idx == -1) return;
    final o = _orders[idx];
    _orders[idx] = o.copyWith(
      status: OrderStatus.cancelled,
      reachedAt: {...o.reachedAt, OrderStatus.cancelled: _now},
    );
    await _persist();
    notifyListeners();
  }

  /// Hidden demo control (long-press the order number on Track screen):
  /// force the next timeline step onto a seeded/active order.
  Future<void> debugAdvance(int number) async {
    final idx = _orders.indexWhere((o) => o.number == number);
    if (idx == -1) return;
    final o = _orders[idx];
    if (o.status.isTerminal) return;
    final steps = OrderStatus.timelineSteps;
    final next = steps[(o.status.stepIndex + 1).clamp(0, steps.length - 1)];
    _orders[idx] = o.copyWith(
      status: next,
      reachedAt: {...o.reachedAt, next: _now},
    );
    await _persist();
    notifyListeners();
  }

  /// Prefill the New Order draft from a past order (Reorder action).
  Map<String, int>? quantitiesOf(int number) {
    final o = _orders.where((x) => x.number == number).firstOrNull;
    if (o == null) return null;
    return {for (final l in o.lines) l.item.id: l.qty};
  }

  ServiceType? serviceOf(int number) =>
      _orders.where((x) => x.number == number).firstOrNull?.service;

  OrderRepository get repository => _repo;

  /// Adopts the real persisted store once async seeding is done.
  void rebase(OrderRepository repo) {
    _repo = repo;
    _orders = repo.load().where((o) => o.userId == _userId).toList()
      ..sort((a, b) => b.placedAt.compareTo(a.placedAt));
    notifyListeners();
  }

  Future<void> _persist() => _repo.saveAll(_orders);

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}
