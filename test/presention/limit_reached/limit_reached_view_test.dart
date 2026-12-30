import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/api/subscription/subscription_plan.dart';
import 'package:tut_care/api/subscription/usage.dart';
import 'package:tut_care/core/theme/theme.dart';
import 'package:tut_care/core/widgets/widgets.dart';
import 'package:tut_care/presention/limit_reached/views/limit_reached_view.dart';
import 'package:tut_care/presention/limit_reached/views_model/limit_reached_args.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/subscription_setup.dart';

Future<List<String>> _open(
  WidgetTester tester, {
  required LimitKind kind,
  PlanId? plan,
  Locale locale = const Locale('en'),
  ThemeMode mode = ThemeMode.light,
  Size size = const Size(390, 844),
}) async {
  await registerRepository(tester, plan: plan);
  final announced = <String>[];
  tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler<dynamic>(
    SystemChannels.accessibility,
    (message) async {
      if (message is Map && message['type'] == 'announce') {
        announced.add((message['data'] as Map)['message'] as String);
      }
      return null;
    },
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger
        .setMockDecodedMessageHandler<dynamic>(
            SystemChannels.accessibility, null),
  );
  setScreenSize(tester, size);
  await pumpApp(
    tester,
    locale: locale,
    themeMode: mode,
    home: LimitReachedView(
      args: LimitReachedArgs(kind: kind, renewsOn: DateTime(2027, 3, 14)),
    ),
  );
  await settle(tester);
  return announced;
}

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await loadAppFonts();
  });

  group('Limit reached (English)', () {
    testWidgets('a daily limit renews tomorrow at 12:00 AM', (tester) async {
      await _open(tester, kind: LimitKind.imagesToday, plan: PlanId.plus);
      expect(
        find.text("You've used all your image descriptions today"),
        findsOneWidget,
      );
      expect(find.text('Renews tomorrow at 12:00 AM'), findsOneWidget);
      expect(find.text('Add balance'), findsOneWidget);
      expect(find.text('See plans'), findsOneWidget);
    });

    testWidgets('a monthly limit renews on the backend date', (tester) async {
      await _open(tester, kind: LimitKind.speechMonth, plan: PlanId.pro);
      expect(
        find.text("You've used all your speech minutes this month"),
        findsOneWidget,
      );
      expect(find.text('Renews on March 14, 2027'), findsOneWidget);
    });

    testWidgets('a Free user is offered the plans, not top-ups',
        (tester) async {
      await _open(tester, kind: LimitKind.imagesToday);
      expect(find.text('Add balance'), findsNothing);
      expect(find.text('See plans'), findsOneWidget);
    });

    testWidgets('a screen reader hears it without the user asking',
        (tester) async {
      final said =
          await _open(tester, kind: LimitKind.commandsToday, plan: PlanId.plus);
      expect(
        said.single,
        "You've used all your voice commands today. Renews tomorrow at 12:00 AM",
      );
    });

    testWidgets('buttons are at least 48 high and the title is a header',
        (tester) async {
      await _open(tester, kind: LimitKind.imagesToday, plan: PlanId.plus);
      for (final b in tester.widgetList(find.byType(TcButton))) {
        expect(tester.getSize(find.byWidget(b)).height,
            greaterThanOrEqualTo(TcSizes.touchMin));
      }
      final handle = tester.ensureSemantics();
      expect(
        tester.getSemantics(
          find.text("You've used all your image descriptions today"),
        ),
        matchesSemantics(
          label: "You've used all your image descriptions today",
          isHeader: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('200% text, tablet and dark mode', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _open(tester,
          kind: LimitKind.imagesMonth,
          plan: PlanId.plus,
          size: const Size(320, 640));
      expect(tester.takeException(), isNull);
      tester.platformDispatcher.clearTextScaleFactorTestValue();
      await _open(tester,
          kind: LimitKind.imagesMonth,
          plan: PlanId.plus,
          mode: ThemeMode.dark,
          size: const Size(1024, 1366));
      expect(
        tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
        TcColors.dark.bgCanvas,
      );
      expect(
        tester.getSize(find.byType(TcButton).first).width,
        lessThanOrEqualTo(TcSizes.contentMaxWidth),
      );
    });
  });

  group('Limit reached (Arabic)', () {
    testWidgets('daily and monthly copy', (tester) async {
      await _open(tester,
          kind: LimitKind.imagesToday,
          plan: PlanId.plus,
          locale: const Locale('ar'));
      expect(
          find.text('خلصت أوصاف الصور النهاردة المتاحة ليك'), findsOneWidget);
      expect(find.text('هتتجدد بكرة الساعة ١٢ بالليل'), findsOneWidget);
      expect(find.text('اشحن رصيد'), findsOneWidget);
      expect(find.text('شوف الباقات'), findsOneWidget);
      await _open(tester,
          kind: LimitKind.speechMonth,
          plan: PlanId.pro,
          locale: const Locale('ar'));
      expect(find.text('هتتجدد يوم ١٤ مارس ٢٠٢٧'), findsOneWidget);
    });
  });
}
