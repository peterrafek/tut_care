import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/core/theme/theme.dart';
import 'package:tut_care/presention/request/counteroffer/views/counteroffer_sheet.dart';
import 'package:tut_care/presention/request/your_request/views/your_request_view.dart';

import '../../../helpers/pump_app.dart';

const Size _phone = Size(390, 844);

/// A widget test with semantics switched on, switched off again afterwards.
void semanticsWidgets(
  String description,
  Future<void> Function(WidgetTester tester) body,
) {
  testWidgets(description, (tester) async {
    final handle = tester.ensureSemantics();
    try {
      await body(tester);
    } finally {
      handle.dispose();
    }
  });
}

/// Opens C26 on its own route, over the plain overlay screen.
Future<void> _open(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  ThemeMode themeMode = ThemeMode.light,
  Size size = _phone,
}) async {
  setScreenSize(tester, size);
  await pumpApp(
    tester,
    locale: locale,
    themeMode: themeMode,
    initialRoute: RouteNames.counteroffer,
  );
  await settle(tester);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await loadAppFonts();
  });

  group('UI', () {
    testWidgets('shows the offer, the stepper, the note and both buttons', (
      tester,
    ) async {
      await _open(tester);

      expect(find.byType(CounterofferSheet), findsOneWidget);
      expect(find.text('Counter Kareem’s offer'), findsOneWidget);
      expect(
        find.text('Kareem asked for 100 EGP. You offered 80 EGP.'),
        findsOneWidget,
      );
      expect(find.text('90 EGP'), findsOneWidget);
      expect(find.text('Your new offer'), findsOneWidget);
      expect(find.text('Still not booked'), findsOneWidget);
      expect(
        find.text('Kareem can accept, decline or counter again.'),
        findsOneWidget,
      );
      expect(find.text('Send 90 EGP counteroffer'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Arabic is right-to-left with Arabic copy and digits', (
      tester,
    ) async {
      await _open(tester, locale: const Locale('ar'));

      final context = tester.element(find.byType(CounterofferSheet));
      expect(Directionality.of(context), ui.TextDirection.rtl);
      expect(find.text('قدّم عرضًا مضادًا لكريم'), findsOneWidget);
      expect(find.text('طلب كريم ١٠٠ ج.م. وعرضك ٨٠ ج.م.'), findsOneWidget);
      expect(find.text('٩٠ ج.م'), findsOneWidget);
      expect(find.text('عرضك الجديد'), findsOneWidget);
      expect(find.text('لم يتم الحجز بعد'), findsOneWidget);
      expect(
        find.text('يمكن لكريم القبول أو الرفض أو تقديم عرض جديد.'),
        findsOneWidget,
      );
      expect(find.text('إرسال عرض مضاد ٩٠ ج.م'), findsOneWidget);
      expect(find.text('إلغاء'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Arabic mirrors the stepper', (tester) async {
      await _open(tester, locale: const Locale('ar'));
      final minus = tester.getCenter(find.bySemanticsLabel('تقليل العرض'));
      final plus = tester.getCenter(find.bySemanticsLabel('زيادة العرض'));
      expect(minus.dx, greaterThan(plus.dx));
    });

    for (final theme in const [ThemeMode.light, ThemeMode.dark]) {
      for (final locale in const [Locale('en'), Locale('ar')]) {
        testWidgets('${locale.languageCode} / ${theme.name} uses its colours', (
          tester,
        ) async {
          await _open(tester, locale: locale, themeMode: theme);

          final colors =
              theme == ThemeMode.dark ? TcColors.dark : TcColors.light;
          // The sheet paints its own themed background with rounded top
          // corners.
          final material = tester.widget<Material>(
            find
                .descendant(
                  of: find.byType(CounterofferSheet),
                  matching: find.byType(Material),
                )
                .first,
          );
          expect(material.color, colors.bgSurfaceRaised);
          expect(material.shape, isA<RoundedRectangleBorder>());
          final barrier = tester.widget<ModalBarrier>(
            find.byType(ModalBarrier).last,
          );
          expect(
            barrier.color,
            colors.bgOverlay.withValues(alpha: CounterofferSheet.scrim),
          );
          expect(tester.takeException(), isNull);
        });
      }
    }

    testWidgets('follows a light/dark switch while it is open', (tester) async {
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      await _open(tester, themeMode: ThemeMode.system);

      Color sheetColor() => tester
          .widget<Material>(
            find
                .descendant(
                  of: find.byType(CounterofferSheet),
                  matching: find.byType(Material),
                )
                .first,
          )
          .color!;
      expect(sheetColor(), TcColors.light.bgSurfaceRaised);

      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      await settle(tester);
      expect(sheetColor(), TcColors.dark.bgSurfaceRaised);
      expect(tester.takeException(), isNull);
    });

    for (final size in const {
      'small phone': Size(320, 640),
      'phone': Size(390, 844),
      'tablet': Size(834, 1194),
    }.entries) {
      for (final locale in const [Locale('en'), Locale('ar')]) {
        testWidgets('no overflow on a ${size.key} in ${locale.languageCode}', (
          tester,
        ) async {
          await _open(tester, locale: locale, size: size.value);
          expect(tester.takeException(), isNull);
        });
      }
    }

    testWidgets('does not stretch across a tablet', (tester) async {
      await _open(tester, size: const Size(834, 1194));
      expect(
        tester.getSize(find.byType(CounterofferSheet)).width,
        lessThanOrEqualTo(600),
      );
    });

    testWidgets('large text scrolls instead of overflowing', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _open(tester, size: const Size(390, 700));

      expect(tester.takeException(), isNull);
      expect(find.byType(SingleChildScrollView), findsWidgets);
    });
  });

  group('New offer', () {
    Finder plus() => find.bySemanticsLabel('Increase offer');
    Finder minus() => find.bySemanticsLabel('Decrease offer');

    semanticsWidgets('starts halfway between 80 and 100', (tester) async {
      await _open(tester);
      expect(find.text('90 EGP'), findsOneWidget);
    });

    semanticsWidgets('(+) adds exactly 1 EGP per tap', (tester) async {
      await _open(tester);

      await tester.tap(plus());
      await tester.pump();
      expect(find.text('91 EGP'), findsOneWidget);
      expect(find.text('Send 91 EGP counteroffer'), findsOneWidget);

      await tester.tap(plus());
      await tester.tap(plus());
      await tester.pump();
      expect(find.text('93 EGP'), findsOneWidget);
    });

    semanticsWidgets('(−) subtracts exactly 1 EGP per tap', (tester) async {
      await _open(tester);

      await tester.tap(minus());
      await tester.pump();
      expect(find.text('89 EGP'), findsOneWidget);
      expect(find.text('Send 89 EGP counteroffer'), findsOneWidget);
    });

    semanticsWidgets('never goes below 0', (tester) async {
      await _open(tester);

      for (var i = 0; i < 90; i++) {
        await tester.tap(minus());
        await tester.pump();
      }
      expect(find.text('0 EGP'), findsOneWidget);

      await tester.tap(minus(), warnIfMissed: false);
      await tester.pump();
      expect(find.text('0 EGP'), findsOneWidget);
      expect(
        tester.getSemantics(minus()),
        isSemantics(
          label: 'Decrease offer',
          isButton: true,
          hasEnabledState: true,
          isEnabled: false,
        ),
      );
    });

    semanticsWidgets('Arabic shows Arabic digits', (tester) async {
      await _open(tester, locale: const Locale('ar'));

      await tester.tap(find.bySemanticsLabel('زيادة العرض'));
      await tester.pump();
      expect(find.text('٩١ ج.م'), findsOneWidget);
      expect(find.text('إرسال عرض مضاد ٩١ ج.م'), findsOneWidget);
    });
  });

  group('Opening and closing', () {
    testWidgets('Counter on C23 opens the sheet', (tester) async {
      setScreenSize(tester, _phone);
      await pumpApp(tester, initialRoute: RouteNames.yourRequest);
      expect(find.byType(CounterofferSheet), findsNothing);

      await tester.tap(find.text('Counter'));
      await settle(tester);

      expect(find.byType(CounterofferSheet), findsOneWidget);
      expect(find.text('Counter Kareem’s offer'), findsOneWidget);
      // C23 is still underneath.
      expect(find.byType(YourRequestView), findsOneWidget);
    });

    testWidgets('Send closes the sheet and returns the new price', (
      tester,
    ) async {
      setScreenSize(tester, _phone);
      await pumpApp(tester, initialRoute: RouteNames.yourRequest);
      final context = tester.element(find.byType(YourRequestView));

      final result = showCounterofferSheet(
        context,
        args: CounterofferArgs.designSample(),
      );
      await settle(tester);
      await tester.tap(find.text('Send 90 EGP counteroffer'));
      await settle(tester);

      expect(find.byType(CounterofferSheet), findsNothing);
      expect(await result, 90);
    });

    testWidgets('Send returns a changed price', (tester) async {
      final semantics = tester.ensureSemantics();
      setScreenSize(tester, _phone);
      await pumpApp(tester, initialRoute: RouteNames.yourRequest);
      final context = tester.element(find.byType(YourRequestView));

      final result = showCounterofferSheet(
        context,
        args: CounterofferArgs.designSample(),
      );
      await settle(tester);
      await tester.tap(find.bySemanticsLabel('Increase offer'));
      await tester.pump();
      await tester.tap(find.text('Send 91 EGP counteroffer'));
      await settle(tester);

      expect(await result, 91);
      semantics.dispose();
    });

    testWidgets('Cancel closes the sheet and returns nothing', (tester) async {
      setScreenSize(tester, _phone);
      await pumpApp(tester, initialRoute: RouteNames.yourRequest);
      final context = tester.element(find.byType(YourRequestView));

      final result = showCounterofferSheet(
        context,
        args: CounterofferArgs.designSample(),
      );
      await settle(tester);
      await tester.tap(find.text('Cancel'));
      await settle(tester);

      expect(find.byType(CounterofferSheet), findsNothing);
      expect(find.byType(YourRequestView), findsOneWidget);
      expect(await result, isNull);
    });

    testWidgets('tapping outside the sheet dismisses it', (tester) async {
      setScreenSize(tester, _phone);
      await pumpApp(tester, initialRoute: RouteNames.yourRequest);
      await tester.tap(find.text('Counter'));
      await settle(tester);

      await tester.tapAt(const Offset(195, 60));
      await settle(tester);

      expect(find.byType(CounterofferSheet), findsNothing);
    });
  });

  group('Standalone route', () {
    testWidgets('Cancel closes the sheet and shows C23', (tester) async {
      await _open(tester);
      expect(find.byType(CounterofferSheet), findsOneWidget);

      await tester.tap(find.text('Cancel'));
      await settle(tester);

      expect(find.byType(CounterofferSheet), findsNothing);
      expect(find.byType(YourRequestView), findsOneWidget);
      expect(find.text('Your request'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Cancel shows C23 in Arabic too', (tester) async {
      await _open(tester, locale: const Locale('ar'));

      await tester.tap(find.text('إلغاء'));
      await settle(tester);

      expect(find.byType(CounterofferSheet), findsNothing);
      expect(find.byType(YourRequestView), findsOneWidget);
      expect(find.text('طلبك'), findsOneWidget);
    });

    testWidgets('Send shows C23 as well', (tester) async {
      await _open(tester);

      await tester.tap(find.text('Send 90 EGP counteroffer'));
      await settle(tester);

      expect(find.byType(CounterofferSheet), findsNothing);
      expect(find.byType(YourRequestView), findsOneWidget);
    });

    testWidgets('tapping outside the sheet shows C23', (tester) async {
      await _open(tester);

      await tester.tapAt(const Offset(195, 60));
      await settle(tester);

      expect(find.byType(CounterofferSheet), findsNothing);
      expect(find.byType(YourRequestView), findsOneWidget);
    });
  });

  group('Accessibility', () {
    semanticsWidgets('buttons have meaningful labels', (tester) async {
      await _open(tester);

      for (final label in const [
        'Increase offer',
        'Decrease offer',
        'Send 90 EGP counteroffer',
        'Cancel',
      ]) {
        expect(
          tester.getSemantics(find.bySemanticsLabel(label)),
          isSemantics(label: label, isButton: true),
          reason: label,
        );
      }
    });

    semanticsWidgets('the title is a header', (tester) async {
      await _open(tester);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Counter Kareem’s offer')),
        isSemantics(label: 'Counter Kareem’s offer', isHeader: true),
      );
    });

    semanticsWidgets('the new offer is read with its caption', (tester) async {
      await _open(tester);

      expect(
        tester.getSemantics(find.bySemanticsLabel('Your new offer')),
        isSemantics(
          label: 'Your new offer',
          value: '90 EGP',
          isLiveRegion: true,
        ),
      );
      await tester.tap(find.bySemanticsLabel('Increase offer'));
      await tester.pump();
      expect(
        tester.getSemantics(find.bySemanticsLabel('Your new offer')),
        isSemantics(value: '91 EGP'),
      );
    });

    semanticsWidgets('Arabic labels are Arabic', (tester) async {
      await _open(tester, locale: const Locale('ar'));

      for (final label in const [
        'زيادة العرض',
        'تقليل العرض',
        'إرسال عرض مضاد ٩٠ ج.م',
        'إلغاء',
      ]) {
        expect(
          tester.getSemantics(find.bySemanticsLabel(label)),
          isSemantics(label: label, isButton: true),
          reason: label,
        );
      }
    });

    semanticsWidgets('tap targets are at least 48 × 48', (tester) async {
      await _open(tester);

      for (final label in const [
        'Increase offer',
        'Decrease offer',
        'Send 90 EGP counteroffer',
        'Cancel',
      ]) {
        final size = tester.getSize(find.bySemanticsLabel(label));
        expect(size.width, greaterThanOrEqualTo(48), reason: label);
        expect(size.height, greaterThanOrEqualTo(48), reason: label);
      }
    });
  });
}
