import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/core/theme/theme.dart' show TcSizes;
import 'package:tut_care/core/widgets/widgets.dart';
import 'package:tut_care/presention/request/request_person/views/request_person_view.dart';
import 'package:tut_care/presention/home/views/home_view.dart';
import 'package:tut_care/presention/request/request_cancelled/views/request_cancelled_view.dart';

import '../../../helpers/pump_app.dart';

const _en = [
  'Request cancelled',
  'No payment was taken. Assistants who responded have been told.',
  'Make a new request',
  'Back to home',
];

const _ar = [
  'تم إلغاء الطلب',
  'لم يتم خصم أي مبلغ. وتم إبلاغ المساعدين الذين ردّوا.',
  'طلب جديد',
  'العودة للرئيسية',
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
    initialRoute: RouteNames.requestCancelled,
  );
}

Rect _button(WidgetTester tester, String label) => tester.getRect(
      find.ancestor(of: find.text(label), matching: find.byType(TcButton)),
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
    });

    testWidgets('shows the Arabic screen', (tester) async {
      await _open(tester, locale: const Locale('ar'));
      for (final t in _ar) {
        expect(find.text(t), findsOneWidget, reason: t);
      }
    });

    testWidgets('has no app bar', (tester) async {
      await _open(tester);
      expect(find.byType(TcAppBar), findsNothing);
    });
  });

  group('UI', () {
    testWidgets('stacks the two buttons as in Figma', (tester) async {
      await _open(tester);
      final a = _button(tester, _en[2]);
      final b = _button(tester, _en[3]);
      for (final r in [a, b]) {
        expect(r.left, 24);
        expect(r.right, 366);
        expect(r.height, 56);
      }
      expect(a.top, 700);
      expect(b.top, 768);
      expect(b.bottom, 824);
    });

    testWidgets('centres a 96 circle with the title and text below', (
      tester,
    ) async {
      await _open(tester);
      final circle = tester.getRect(_circle);
      expect(circle.size, const Size(96, 96));
      expect(circle.center.dx, 195);
      final title = tester.getRect(find.text(_en[0]));
      expect(title.center.dx, closeTo(195, 1));
      expect(title.top, greaterThan(circle.bottom));
      final message = tester.getRect(find.text(_en[1]));
      expect(message.left, greaterThanOrEqualTo(24));
      expect(message.right, lessThanOrEqualTo(366));
      expect(message.bottom, lessThan(683));
    });

    testWidgets('uses the brand-subtle circle in light and dark', (
      tester,
    ) async {
      Color? colour() =>
          (tester.widget<Container>(_circle).decoration! as BoxDecoration)
              .color;
      await _open(tester);
      expect(colour(), const Color(0xFFEEF6FB));
      await _open(tester, themeMode: ThemeMode.dark);
      expect(colour(), const Color(0xFF1C3D54));
    });

    testWidgets('button variants follow the design', (tester) async {
      await _open(tester);
      TcButton button(String l) => tester.widget<TcButton>(
            find.ancestor(of: find.text(l), matching: find.byType(TcButton)),
          );
      expect(button(_en[2]).variant, TcButtonVariant.primary);
      expect(button(_en[3]).variant, TcButtonVariant.secondary);
    });
  });

  group('RTL', () {
    testWidgets('Arabic is right to left with the same stack', (tester) async {
      await _open(tester, locale: const Locale('ar'));
      final context = tester.element(find.byType(RequestCancelledView));
      expect(Directionality.of(context), ui.TextDirection.rtl);
      expect(_button(tester, _ar[2]).top, 700);
      expect(_button(tester, _ar[3]).bottom, 824);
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
      final w = _button(tester, _en[2]).width;
      expect(w, lessThan(834));
      expect(w, lessThanOrEqualTo(TcSizes.contentMaxWidth));
    });

    testWidgets('keeps the buttons on a short screen', (tester) async {
      await _open(tester, size: const Size(390, 520));
      expect(tester.takeException(), isNull);
      expect(_button(tester, _en[3]).bottom, lessThanOrEqualTo(520));
    });

    testWidgets('scrolls instead of overflowing at 1.5x text', (tester) async {
      setScreenSize(tester, const Size(390, 844));
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpApp(
        tester,
        locale: const Locale('en'),
        themeMode: ThemeMode.light,
        initialRoute: RouteNames.requestCancelled,
      );
      expect(tester.takeException(), isNull);
      expect(find.text(_en[0]), findsOneWidget);
    });
  });

  group('Behaviour and accessibility', () {
    testWidgets('a new request starts empty, and Back goes Home', (
      tester,
    ) async {
      await setUpServices(tester);
      setScreenSize(tester, const Size(390, 844));
      await pumpApp(tester, initialRoute: RouteNames.home);
      final navigator =
          tester.state<NavigatorState>(find.byType(Navigator).first);
      navigator.pushNamed(RouteNames.requestPerson);
      await settle(tester);
      await tester.enterText(find.byType(TextField).first, 'The old one');
      navigator.pushNamed(RouteNames.requestCancelled);
      await settle(tester);
      await tester.tap(find.text(_en[2]));
      await settle(tester);
      expect(find.byType(RequestPersonView), findsOneWidget);
      expect(find.text('The old one'), findsNothing);
      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(find.byType(HomeView), findsOneWidget);
    });

    testWidgets('Back to home opens Home', (tester) async {
      await _open(tester);
      await tester.tap(find.text(_en[3]));
      await settle(tester);
      expect(find.byType(HomeView), findsOneWidget);
    });

    testWidgets('the title is a header and targets are 48 or more', (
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
      for (final l in _en.sublist(2)) {
        expect(_button(tester, l).height, greaterThanOrEqualTo(48));
      }
      handle.dispose();
    });
  });
}
