import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/core/theme/theme.dart' show TcSizes;
import 'package:tut_care/core/widgets/widgets.dart';
import 'package:tut_care/presention/payment/payment_method/views/payment_parts.dart';
import 'package:tut_care/presention/payment/payment_failed/views/payment_failed_view.dart';
import 'package:tut_care/presention/payment/payment_method/views/payment_view.dart';
import 'package:tut_care/presention/request/service_complete/views/service_parts.dart'
    show ServiceDetailsCard;

import '../../helpers/pump_app.dart';

const _en = [
  'Payment',
  'Payment failed',
  'Payment didn’t go through',
  'You weren’t charged. Try again, choose another method, or pay in cash.',
  'Amount',
  '80 EGP',
  'Method',
  'Card ending 4421',
  'Try again',
  'Choose another method',
  'Pay in cash instead',
];

const _ar = [
  'الدفع',
  'فشل الدفع',
  'لم تتم عملية الدفع',
  'لم يتم الخصم. حاول مرة أخرى أو اختر طريقة أخرى أو ادفع نقدًا.',
  'المبلغ',
  '٨٠ ج.م',
  'الطريقة',
  'بطاقة تنتهي بـ ٤٤٢١',
  'حاول مرة أخرى',
  'اختر طريقة أخرى',
  'ادفع نقدًا',
];

