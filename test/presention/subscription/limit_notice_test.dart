import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/api/subscription/usage.dart';
import 'package:tut_care/presention/checkout/views/checkout_parts.dart';
import 'package:tut_care/presention/subscription/views/limit_notice.dart';
import 'package:tut_care/presention/subscription/views/subscription_view.dart';

import '../../helpers/pump_app.dart';

Future<void> _show(
  WidgetTester tester,
  LimitReached limit, {
  Locale locale = const Locale('en'),
  ThemeMode mode = ThemeMode.light,
  Size size = const Size(390, 844),
}) async {
  setScreenSize(tester, size);
  await pumpApp(
    tester,
    locale: locale,
    themeMode: mode,
    home: const Scaffold(body: Text('screen')),
  );
  showLimitNotice(tester.element(find.text('screen')), limit);
  await settle(tester);
}

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await loadAppFonts();
  });

  final monthEnd = DateTime(2027, 1, 31);
  for (final (locale, limit, message) in [
    (
      'en',
      const LimitReached(kind: LimitKind.imagesToday),
      "You've used all your image descriptions today. "
          'Renews tomorrow at 12:00 AM.',
    ),
    (
      'en',
      LimitReached(kind: LimitKind.speechMonth, renewsOn: monthEnd),
      "You've used all your speech minutes this month. "
          'Renews on January 31, 2027.',
    ),
    (
      'en',
      const LimitReached(kind: LimitKind.imagesMonth),
      "You've used all your image descriptions this month.",
    ),
    (
      'ar',
      const LimitReached(kind: LimitKind.commandsToday),
      'خلصت الأوامر الصوتية النهاردة المتاحة ليك. '
          'هتتجدد بكرة الساعة ١٢ بالليل.',
    ),
    (
      'ar',
      LimitReached(kind: LimitKind.imagesMonth, renewsOn: monthEnd),
      'خلصت أوصاف الصور الشهر ده المتاحة ليك. هتتجدد يوم ٣١ يناير ٢٠٢٧.',
    ),
  ]) {
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      testWidgets(
          '${limit.kind.name}, renews ${limit.renewsOn} ($locale $mode)',
          (tester) async {
        final handle = tester.ensureSemantics();
        await _show(tester, limit, locale: Locale(locale), mode: mode);
        expect(find.byType(CheckoutNotice), findsOneWidget);
        expect(
          tester.getSemantics(find.text(message)),
          isSemantics(label: message, isLiveRegion: true),
        );
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        handle.dispose();
      });
    }
  }

  testWidgets('See plans opens the plans and the notice goes away',
      (tester) async {
    await _show(tester, const LimitReached(kind: LimitKind.imagesToday));
    await tester.tap(find.text('See plans'));
    await settle(tester);
    expect(find.byType(SubscriptionView), findsOneWidget);
    expect(find.byType(LimitNotice), findsNothing);
  });

  testWidgets('it stays until it is closed', (tester) async {
    await _show(tester, const LimitReached(kind: LimitKind.imagesToday));
    await tester.pump(const Duration(minutes: 10));
    expect(find.byType(LimitNotice), findsOneWidget);
    await tester.tap(find.byType(IconButton));
    await settle(tester);
    expect(find.byType(LimitNotice), findsNothing);
  });

  testWidgets('fits at 200% text on a small screen', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    for (final locale in const [Locale('en'), Locale('ar')]) {
      await _show(
        tester,
        LimitReached(kind: LimitKind.speechMonth, renewsOn: monthEnd),
        locale: locale,
        size: const Size(320, 640),
      );
      expect(tester.takeException(), isNull);
    }
  });
}
