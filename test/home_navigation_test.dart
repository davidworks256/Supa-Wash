import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supawash/providers/auth_vm.dart';
import 'package:supawash/screens/home/home_shell.dart';
import 'package:supawash/theme/app_colors.dart';

void main() {
  testWidgets('home navigation switches tabs and keeps requested styling', (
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
      MultiProvider(
        providers: [
          Provider<SharedPreferences>.value(value: prefs),
          ChangeNotifierProvider<AuthVM>.value(value: auth),
        ],
        child: const MaterialApp(home: HomeShell()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Current order'), findsOneWidget);
    expect(
      tester.widget<Text>(find.text('Current order')).style?.color,
      Colors.white,
    );
    expect(
      tester
          .widget<Icon>(find.byIcon(Icons.check_circle_outline_rounded))
          .color,
      AppColors.primary,
    );
    final trackButton = tester.widget<OutlinedButton>(
      find.ancestor(
        of: find.text('Track order'),
        matching: find.byType(OutlinedButton),
      ),
    );
    expect(trackButton.style?.foregroundColor?.resolve(const {}), Colors.white);
    for (final step in [
      'Order',
      'Pickup',
      'Wash',
      'Ready',
      'Delivery',
      'Done',
    ]) {
      expect(find.text(step), findsOneWidget);
      expect(
        tester.widget<Text>(find.text(step)).style?.color,
        isNot(AppColors.primary),
      );
    }

    await tester.tap(find.byIcon(Icons.notifications_none_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('Order #1024 is being washed'), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Our services'), findsOneWidget);

    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();
    expect(find.text('My orders'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Profile'), findsWidgets);

    await tester.tap(find.text('Edit personal details'));
    await tester.pumpAndSettle();
    expect(find.text('Personal details'), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
    final personalDetailFields = find.byType(TextField);
    expect(personalDetailFields, findsNWidgets(3));
    await tester.enterText(personalDetailFields.at(0), 'Taylor O’Connor');
    await tester.enterText(personalDetailFields.at(1), '701234567');
    await tester.enterText(personalDetailFields.at(2), 'taylor@example.com');
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();
    expect(find.text('Taylor O’Connor'), findsOneWidget);
    expect(find.text('+256 701234567'), findsOneWidget);
    expect(find.text('taylor@example.com'), findsOneWidget);
  });
}
