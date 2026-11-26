import 'package:flutter/material.dart';

import 'screens/home/home_shell.dart';
import 'screens/sign_in/sign_in_screen.dart';
import 'screens/sign_up/sign_up_screen.dart';
import 'screens/splash/splash_screen.dart';
import 'theme/app_theme.dart';

abstract final class Routes {
  static const splash = '/';
  static const signIn = '/sign-in';
  static const signUp = '/sign-up';
  static const shell = '/home';
}

class SupaWashApp extends StatelessWidget {
  const SupaWashApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SupaWash',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      initialRoute: Routes.splash,
      routes: {
        Routes.splash: (_) => const SplashScreen(),
        Routes.signIn: (_) => const SignInScreen(),
        Routes.signUp: (_) => const SignUpScreen(),
        // The order-flow screens live on HomeShell's nested Navigator so
        // they stay inside its provider scope — no root-level route for them.
        Routes.shell: (_) => const HomeShell(),
      },
    );
  }
}
