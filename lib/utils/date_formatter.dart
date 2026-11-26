import 'package:intl/intl.dart';

/// "Fri 31 Oct" — date chips.
final _chipDate = DateFormat('EEE d MMM');

/// "Sat 1 Nov, 2 to 4pm" — delivery lines.
String slotLabel(DateTime day, String timeText) =>
    '${_chipDate.format(day)}, $timeText';

/// "Thu 30 Oct, 2:30pm" — timeline timestamps.
String timestampLabel(DateTime t) =>
    '${_chipDate.format(t)}, ${DateFormat('h:mma').format(t).toLowerCase()}';

/// "30 Oct" — history cards.
String shortDate(DateTime t) => DateFormat('d MMM').format(t);
