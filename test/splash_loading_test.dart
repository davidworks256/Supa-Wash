import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supawash/app.dart';
import 'package:supawash/providers/auth_vm.dart';
import 'package:supawash/screens/splash/splash_screen.dart';

void main() {
  testWidgets('splash progress animates before navigating to home', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final auth = await AuthVM.create(prefs);
    await auth.signIn('772123456', 'KampalaWash2025');
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      auth.dispose();
    });

    await tester.pumpWidget(
      ChangeNotifierProvider<AuthVM>.value(
        value: auth,
        child: MaterialApp(
          home: const SplashScreen(),
          routes: {
            Routes.shell: (_) =>
                const Scaffold(body: Center(child: Text('Home screen'))),
          },
        ),
      ),
    );
    await tester.pump();

    final progressBar = find.byType(LinearProgressIndicator);
    expect(tester.widget<LinearProgressIndicator>(progressBar).value, 0);

    await tester.pump(const Duration(milliseconds: 800));
    final progress = tester.widget<LinearProgressIndicator>(progressBar).value!;
    expect(progress, greaterThan(0));
    expect(progress, lessThan(1));
    expect(find.text('Home screen'), findsNothing);

    await tester.pump(const Duration(milliseconds: 800));
    await tester.pumpAndSettle();
    expect(find.text('Home screen'), findsOneWidget);
  });
}
