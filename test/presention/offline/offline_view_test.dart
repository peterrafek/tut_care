import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/core/theme/theme.dart' show TcSizes;
import 'package:tut_care/core/widgets/widgets.dart';
import 'package:tut_care/presention/offline/views/offline_view.dart';

import '../../helpers/pump_app.dart';

const _en = [
  'You’re offline',
  'Check Wi-Fi or mobile data. Your draft request is saved on this phone.',
  'Try again',
];

const _ar = [
  'أنت غير متصل',
  'تحقق من الواي فاي أو بيانات الموبايل. مسودة طلبك محفوظة على هذا الهاتف.',
  'حاول مرة أخرى',
];

Future<void> _open(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  ThemeMode themeMode = ThemeMode.light,
  Size size = const Size(390, 844),
}) async {
  setScreenSize(tester, size);
  await pumpApp(
    tester,
    locale: locale,
    themeMode: themeMode,
    initialRoute: RouteNames.offline,
  );
}

Rect _button(WidgetTester tester) => tester.getRect(
      find.ancestor(of: find.text(_en[2]), matching: find.byType(TcButton)),
    );

Finder get _circle => find.byWidgetPredicate(
      (w) =>
          w is Container &&
          w.decoration is BoxDecoration &&
          (w.decoration! as BoxDecoration).shape == BoxShape.circle,
    );

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await loadAppFonts();
  });

  group('Copy', () {
    testWidgets('shows the English screen', (tester) async {
      await _open(tester);
      for (final t in _en) {
        expect(find.text(t), findsOneWidget, reason: t);
      }
      expect(find.byType(TcAppBar), findsNothing);
    });

    testWidgets('shows the Arabic screen', (tester) async {
      await _open(tester, locale: const Locale('ar'));
      for (final t in _ar) {
        expect(find.text(t), findsOneWidget, reason: t);
      }
    });
  });

  group('UI', () {
    testWidgets('pins one full-width 56 button as in Figma', (tester) async {
      await _open(tester);
      final b = _button(tester);
      expect(b.left, 24);
      expect(b.right, 366);
      expect(b.top, 768);
      expect(b.bottom, 824);
      expect(
        tester.widget<TcButton>(find.byType(TcButton)).variant,
        TcButtonVariant.primary,
      );
      expect(find.byType(TcButton), findsOneWidget);
    });

    testWidgets('centres a 96 circle, title and two lines of text', (
      tester,
    ) async {
      await _open(tester);
      final circle = tester.getRect(_circle);
      final title = tester.getRect(find.text(_en[0]));
      final message = tester.getRect(find.text(_en[1]));
      expect(circle.size, const Size(96, 96));
      expect(circle.center.dx, 195);
      expect(title.top, greaterThan(circle.bottom));
      expect(title.center.dx, closeTo(195, 1));
      // Two lines of 28.
      expect(message.height, 56);
      expect(message.left, greaterThanOrEqualTo(24));
      expect(message.right, lessThanOrEqualTo(366));
      expect(message.bottom, lessThan(751));
    });

    testWidgets('uses the warning colours in light and dark', (tester) async {
      Color? fill() =>
          (tester.widget<Container>(_circle).decoration! as BoxDecoration)
              .color;
      await _open(tester);
      expect(fill(), const Color(0xFFFFF4CC));
      await _open(tester, themeMode: ThemeMode.dark);
      expect(fill(), const Color(0xFF3A3218));
    });
  });

  group('RTL', () {
    testWidgets('Arabic is right to left with the same button', (tester) async {
      await _open(tester, locale: const Locale('ar'));
      final context = tester.element(find.byType(OfflineView));
      expect(Directionality.of(context), ui.TextDirection.rtl);
      final b = tester.getRect(
        find.ancestor(of: find.text(_ar[2]), matching: find.byType(TcButton)),
      );
      expect(b.top, 768);
      expect(b.bottom, 824);
      expect(tester.getRect(find.text(_ar[0])).center.dx, closeTo(195, 1));
    });
  });

  group('Layout', () {
    for (final w in [320.0, 390.0, 834.0]) {
      testWidgets('no overflow at $w wide', (tester) async {
        await _open(tester, size: Size(w, 844));
        expect(tester.takeException(), isNull);
        await _open(tester, locale: const Locale('ar'), size: Size(w, 844));
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('does not stretch on a tablet', (tester) async {
      await _open(tester, size: const Size(834, 1112));
      final w = _button(tester).width;
      expect(w, lessThan(834));
      expect(w, lessThanOrEqualTo(TcSizes.contentMaxWidth));
    });

    testWidgets('keeps the button on a short screen', (tester) async {
      await _open(tester, size: const Size(390, 420));
      expect(tester.takeException(), isNull);
      expect(_button(tester).bottom, lessThanOrEqualTo(420));
    });

    testWidgets('scrolls instead of overflowing at 1.5x text', (tester) async {
      setScreenSize(tester, const Size(390, 844));
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpApp(
        tester,
        locale: const Locale('en'),
        themeMode: ThemeMode.light,
        initialRoute: RouteNames.offline,
      );
      expect(tester.takeException(), isNull);
      expect(find.text(_en[0]), findsOneWidget);
    });
  });

  group('Behaviour and accessibility', () {
    testWidgets('Try again does nothing yet', (tester) async {
      await _open(tester);
      await tester.tap(find.text(_en[2]));
      await tester.pump();
      expect(find.byType(OfflineView), findsOneWidget);
    });

    testWidgets('the title is a header and the button is 48 or more', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _open(tester);
      expect(
        tester.getSemantics(find.text(_en[0])),
        matchesSemantics(
          label: _en[0],
          isHeader: true,
          textDirection: ui.TextDirection.ltr,
        ),
      );
      expect(_button(tester).height, greaterThanOrEqualTo(48));
      handle.dispose();
    });
  });
}
