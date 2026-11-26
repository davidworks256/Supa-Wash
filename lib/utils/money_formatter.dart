import 'package:intl/intl.dart';

final _ugx = NumberFormat('#,##0');

/// "UGX 10,000" — the only place amounts are formatted.
String money(int ugx) => 'UGX ${_ugx.format(ugx)}';

/// "- UGX 1,500" for discount rows.
String moneyDiscount(int ugx) => '- UGX ${_ugx.format(ugx)}';
