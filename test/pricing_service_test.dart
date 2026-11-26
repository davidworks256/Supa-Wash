import 'package:flutter_test/flutter_test.dart';
import 'package:supawash/repositories/pricing_service.dart';

void main() {
  group('PricingService', () {
    final prices = {'wf_shirt': 2500, 'wf_trousers': 3500};

    test('subtotal multiplies qty by unit price', () {
      expect(
        PricingService.subtotal({'wf_shirt': 2, 'wf_trousers': 1}, prices),
        8500,
      );
    });

    test('empty cart subtotal is zero', () {
      expect(PricingService.subtotal({}, prices), 0);
    });

    test('SAVE15 gives UGX 1,500 off', () {
      expect(PricingService.discountFor('SAVE15', 8500), 1500);
    });

    test('unknown or empty code gives no discount', () {
      expect(PricingService.discountFor('NOPE', 8500), 0);
      expect(PricingService.discountFor(null, 8500), 0);
    });

    test('code is case-insensitive with surrounding spaces', () {
      expect(PricingService.discountFor(' save15 ', 8500), 1500);
    });

    test('FRESH10 requires a 5,000 minimum subtotal', () {
      expect(PricingService.discountFor('FRESH10', 4000), 0);
      expect(PricingService.discountFor('FRESH10', 5000), 1000);
    });

    test('wireframe total: 8,500 + 3,000 fee - 1,500 promo = 10,000', () {
      expect(PricingService.total(subtotal: 8500, discount: 1500), 10000);
    });

    test('discount cannot push the total negative', () {
      expect(PricingService.total(subtotal: 0, discount: 1500), 3000 - 1500);
      expect(
        PricingService.total(subtotal: 1000, discount: 999999),
        0,
      );
    });
  });
}
