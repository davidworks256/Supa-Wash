import 'package:flutter_test/flutter_test.dart';
import 'package:supawash/models/order_status.dart';
import 'package:supawash/models/time_slot.dart';

void main() {
  group('OrderStatus', () {
    test('timeline steps map to indices 0-5, cancelled is off-timeline', () {
      expect(OrderStatus.placed.stepIndex, 0);
      expect(OrderStatus.delivered.stepIndex, 5);
      expect(OrderStatus.cancelled.stepIndex, -1);
    });

    test('active covers everything between placed and outForDelivery', () {
      for (final s in [
        OrderStatus.placed,
        OrderStatus.pickedUp,
        OrderStatus.washing,
        OrderStatus.ready,
        OrderStatus.outForDelivery,
      ]) {
        expect(s.isActive, isTrue, reason: '${s.name} should be active');
      }
      expect(OrderStatus.delivered.isActive, isFalse);
      expect(OrderStatus.cancelled.isActive, isFalse);
    });

    test('timelineSteps lists the six stages in order', () {
      expect(OrderStatus.timelineSteps.length, 6);
      expect(OrderStatus.timelineSteps.first, OrderStatus.placed);
      expect(OrderStatus.timelineSteps.last, OrderStatus.delivered);
    });
  });

  group('TimeSlot', () {
    test('labels render as designed ("8 to 10am", "2 to 4pm")', () {
      expect(TimeSlot.standard[0].label, '8 to 10am');
      expect(TimeSlot.standard[1].label, '10am to 12pm');
      expect(TimeSlot.standard[2].label, '2 to 4pm');
    });

    test('byId round-trips standard slots', () {
      for (final slot in TimeSlot.standard) {
        expect(TimeSlot.byId(slot.id), slot);
      }
      expect(TimeSlot.byId('nope'), isNull);
    });

    test('startOn/endOn build local datetimes on the given day', () {
      final day = DateTime(2026, 11, 12);
      final slot = TimeSlot.standard[2]; // afternoon 14-16
      expect(slot.startOn(day), DateTime(2026, 11, 12, 14));
      expect(slot.endOn(day), DateTime(2026, 11, 12, 16));
    });
  });
}
