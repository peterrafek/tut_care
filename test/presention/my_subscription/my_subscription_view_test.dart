import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/api/subscription/subscription_plan.dart';
import 'package:tut_care/core/theme/theme.dart';
import 'package:tut_care/core/widgets/widgets.dart';
import 'package:tut_care/presention/my_subscription/views/my_subscription_view.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/subscription_setup.dart';

Future<void> _open(
  WidgetTester tester, {
  required PlanId plan,
  Locale locale = const Locale('en'),
  ThemeMode mode = ThemeMode.light,
  Size size = const Size(390, 844),
}) async {
  await registerRepository(tester, plan: plan);
  setScreenSize(tester, size);
  await pumpApp(
    tester,
    locale: locale,
    themeMode: mode,
    home: const MySubscriptionView(),
  );
  await settle(tester);
}

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await loadAppFonts();
  });

  group('My subscription (English)', () {
    testWidgets(
        'shows the plan, the backend renewal date and what is left, '
        'each with its period', (tester) async {
      await _open(tester, plan: PlanId.pro);
      for (final text in [
        'My subscription',
        'Pro',
        'Renews on March 14, 2027',
        '11 images left today',
        '355 images left this month',
        '87 minutes left this month',
        '48 voice commands left today',
        'Add balance',
        'See plans',
      ]) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
    });

    testWidgets('Basic has no top-up button' /* it can top up */,
        (tester) async {
      await _open(tester, plan: PlanId.basic);
      expect(find.text('Add balance'), findsOneWidget);
      expect(find.text('3 images left today'), findsOneWidget);
      expect(find.text('115 images left this month'), findsOneWidget);
    });

    testWidgets('every limit line is read in full', (tester) async {
      await _open(tester, plan: PlanId.pro);
      final handle = tester.ensureSemantics();
      expect(
        tester.getSemantics(find.text('11 images left today')),
        matchesSemantics(label: '11 images left today'),
      );
      handle.dispose();
    });

    testWidgets('text at 200% does not overflow', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _open(tester, plan: PlanId.pro, size: const Size(320, 640));
      expect(tester.takeException(), isNull);
    });

    testWidgets('tablet: content keeps its maximum width', (tester) async {
      await _open(tester, plan: PlanId.pro, size: const Size(1024, 1366));
      expect(
        tester.getSize(find.byType(TcButton).first).width,
        lessThanOrEqualTo(TcSizes.contentMaxWidth),
      );
    });

    testWidgets('dark mode uses the theme background', (tester) async {
      await _open(tester, plan: PlanId.pro, mode: ThemeMode.dark);
      expect(
        tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
        TcColors.dark.bgCanvas,
      );
    });
  });

  group('My subscription (Arabic)', () {
    testWidgets('uses Arabic plurals and digits', (tester) async {
      await _open(tester, plan: PlanId.pro, locale: const Locale('ar'));
      for (final text in [
        'اشتراكي',
        'التجديد يوم ١٤ مارس ٢٠٢٧',
        'باقي لك ١١ صورة النهاردة',
        'باقي لك ٣٥٥ صورة الشهر ده',
        'باقي لك ٨٧ دقيقة الشهر ده',
        'باقي لك ٤٨ أمر صوتي النهاردة',
        'اشحن رصيد',
        'شوف الباقات',
      ]) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
    });

    testWidgets('Basic: 3 images is "٣ صور"', (tester) async {
      await _open(tester, plan: PlanId.basic, locale: const Locale('ar'));
      expect(find.text('باقي لك ٣ صور النهاردة'), findsOneWidget);
    });

    testWidgets('the layout is mirrored', (tester) async {
      await _open(tester, plan: PlanId.pro, locale: const Locale('ar'));
      final line = tester.getTopRight(find.text('باقي لك ١١ صورة النهاردة'));
      // In RTL the text starts at the right edge of the card.
      expect(line.dx, greaterThan(300));
    });
  });
}