Future<void> _open(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  ThemeMode themeMode = ThemeMode.light,
  Size size = const Size(390, 844),
  String route = RouteNames.paymentFailed,
}) async {
  await setUpServices(tester);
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

Rect _chip(WidgetTester tester) =>
    tester.getRect(find.byType(TcStatusChip).first);

Color? _fillOf(WidgetTester tester, Finder f) =>
    (tester.widget<Container>(f.first).decoration! as BoxDecoration).color;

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
    testWidgets('stacks the parts as in Figma (English)', (tester) async {
      await _open(tester);
      final chip = _chip(tester);
      final banner = tester.getRect(find.byType(TcBanner));
      final card = tester.getRect(find.byType(ServiceDetailsCard));
      expect(chip.left, 24);
      expect(chip.height, 32);
      expect(banner.left, 24);
      expect(banner.right, 366);
      // 124 high: 14, title 22, 2, three lines of 24, 14.
      expect(banner.height, 124);
      expect(banner.top - chip.bottom, 16);
      expect(card.left, 24);
      expect(card.right, 366);
      expect(card.height, 111);
      expect(card.top - banner.bottom, 16);
    });

    testWidgets('pins three buttons as in Figma', (tester) async {
      await _open(tester);
      final a = _button(tester, _en[8]);
      final b = _button(tester, _en[9]);
      final c = _button(tester, _en[10]);
      for (final r in [a, b, c]) {
        expect(r.left, 24);
        expect(r.right, 366);
        expect(r.height, 56);
      }
      expect(a.top, 632);
      expect(b.top, 700);
      expect(c.top, 768);
      expect(c.bottom, 824);
    });

    testWidgets('button variants follow the design', (tester) async {
      await _open(tester);
      TcButton button(String l) => tester.widget<TcButton>(
            find.ancestor(of: find.text(l), matching: find.byType(TcButton)),
          );
      expect(button(_en[8]).variant, TcButtonVariant.primary);
      expect(button(_en[9]).variant, TcButtonVariant.secondary);
      expect(button(_en[10]).variant, TcButtonVariant.tertiary);
    });

    testWidgets('the banner is the error type with a 4px accent', (
      tester,
    ) async {
      await _open(tester);
      expect(
        tester.widget<TcBanner>(find.byType(TcBanner)).type,
        TcBannerType.error,
      );
      final box = tester.widget<DecoratedBox>(
        find
            .descendant(
              of: find.byType(TcBanner),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      expect(
        (box.decoration as BoxDecoration).color,
        const Color(0xFFFDE8E8),
      );
      final accent = tester.widget<ColoredBox>(
        find
            .descendant(
              of: find.byType(TcBanner),
              matching: find.byType(ColoredBox),
            )
            .last,
      );
      expect(accent.color, const Color(0xFFDC2626));
      expect(tester.getSize(find.byWidget(accent)).width, 4);
    });

    testWidgets('uses the danger colours in light and dark', (tester) async {
      Finder chipBox() => find.descendant(
            of: find.byType(TcStatusChip),
            matching: find.byType(Container),
          );
      await _open(tester);
      expect(_fillOf(tester, chipBox()), const Color(0xFFFDE8E8));
      await _open(tester, themeMode: ThemeMode.dark);
      expect(_fillOf(tester, chipBox()), const Color(0xFF3D1F27));
    });

    testWidgets('the amount is on the right and the method too', (
      tester,
    ) async {
      await _open(tester);
      expect(tester.getRect(find.text(_en[5])).right, closeTo(349, 2));
      expect(tester.getRect(find.text(_en[7])).right, closeTo(349, 2));
      expect(tester.getRect(find.text(_en[4])).left, closeTo(73, 2));
    });
  });

  group('RTL', () {
    testWidgets(
      'Arabic is right to left with the chip and accent at the right',
      (tester) async {
        await _open(tester, locale: const Locale('ar'));
        final context = tester.element(find.byType(PaymentFailedView));
        expect(Directionality.of(context), ui.TextDirection.rtl);
        expect(_chip(tester).right, 366);
        expect(tester.getRect(find.byType(TcBanner)).right, 366);
        // The amount moves to the left, the label to the right.
        expect(tester.getRect(find.text(_ar[5])).left, closeTo(41, 2));
        expect(tester.getRect(find.text(_ar[4])).right, closeTo(317, 2));
        expect(_button(tester, _ar[8]).top, 632);
      },
    );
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
      final w = _button(tester, _en[8]).width;
      expect(w, lessThan(834));
      expect(w, lessThanOrEqualTo(TcSizes.contentMaxWidth));
    });

    testWidgets('keeps the buttons pinned while the content scrolls', (
      tester,
    ) async {
      await _open(tester, size: const Size(390, 520));
      final before = _button(tester, _en[8]);
      await tester.drag(
        // The content; the outer one only scrolls when large text needs it.
        find.byType(SingleChildScrollView).last,
        const Offset(0, -200),
      );
      await tester.pump();
      expect(_button(tester, _en[8]), before);
      expect(tester.takeException(), isNull);
    });

    testWidgets('large text does not overflow', (tester) async {
      setScreenSize(tester, const Size(390, 844));
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpApp(
        tester,
        locale: const Locale('en'),
        themeMode: ThemeMode.light,
        initialRoute: RouteNames.paymentFailed,
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('Behaviour and accessibility', () {
    testWidgets('Back leaves the screen', (tester) async {
      await _open(tester, route: RouteNames.notifications);
      tester
          .state<NavigatorState>(find.byType(Navigator).first)
          .pushNamed(RouteNames.paymentFailed);
      await settle(tester);
      expect(find.byType(PaymentFailedView), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Back').hitTestable().first);
      await settle(tester);
      expect(find.byType(PaymentFailedView), findsNothing);
    });

    for (final (i, method) in [(8, 'Visa •••• 4421'), (10, 'Cash')]) {
      testWidgets('${_en[i]} opens Payment with $method', (tester) async {
        await _open(tester);
        await tester.tap(find.text(_en[i]));
        await settle(tester);
        expect(find.byType(PaymentFailedView), findsNothing);
        final selected = tester
            .widgetList<PaymentMethodTile>(find.byType(PaymentMethodTile))
            .where((tile) => tile.selected);
        expect(selected.map((tile) => tile.title), [method]);
      });
    }

    testWidgets('Choose another method opens Payment', (tester) async {
      await _open(tester);
      await tester.tap(find.text(_en[9]));
      await settle(tester);
      expect(find.byType(PaymentView), findsOneWidget);
    });

    testWidgets('the app bar is a header and the buttons are 48 or more', (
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
      for (final l in _en.sublist(8)) {
        expect(_button(tester, l).height, greaterThanOrEqualTo(48));
      }
      handle.dispose();
    });

    testWidgets('the banner is read as one message', (tester) async {
      final handle = tester.ensureSemantics();
      await _open(tester);
      final node = tester.getSemantics(find.text(_en[2]));
      expect(node.label, contains(_en[2]));
      expect(node.label, contains(_en[3]));
      handle.dispose();
    });
  });
}
