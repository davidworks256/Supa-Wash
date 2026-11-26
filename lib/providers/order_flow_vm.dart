import 'dart:async';

import 'package:flutter/material.dart';

import '../models/address.dart';
import '../models/catalog_item.dart';
import '../models/order.dart';
import '../models/order_draft.dart';
import '../models/order_line.dart';
import '../models/order_status.dart';
import '../models/payment_method.dart';
import '../models/promo.dart';
import '../models/service_type.dart';
import '../models/time_slot.dart';
import '../repositories/catalog_repository.dart';
import '../repositories/order_repository.dart';
import '../repositories/pricing_service.dart';
import '../repositories/schedule_rules.dart';

/// Owns the mutable [OrderDraft] shared across New Order -> Schedule ->
/// Summary, plus placement. Created per flow by HomeShell; reset on tap of
/// "New order" and after placing/cancelling.
class OrderFlowVM extends ChangeNotifier {
  final OrderDraft draft = OrderDraft(
    services: {
      for (final s in ServiceType.values)
        s: CatalogRepository.forService(s)
            .map((i) => CatalogItemRef(i.id, i.name, i.unitPriceUgx))
            .toList(),
    },
  );

  String? _promoError;
  bool _placing = false;

  // ---- Cart -------------------------------------------------------------

  List<CatalogItem> get catalog => CatalogRepository.forService(draft.service);

  int qtyOf(String itemId) => draft.qtyByItemId[itemId] ?? 0;

  void setQty(String itemId, int qty) {
    draft.setQty(itemId, qty.clamp(0, 99));
    notifyListeners();
  }

  void setService(ServiceType s) {
    if (draft.service == s) return;
    draft.service = s;
    notifyListeners();
  }

  void setNotes(String v) {
    draft.notes = v;
    notifyListeners();
  }

  int get subtotal => PricingService.subtotal(draft.qtyByItemId, _priceMap);
  int get itemCount => draft.itemCount;
  bool get hasItems => draft.hasItems;

  Map<String, int> get _priceMap => {
    for (final item in catalog) item.id: item.unitPriceUgx,
  };

  // ---- Schedule ---------------------------------------------------------

  DateTime? get pickupDate => draft.pickupDate;
  TimeSlot? get pickupSlot => draft.pickupSlot;
  DateTime? get deliveryDate => draft.deliveryDate;
  TimeSlot? get deliverySlot => draft.deliverySlot;

  void setPickupDate(DateTime d) {
    draft.pickupDate = d;
    _enforceTurnaround(from: _Side.pickup);
    notifyListeners();
  }

  void setPickupSlot(TimeSlot s) {
    draft.pickupSlot = s;
    _enforceTurnaround(from: _Side.pickup);
    notifyListeners();
  }

  void setDeliveryDate(DateTime d) {
    draft.deliveryDate = d;
    _enforceTurnaround(from: _Side.delivery);
    notifyListeners();
  }

  void setDeliverySlot(TimeSlot s) {
    draft.deliverySlot = s;
    _enforceTurnaround(from: _Side.delivery);
    notifyListeners();
  }

  /// When one side changes, clear the other side if it became invalid.
  void _enforceTurnaround({required _Side from}) {
    final p = draft.pickupDate, ps = draft.pickupSlot;
    final d = draft.deliveryDate, ds = draft.deliverySlot;
    if (p == null || ps == null || d == null || ds == null) return;
    if (!ScheduleRules.meetsTurnaround(
      pickupDate: p, pickupSlot: ps, deliveryDate: d, deliverySlot: ds,
    )) {
      if (from == _Side.pickup) {
        draft.deliveryDate = null;
        draft.deliverySlot = null;
      } else {
        draft.pickupDate = null;
        draft.pickupSlot = null;
      }
    }
  }

  String? get scheduleProblem {
    if (draft.pickupDate == null || draft.pickupSlot == null) {
      return 'Choose a pickup date and time slot.';
    }
    if (draft.deliveryDate == null || draft.deliverySlot == null) {
      return 'Choose a delivery date and time slot at least 48 hours later.';
    }
    return ScheduleRules.deliveryProblem(
      pickupDate: draft.pickupDate!,
      pickupSlot: draft.pickupSlot!,
      deliveryDate: draft.deliveryDate!,
      deliverySlot: draft.deliverySlot!,
    );
  }

  bool get scheduleComplete => scheduleProblem == null;

  void setAddress(Address a) {
    draft.address = a;
    notifyListeners();
  }

  void setContactPhone(String v) {
    draft.contactPhone = v;
    notifyListeners();
  }

  // ---- Summary / payment --------------------------------------------------

  int get deliveryFee => PricingService.deliveryFeeUgx;
  int get discount => PricingService.discountFor(draft.promoCode, subtotal);
  int get total => PricingService.total(subtotal: subtotal, discount: discount);

  String? get promoError => _promoError;

  /// Returns null on success, error text otherwise.
  String? applyPromo(String code) {
    final promo = Promo.lookup(code);
    if (promo == null) {
      draft.promoCode = null;
      _promoError = 'Invalid code';
      notifyListeners();
      return _promoError;
    }
    if (!promo.applies(subtotal)) {
      draft.promoCode = null;
      _promoError = 'Requires a ${'UGX ${promo.minSubtotal}'} minimum';
      notifyListeners();
      return _promoError;
    }
    draft.promoCode = promo.code;
    _promoError = null;
    notifyListeners();
    return null;
  }

  void setPayment(PaymentMethod m) {
    draft.payment = m;
    notifyListeners();
  }

  PaymentMethod? get payment => draft.payment;
  bool get canPlace =>
      hasItems && scheduleComplete && draft.address != null && payment != null;

  // ---- Place --------------------------------------------------------------

  bool get placing => _placing;

  Future<Order?> place(OrderRepository repo, String userId) async {
    if (!canPlace || _placing) return null;
    _placing = true;
    notifyListeners();
    final now = DateTime.now();
    final lines = <OrderLine>[
      for (final item in catalog)
        if ((draft.qtyByItemId[item.id] ?? 0) > 0)
          OrderLine(item: item, qty: draft.qtyByItemId[item.id]!),
    ];
    final order = Order(
      number: await repo.nextNumber(),
      userId: userId,
      service: draft.service,
      lines: lines,
      notes: draft.notes.trim(),
      placedAt: now,
      pickupDate: draft.pickupDate!,
      pickupSlot: draft.pickupSlot!,
      deliveryDate: draft.deliveryDate!,
      deliverySlot: draft.deliverySlot!,
      address: draft.address!,
      contactPhone: draft.contactPhone.trim(),
      subtotalUgx: subtotal,
      deliveryFeeUgx: deliveryFee,
      discountUgx: discount,
      totalUgx: total,
      appliedPromo: draft.promoCode,
      payment: payment!,
      status: OrderStatus.placed,
      reachedAt: {OrderStatus.placed: now},
    );
    _placing = false;
    notifyListeners();
    return order;
  }

  /// Rebuilds the draft from a previous [order] ("reorder" from history).
  void startReorder(Order order) {
    reset();
    draft.service = order.service;
    for (final line in order.lines) {
      draft.setQty(line.item.id, line.qty);
    }
    draft.notes = order.notes;
    draft.address = order.address;
    draft.contactPhone = order.contactPhone;
    notifyListeners();
  }

  void reset() {
    draft.reset();
    _promoError = null;
    notifyListeners();
  }
}

enum _Side { pickup, delivery }
