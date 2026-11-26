import '../models/time_slot.dart';

/// Slot capacity + the minimum-48h turnaround rule, enforced in both
/// directions between pickup and delivery selections.
abstract final class ScheduleRules {
  static const minTurnaround = Duration(hours: 48);

  /// Pickup slots booked solid in the seed data (afternoon, next day).
  static bool isSlotFull(DateTime day, TimeSlot slot) =>
      slot.id == 'afternoon' && _isTomorrow(day);

  static bool _isTomorrow(DateTime day) {
    final now = DateTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    return day.year == tomorrow.year &&
        day.month == tomorrow.month &&
        day.day == tomorrow.day;
  }

  /// The two quick-pick date chips offered for [from]'s section.
  static List<DateTime> suggestedDates(DateTime from) => [
    DateTime(from.year, from.month, from.day + 1),
    DateTime(from.year, from.month, from.day + 2),
  ];

  /// True when a delivery start is at least 48h after the pickup window end.
  static bool meetsTurnaround({
    required DateTime pickupDate,
    required TimeSlot pickupSlot,
    required DateTime deliveryDate,
    required TimeSlot deliverySlot,
  }) {
    final pickupEnd = pickupSlot.endOn(pickupDate);
    final deliveryStart = deliverySlot.startOn(deliveryDate);
    return deliveryStart.difference(pickupEnd) >= minTurnaround;
  }

  /// Earliest allowed delivery instant for a chosen pickup.
  static DateTime earliestDelivery({
    required DateTime pickupDate,
    required TimeSlot pickupSlot,
  }) => pickupSlot.endOn(pickupDate).add(minTurnaround);

  /// Human reason why a delivery choice is invalid, or null if fine.
  static String? deliveryProblem({
    required DateTime pickupDate,
    required TimeSlot pickupSlot,
    required DateTime deliveryDate,
    required TimeSlot deliverySlot,
  }) {
    if (!meetsTurnaround(
      pickupDate: pickupDate,
      pickupSlot: pickupSlot,
      deliveryDate: deliveryDate,
      deliverySlot: deliverySlot,
    )) {
      return 'Delivery must be at least 48 hours after pickup ends.';
    }
    return null;
  }
}
