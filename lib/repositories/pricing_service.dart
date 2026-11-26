import '../models/promo.dart';

/// Pure pricing math: subtotal + delivery fee - discount.
abstract final class PricingService {
  static const deliveryFeeUgx = 3000;

  static int subtotal(Map<String, int> qtyByItemId, Map<String, int> priceByItemId) {
    var total = 0;
    qtyByItemId.forEach((id, qty) {
      total += (priceByItemId[id] ?? 0) * qty;
    });
    return total;
  }

  /// Discount capped so the total never goes negative.
  static int discountFor(String? code, int subtotal) {
    if (code == null) return 0;
    final promo = Promo.lookup(code);
    if (promo == null || !promo.applies(subtotal)) return 0;
    return promo.discountUgx;
  }

  static int total({required int subtotal, int? discount}) =>
      (subtotal + deliveryFeeUgx - (discount ?? discountFor(null, subtotal))).clamp(0, 1 << 40);
}
