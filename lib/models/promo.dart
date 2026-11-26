/// A discount code. SAVE15 takes UGX 1,500 off when the subtotal qualifies.
class Promo {
  const Promo({required this.code, required this.discountUgx, this.minSubtotal = 0});

  final String code;
  final int discountUgx;
  final int minSubtotal;

  bool applies(int subtotal) => subtotal >= minSubtotal;

  static const known = <String, Promo>{
    'SAVE15': Promo(code: 'SAVE15', discountUgx: 1500),
    'FRESH10': Promo(code: 'FRESH10', discountUgx: 1000, minSubtotal: 5000),
  };

  static Promo? lookup(String input) => known[input.trim().toUpperCase()];
}
