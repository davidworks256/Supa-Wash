import 'package:flutter_test/flutter_test.dart';
import 'package:supawash/models/time_slot.dart';
import 'package:supawash/repositories/schedule_rules.dart';

void main() {
  final morning = TimeSlot.standard[0]; // 8-10
  final midday = TimeSlot.standard[1]; // 10-12
  final afternoon = TimeSlot.standard[2]; // 14-16

  DateTime day(int offset) {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day + offset);
  }

  group('ScheduleRules turnaround', () {
    test('pickup today 8-10 -> delivery same-day 14-16 fails 48h rule', () {
      expect(
        ScheduleRules.meetsTurnaround(
          pickupDate: day(0),
          pickupSlot: morning,
          deliveryDate: day(0),
          deliverySlot: afternoon,
        ),
        isFalse,
      );
    });

    test('pickup tomorrow 8-10 -> delivery next+2 10-12 passes (50h)', () {
      expect(
        ScheduleRules.meetsTurnaround(
          pickupDate: day(1),
          pickupSlot: morning,
          deliveryDate: day(3),
          deliverySlot: midday,
        ),
        isTrue,
      );
    });

    test('exactly 48h after pickup end passes', () {
      // pickup ends 10:00 on day(1); delivery starts 10:00 on day(3) = 48h.
      expect(
        ScheduleRules.meetsTurnaround(
          pickupDate: day(1),
          pickupSlot: morning,
          deliveryDate: day(3),
          deliverySlot: midday,
        ),
        isTrue,
      );
    });

    test('one hour short of 48h fails', () {
      // pickup ends 12:00 day(1); delivery starts 10:00 day(3) = 46h.
      expect(
        ScheduleRules.meetsTurnaround(
          pickupDate: day(1),
          pickupSlot: midday,
          deliveryDate: day(3),
          deliverySlot: midday,
        ),
        isFalse,
      );
    });

    test('deliveryProblem explains the violation', () {
      expect(
        ScheduleRules.deliveryProblem(
          pickupDate: day(1),
          pickupSlot: midday,
          deliveryDate: day(2),
          deliverySlot: afternoon,
        ),
        contains('48 hours'),
      );
      expect(
        ScheduleRules.deliveryProblem(
          pickupDate: day(1),
          pickupSlot: morning,
          deliveryDate: day(3),
          deliverySlot: midday,
        ),
        isNull,
      );
    });

    test('earliestDelivery is pickup end + 48h', () {
      final e = ScheduleRules.earliestDelivery(
        pickupDate: day(1),
        pickupSlot: morning,
      );
      expect(e, DateTime(day(1).year, day(1).month, day(1).day + 2, 10));
    });
  });

  group('Slot capacity', () {
    test('afternoon pickup slot is full tomorrow only', () {
      expect(ScheduleRules.isSlotFull(day(1), afternoon), isTrue);
      expect(ScheduleRules.isSlotFull(day(2), afternoon), isFalse);
      expect(ScheduleRules.isSlotFull(day(1), morning), isFalse);
    });
  });

  group('Suggested dates', () {
    test('returns the next two days', () {
      final dates = ScheduleRules.suggestedDates(DateTime(2026, 11, 10));
      expect(dates, [DateTime(2026, 11, 11), DateTime(2026, 11, 12)]);
    });
  });
}
