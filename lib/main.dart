import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'bootstrap_prefs_io.dart' if (dart.library.js_interop) 'bootstrap_prefs_web.dart';
import 'providers/auth_vm.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Resolve SharedPreferences before the first frame. If its web fetch hangs,
  // recover once and retry so HomeShell can read the initialized singleton.
  late SharedPreferences prefs;
  for (var attempt = 0;; attempt++) {
    try {
      final Future<SharedPreferences> pending = SharedPreferences.getInstance();
      prefs = await pending.timeout(const Duration(seconds: 3));
      break;
    } catch (_) {
      if (attempt == 0) {
        await recoverSharedPreferences();
      } else {
        rethrow;
      }
    }
  }
  final auth = await AuthVM.create(prefs);
  runApp(
    MultiProvider(
      providers: [
        Provider<SharedPreferences>.value(value: prefs),
        ChangeNotifierProvider.value(value: auth),
      ],
      child: const SupaWashApp(),
    ),
  );
}
