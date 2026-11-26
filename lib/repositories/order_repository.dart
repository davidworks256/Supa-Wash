import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/address.dart';
import '../models/order.dart';
import '../models/order_line.dart';
import '../models/order_status.dart';
import '../models/service_type.dart';
import '../models/time_slot.dart';
import 'catalog_repository.dart';
import 'pricing_service.dart';

/// Mock order store on SharedPreferences with a deterministic demo clock.
class OrderRepository {
  OrderRepository(this._prefs);
  static const _ordersKey = 'sw.orders';
  static const _addressesKey = 'sw.addresses';
  static const _counterKey = 'sw.orderCounter';
  static const _seededKey = 'sw.seededOrders';

  final SharedPreferences _prefs;

  // ---- Seed data -------------------------------------------------------

  static const homeAddress = Address(
    id: 'home',
    label: 'Home',
    lines: 'Plot 14 Bukoto St, Ntinda, near Total Station',
    isDefault: true,
  );
  static const workAddress = Address(
    id: 'work',
    label: 'Work',
    lines: 'Plot 8 Lumumba Ave, Nakasero',
  );

  static List<Address> defaultAddresses() => [homeAddress, workAddress];

  /// Timeline anchor for seeded orders: placed 3 days ago at 2:30pm, so
  /// #1024 reads as mid-"Washing" on any day the demo runs.
  static DateTime seedPlacedAt() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day - 3, 14, 30);
  }

  Future<void> ensureSeed(String userId) async {
    if (_prefs.getString(_seededKey) == userId) return;
    final t0 = seedPlacedAt();
    final slots = TimeSlot.standard;
    final orders = <Order>[
      // #1024 — active, washing (wireframe: 2 shirts + 1 trousers,
      // subtotal 8,500, SAVE15 -1,500, total 10,000).
      Order(
        number: 1024,
        userId: userId,
        service: ServiceType.washAndFold,
        lines: [
          OrderLine(item: CatalogRepository.washAndFold[0], qty: 2),
          OrderLine(item: CatalogRepository.washAndFold[1], qty: 1),
        ],
        notes: 'Starch the shirts.',
        placedAt: t0,
        pickupDate: t0.add(const Duration(days: 1)),
        pickupSlot: slots[0],
        deliveryDate: t0.add(const Duration(days: 2)),
        deliverySlot: slots[2],
        address: homeAddress,
        contactPhone: '+256701234567',
        subtotalUgx: 8500,
        deliveryFeeUgx: PricingService.deliveryFeeUgx,
        discountUgx: 1500,
        totalUgx: 10000,
        appliedPromo: 'SAVE15',
        status: OrderStatus.washing,
        reachedAt: {
          OrderStatus.placed: t0,
          OrderStatus.pickedUp: DateTime(t0.year, t0.month, t0.day + 1, 9, 5),
          OrderStatus.washing: DateTime(t0.year, t0.month, t0.day + 1, 10, 0),
        },
        riderName: 'Denis Mukasa',
        riderPhone: '+256772998123',
      ),
      _delivered(
        number: 1019,
        userId: userId,
        service: ServiceType.dryCleaning,
        lines: [
          OrderLine(item: CatalogRepository.dryCleaning[0], qty: 1),
          OrderLine(item: CatalogRepository.dryCleaning[2], qty: 1),
        ],
        total: 24000,
        placedAgoDays: 19,
      ),
      _delivered(
        number: 1011,
        userId: userId,
        service: ServiceType.ironingOnly,
        lines: [
          OrderLine(item: CatalogRepository.ironingOnly[0], qty: 4),
          OrderLine(item: CatalogRepository.ironingOnly[1], qty: 1),
        ],
        total: 8000,
        placedAgoDays: 27,
      ),
      // #1008 — cancelled bedding, UGX 15,000.
      Order(
        number: 1008,
        userId: userId,
        service: ServiceType.bedding,
        lines: [
          OrderLine(item: CatalogRepository.bedding[0], qty: 1),
          OrderLine(item: CatalogRepository.bedding[1], qty: 1),
        ],
        notes: '',
        placedAt: t0.subtract(const Duration(days: 21)),
        pickupDate: t0.subtract(const Duration(days: 20)),
        pickupSlot: slots[1],
        deliveryDate: t0.subtract(const Duration(days: 18)),
        deliverySlot: slots[0],
        address: workAddress,
        contactPhone: '+256701234567',
        subtotalUgx: 15000,
        deliveryFeeUgx: 0,
        discountUgx: 0,
        totalUgx: 15000,
        status: OrderStatus.cancelled,
        reachedAt: {
          OrderStatus.placed: t0.subtract(const Duration(days: 21)),
          OrderStatus.cancelled: t0.subtract(const Duration(days: 21)),
        },
      ),
    ];
    await _write(orders);
    await _prefs.setInt(_counterKey, 1025);
    await _prefs.setString(_seededKey, userId);
  }

  Order _delivered({
    required int number,
    required String userId,
    required ServiceType service,
    required List<OrderLine> lines,
    required int total,
    required int placedAgoDays,
  }) {
    final placed = seedPlacedAt().subtract(Duration(days: placedAgoDays));
    final slots = TimeSlot.standard;
    return Order(
      number: number,
      userId: userId,
      service: service,
      lines: lines,
      notes: '',
      placedAt: placed,
      pickupDate: placed.add(const Duration(days: 1)),
      pickupSlot: slots[0],
      deliveryDate: placed.add(const Duration(days: 3)),
      deliverySlot: slots[1],
      address: homeAddress,
      contactPhone: '+256701234567',
      subtotalUgx: total - PricingService.deliveryFeeUgx,
      deliveryFeeUgx: PricingService.deliveryFeeUgx,
      discountUgx: 0,
      totalUgx: total,
      status: OrderStatus.delivered,
      reachedAt: {
        for (final s in OrderStatus.timelineSteps)
          s: placed.add(Duration(hours: s.stepIndex * 20)),
      },
      riderName: 'Denis Mukasa',
      riderPhone: '+256772998123',
    );
  }

  // ---- Live status derived from the demo clock -------------------------

  /// Offsets after placement at which each timeline step is reached, used to
  /// advance newly placed orders through the pipeline during a demo.
  static const advanceOffsets = [
    Duration(minutes: 2), // pickedUp
    Duration(minutes: 4), // washing
    Duration(minutes: 6), // ready
    Duration(minutes: 8), // outForDelivery
    Duration(minutes: 10), // delivered
  ];

  bool _isSeededActive(Order o) =>
      o.number == 1024 && !o.reachedAt.containsKey(OrderStatus.ready);

  /// Effective status of [order] at wall-clock [now]. Seeded #1024 holds at
  /// its stored stage until manually advanced (long-press debug action);
  /// new orders auto-walk the pipeline from placement.
  OrderStatus statusAt(Order order, DateTime now) {
    if (order.status.isTerminal || _isSeededActive(order)) {
      return order.status;
    }
    var best = OrderStatus.placed;
    for (var i = 1; i < OrderStatus.timelineSteps.length; i++) {
      final due = order.placedAt.add(advanceOffsets[i - 1]);
      if (!now.isBefore(due)) {
        best = OrderStatus.timelineSteps[i];
      } else {
        break;
      }
    }
    return best;
  }

  /// Timestamps for every stage up to and including [status].
  Map<OrderStatus, DateTime> reachedThrough(Order order, OrderStatus status) {
    final map = Map<OrderStatus, DateTime>.from(order.reachedAt);
    if (status.isCancelled || status == OrderStatus.placed) return map;
    for (var i = 1; i <= status.stepIndex; i++) {
      final step = OrderStatus.timelineSteps[i];
      map.putIfAbsent(step, () => order.placedAt.add(advanceOffsets[i - 1]));
    }
    return map;
  }

  // ---- Persistence ------------------------------------------------------

  List<Order> load() {
    final raw = _prefs.getString(_ordersKey);
    if (raw == null) return [];
    return (jsonDecode(raw) as List)
        .map((e) => Order.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveAll(List<Order> orders) => _write(orders);

  Future<int> nextNumber() async {
    final n = _prefs.getInt(_counterKey) ?? 1025;
    await _prefs.setInt(_counterKey, n + 1);
    return n;
  }

  Future<void> _write(List<Order> orders) => _prefs.setString(
    _ordersKey,
    jsonEncode(orders.map((o) => o.toJson()).toList()),
  );

  List<Address> loadAddresses() {
    final raw = _prefs.getString(_addressesKey);
    if (raw == null) return defaultAddresses();
    return (jsonDecode(raw) as List)
        .map((e) => Address.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveAddresses(List<Address> addresses) =>
      _prefs.setString(_addressesKey, jsonEncode(addresses));
}
