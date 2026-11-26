// Web-only fallback: rebuild the SharedPreferences singleton from
// localStorage when the plugin round-trip failed. The legacy web store keeps
// values as raw JSON strings under `flutter.`-prefixed keys, so the same
// layout is decoded and fed back through setMockInitialValues (which also
// routes num -> double like the real backend).
import 'dart:convert';
// ignore: depend_on_referenced_packages
import 'package:web/web.dart' as web;

import 'package:shared_preferences/shared_preferences.dart';

Future<void> recoverSharedPreferences() async {
  final values = <String, Object>{};
  final storage = web.window.localStorage;
  for (var i = 0; i < storage.length; i++) {
    final fullKey = storage.key(i);
    if (fullKey == null || !fullKey.startsWith('flutter.')) continue;
    final raw = storage.getItem(fullKey);
    if (raw == null) continue;
    dynamic decoded = raw;
    try {
      decoded = jsonDecode(raw);
    } on FormatException {
      /* plain string value */
    }
    values[fullKey.substring('flutter.'.length)] = decoded as Object;
  }
  // The recovery path replaces the plugin backend after its fetch failed;
  // setMockInitialValues re-seeds the singleton from the decoded cache.
  // ignore: invalid_use_of_visible_for_testing_member
  SharedPreferences.setMockInitialValues(values);
  await SharedPreferences.getInstance();
}
