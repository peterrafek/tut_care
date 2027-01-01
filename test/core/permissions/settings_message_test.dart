import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tut_care/core/permissions/settings_message.dart';

Future<void> _show(WidgetTester tester, {VoidCallback? onSettings}) async {
  late BuildContext context;
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (c) {
            context = c;
            return const SizedBox.expand();
          },
        ),
      ),
    ),
  );
  ScaffoldMessenger.of(context)
      .showSnackBar(settingsMessage('Refused', onSettings: onSettings));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('with Settings it stays long enough, then leaves', (
    tester,
  ) async {
    await _show(tester, onSettings: () {});
    await tester.pump(const Duration(seconds: 9));
    expect(find.text('Refused'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    // Never left over the screen's own button.
    expect(find.text('Refused'), findsNothing);
  });

  testWidgets('Settings is called once', (tester) async {
    var calls = 0;
    await _show(tester, onSettings: () => calls++);
    await tester.tap(find.byType(SnackBarAction));
    expect(calls, 1);
  });

  testWidgets('without Settings there is no button', (tester) async {
    await _show(tester);
    expect(find.byType(SnackBarAction), findsNothing);
  });
}
