import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/core/theme/theme.dart' show TcSizes;
import 'package:tut_care/core/widgets/widgets.dart';
import 'package:tut_care/presention/request/your_request/views/your_request_view.dart';
import 'package:tut_care/presention/home/views/home_view.dart';
import 'package:tut_care/presention/request/booking_cancelled/views/booking_cancelled_view.dart';

import '../../../helpers/pump_app.dart';

const _en = [
  'Your booking',
  'Cancelled',
  'Peter had to cancel',
  'Sorry about that. You haven’t been charged. We can send your request '
      'again to other assistants.',
  'Send request again · 80 EGP',
  'Back to home',
];

const _ar = [
  'حجزك',
  'ملغي',
  'اضطر بيتر للإلغاء',
  'نأسف لذلك. لم يتم خصم أي مبلغ. يمكننا إرسال طلبك مرة أخرى لمساعدين آخرين.',
  'إرسال الطلب مرة أخرى · ٨٠ ج.م',
  'العودة للرئيسية',
];

Future<void> _open(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  ThemeMode themeMode = ThemeMode.light,
  Size size = const Size(390, 844),
  String route = RouteNames.bookingCancelled,
}) async {
  setScreenSize(tester, size);
  await pumpApp(
    tester,
    locale: locale,
    themeMode: themeMode,
    initialRoute: route,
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

Rect _chip(WidgetTester tester, String label) => tester.getRect(
      find
          .ancestor(of: find.text(label), matching: find.byType(CancelledChip))
          .first,
    );

Color? _fill(WidgetTester tester, Finder f) =>
    (tester.widget<Container>(f).decoration! as BoxDecoration).color;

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
  });

  group('UI', () {
    testWidgets('stacks the two buttons as in Figma', (tester) async {
      await _open(tester);
      final a = _button(tester, _en[4]);
      final b = _button(tester, _en[5]);
      for (final r in [a, b]) {
        expect(r.left, 24);
        expect(r.right, 366);
        expect(r.height, 56);
      }
      expect(a.top, 700);
      expect(b.top, 768);
      expect(b.bottom, 824);
    });

    testWidgets('puts the pill 16 above the circle, both centred', (
      tester,
    ) async {
      await _open(tester);
      final chip = _chip(tester, _en[1]);
      final circle = tester.getRect(_circle);
      expect(chip.height, 32);
      expect(chip.center.dx, closeTo(195, 1));
      expect(circle.size, const Size(96, 96));
      expect(circle.center.dx, 195);
      expect(circle.top - chip.bottom, 16);
      // The pill is 113 wide in English.
      expect(chip.width, closeTo(113, 2));
    });

    testWidgets('title and text sit under the circle, centred', (tester) async {
      await _open(tester);
      final circle = tester.getRect(_circle);
      final title = tester.getRect(find.text(_en[2]));
      final message = tester.getRect(find.text(_en[3]));
      expect(title.top, greaterThan(circle.bottom));
      expect(title.center.dx, closeTo(195, 1));
      expect(message.left, greaterThanOrEqualTo(24));
      expect(message.right, lessThanOrEqualTo(366));
      expect(message.bottom, lessThan(683));
      // Three lines of 28.
      expect(message.height, 84);
    });

    testWidgets('uses the danger and sunken colours in light and dark', (
      tester,
    ) async {
      await _open(tester);
      expect(_fill(tester, _circle), const Color(0xFFFDE8E8));
      await _open(tester, themeMode: ThemeMode.dark);
      expect(_fill(tester, _circle), const Color(0xFF3D1F27));
    });

    testWidgets('button variants follow the design', (tester) async {
      await _open(tester);
      TcButton button(String l) => tester.widget<TcButton>(
            find.ancestor(of: find.text(l), matching: find.byType(TcButton)),
          );
      expect(button(_en[4]).variant, TcButtonVariant.primary);
      expect(button(_en[5]).variant, TcButtonVariant.secondary);
    });
  });

  group('RTL', () {
    testWidgets('Arabic is right to left with the same stack', (tester) async {
      await _open(tester, locale: const Locale('ar'));
      final context = tester.element(find.byType(BookingCancelledView));
      expect(Directionality.of(context), ui.TextDirection.rtl);
      expect(_button(tester, _ar[4]).top, 700);
      expect(_button(tester, _ar[5]).bottom, 824);
      expect(tester.getRect(find.text(_ar[2])).center.dx, closeTo(195, 1));
    });

    testWidgets('the pill puts the cross at its right in Arabic', (
      tester,
    ) async {
      await _open(tester, locale: const Locale('ar'));
      final chip = _chip(tester, _ar[1]);
      final text = tester.getRect(find.text(_ar[1]));
      expect(text.center.dx, lessThan(chip.center.dx));
    });

    testWidgets('the back arrow is at the right in Arabic', (tester) async {
      await _open(tester, locale: const Locale('ar'));
      final back = tester.getRect(find.bySemanticsLabel('رجوع').first);
      expect(back.center.dx, greaterThan(195));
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
      final w = _button(tester, _en[4]).width;
      expect(w, lessThan(834));
      expect(w, lessThanOrEqualTo(TcSizes.contentMaxWidth));
    });

    testWidgets('keeps the buttons on a short screen', (tester) async {
      await _open(tester, size: const Size(390, 520));
      expect(tester.takeException(), isNull);
      expect(_button(tester, _en[5]).bottom, lessThanOrEqualTo(520));
    });

    testWidgets('scrolls instead of overflowing at 1.5x text', (tester) async {
      setScreenSize(tester, const Size(390, 844));
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpApp(
        tester,
        locale: const Locale('en'),
        themeMode: ThemeMode.light,
        initialRoute: RouteNames.bookingCancelled,
      );
      expect(tester.takeException(), isNull);
      expect(find.text(_en[2]), findsOneWidget);
    });
  });

  group('Behaviour and accessibility', () {
    testWidgets('Back leaves the screen', (tester) async {
      await _open(tester, route: RouteNames.notifications);
      tester
          .state<NavigatorState>(find.byType(Navigator).first)
          .pushNamed(RouteNames.bookingCancelled);
      await settle(tester);
      expect(find.byType(BookingCancelledView), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Back').hitTestable().first);
      await settle(tester);
      expect(find.byType(BookingCancelledView), findsNothing);
    });

    testWidgets('Send again opens Your request', (tester) async {
      await _open(tester);
      await tester.tap(find.text(_en[4]));
      await settle(tester);
      expect(find.byType(YourRequestView), findsOneWidget);
      expect(find.byType(BookingCancelledView), findsNothing);
    });

    testWidgets('Back to home opens Home', (tester) async {
      await _open(tester);
      await tester.tap(find.text(_en[5]));
      await settle(tester);
      expect(find.byType(HomeView), findsOneWidget);
      expect(find.byType(BookingCancelledView), findsNothing);
    });

    testWidgets('the title is a header and targets are 48 or more', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _open(tester);
      expect(
        tester.getSemantics(find.text(_en[2])),
        matchesSemantics(
          label: _en[2],
          isHeader: true,
          textDirection: ui.TextDirection.ltr,
        ),
      );
      for (final l in _en.sublist(4)) {
        expect(_button(tester, l).height, greaterThanOrEqualTo(48));
      }
      handle.dispose();
    });
  });
}
