/// A bookable pickup/delivery window. Hours are local EAT (no DST in Uganda).
class TimeSlot {
  const TimeSlot(this.id, this.startHour, this.endHour);

  final String id;
  final int startHour;
  final int endHour;

  /// "8 to 10am", "10am to 12pm", "2 to 4pm" — suffix shown only when it
  /// changes across the window, matching the wireframe labels.
  String get label {
    final s = _fmt(startHour);
    final e = _fmt(endHour);
    if (s.endsWith('am') && e.endsWith('am')) return '${s.substring(0, s.length - 2)} to $e';
    if (s.endsWith('pm') && e.endsWith('pm')) return '${s.substring(0, s.length - 2)} to $e';
    return '$s to $e';
  }

  static const standard = <TimeSlot>[
    TimeSlot('morning', 8, 10),
    TimeSlot('midday', 10, 12),
    TimeSlot('afternoon', 14, 16),
  ];

  static TimeSlot? byId(String id) =>
      standard.where((s) => s.id == id).firstOrNull;

  DateTime startOn(DateTime day) =>
      DateTime(day.year, day.month, day.day, startHour);

  DateTime endOn(DateTime day) => DateTime(day.year, day.month, day.day, endHour);

  String _fmt(int hour) {
    if (hour == 12) return '12pm';
    final h12 = hour % 12;
    return '$h12${hour < 12 ? 'am' : 'pm'}';
  }

  @override
  bool operator ==(Object other) => other is TimeSlot && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
