import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/api/subscription/usage.dart';
import 'package:tut_care/presention/subscription/views/subscription_view.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/subscription_setup.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await loadAppFonts();
  });

  test('days left: at least one while the trial runs, rounded up', () {
    final now = DateTime(2027, 1, 1, 12);
    expect(trialDaysLeft(DateTime(2027, 1, 1, 18), now: now), 1);
    expect(trialDaysLeft(DateTime(2027, 1, 2, 12), now: now), 1);
    expect(trialDaysLeft(DateTime(2027, 1, 2, 18), now: now), 2);
    expect(trialDaysLeft(DateTime(2027, 1, 4, 12), now: now), 3);
  });

  Future<void> open(WidgetTester tester, Locale locale, {DateTime? end}) async {
    final repo = await registerRepository(tester);
    repo.trialEndsOn = end;
    setScreenSize(tester, const Size(390, 844));
    await pumpApp(tester, locale: locale, home: const SubscriptionView());
    await settle(tester);
  }

  testWidgets('shows the days left on the plans screen (English)',
      (tester) async {
    await open(tester, const Locale('en'),
        end: DateTime.now().add(const Duration(days: 2, hours: 3)));
    expect(find.text('3 days left in your free trial'), findsOneWidget);
  });

  testWidgets('Arabic uses the dual and plural forms', (tester) async {
    await open(tester, const Locale('ar'),
        end: DateTime.now().add(const Duration(days: 1, hours: 12)));
    expect(
      find.text('باقي يومين على انتهاء التجربة المجانية'),
      findsOneWidget,
    );
  });

  testWidgets('no trial, no banner', (tester) async {
    await open(tester, const Locale('en'));
    expect(find.textContaining('left in your free trial'), findsNothing);
  });

  testWidgets('the banner is a live region', (tester) async {
    await open(tester, const Locale('en'),
        end: DateTime.now().add(const Duration(days: 2, hours: 3)));
    final handle = tester.ensureSemantics();
    expect(
      tester.getSemantics(find.text('3 days left in your free trial')),
      matchesSemantics(
        label: '3 days left in your free trial',
        isLiveRegion: true,
      ),
    );
    handle.dispose();
  });
}
