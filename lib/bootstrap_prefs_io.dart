import 'package:shared_preferences/shared_preferences.dart';

/// Non-web fallback: nothing to recover from; re-resolving lets the plugin
/// retry its own backend.
Future<void> recoverSharedPreferences() async {
  await SharedPreferences.getInstance();
}
