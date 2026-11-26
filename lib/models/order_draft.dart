import 'address.dart';
import 'payment_method.dart';
import 'service_type.dart';
import 'time_slot.dart';

/// Mutable state shared across New Order -> Schedule -> Summary screens.
class OrderDraft {
  OrderDraft({required this.services});

  /// Catalog per service, injected from CatalogRepository.
  final Map<ServiceType, List<CatalogItemRef>> services;

  ServiceType service = ServiceType.washAndFold;
  final Map<String, int> qtyByItemId = {};
  String notes = '';

  DateTime? pickupDate;
  TimeSlot? pickupSlot;
  DateTime? deliveryDate;
  TimeSlot? deliverySlot;
  Address? address;
  String contactPhone = '';

  String? promoCode; // validated code currently applied
  PaymentMethod? payment;

  int get subtotal => services[service]!.fold(0, (sum, i) {
    return sum + i.unitPriceUgx * (qtyByItemId[i.id] ?? 0);
  });

  int get itemCount => qtyByItemId.values.fold(0, (a, b) => a + b);

  bool get hasItems => itemCount > 0;

  List<String> get selectedItemLabels => [
    for (final item in services[service]!)
      if ((qtyByItemId[item.id] ?? 0) > 0) '${item.name} x${qtyByItemId[item.id]}',
  ];

  void setQty(String itemId, int qty) {
    if (qty <= 0) {
      qtyByItemId.remove(itemId);
    } else {
      qtyByItemId[itemId] = qty;
    }
  }

  void reset() {
    service = ServiceType.washAndFold;
    qtyByItemId.clear();
    notes = '';
    pickupDate = null;
    pickupSlot = null;
    deliveryDate = null;
    deliverySlot = null;
    address = null;
    contactPhone = '';
    promoCode = null;
    payment = null;
  }
}

/// Lightweight view of a catalog entry used by the draft for pricing.
class CatalogItemRef {
  const CatalogItemRef(this.id, this.name, this.unitPriceUgx);

  final String id;
  final String name;
  final int unitPriceUgx;
}
