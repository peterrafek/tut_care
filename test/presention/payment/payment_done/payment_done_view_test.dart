import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/core/theme/theme.dart';
import 'package:tut_care/core/widgets/widgets.dart';
import 'package:tut_care/presention/payment/payment_done/views/payment_done_view.dart';

import '../../../helpers/pump_app.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await loadAppFonts();
  });

  Future<void> open(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
    ThemeMode themeMode = ThemeMode.light,
    Size size = const Size(390, 844),
  }) async {
    await setUpServices(tester);
    setScreenSize(tester, size);
    await pumpApp(
      tester,
      locale: locale,
      themeMode: themeMode,
      initialRoute: RouteNames.paymentDone,
    );
  }

  group('PaymentDoneView', () {
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      testWidgets('English $mode', (tester) async {
        await open(tester, themeMode: mode);
        for (final t in [
          'Payment',
          'All done',
          "Thanks! We'll notify you as soon as the payment is confirmed.",
          'Amount',
          '80 EGP',
          'Method',
          '[PAYMENT METHOD]',
          'Date',
          '[DATE, TIME]',
          'Reference',
          '[TRANSACTION ID]',
          'Done',
          'View receipt',
        ]) {
          expect(find.text(t), findsOneWidget, reason: t);
        }
      });

      testWidgets('Arabic $mode in RTL', (tester) async {
        await open(tester, locale: const Locale('ar'), themeMode: mode);
        for (final t in [
          'الدفع',
          'تمام كده',
          'شكرًا! هنبعتلك إشعار أول ما الدفع يتأكد.',
          'المبلغ',
          '٨٠ ج.م',
          'الطريقة',
          '[طريقة الدفع]',
          'التاريخ',
          '[التاريخ والوقت]',
          'رقم العملية',
          '[رقم العملية]',
          'تمام',
          'عرض الإيصال',
        ]) {
          expect(find.text(t), findsOneWidget, reason: t);
        }
        expect(
          Directionality.of(tester.element(find.byType(PaymentDoneView))),
          ui.TextDirection.rtl,
        );
        // Label at the right, value at the left.
        expect(
          tester.getTopRight(find.text('المبلغ')).dx,
          greaterThan(tester.getTopLeft(find.text('٨٠ ج.م')).dx),
        );
      });
    }

    testWidgets('title is a header; each row reads as one line',
        (tester) async {
      await open(tester);
      expect(
        tester
            .getSemantics(find.text('All done'))
            .getSemanticsData()
            .flagsCollection
            .isHeader,
        isTrue,
      );
      expect(
          find.bySemanticsLabel(RegExp('^Amount\\n?80 EGP')), findsOneWidget);
    });

    testWidgets('both buttons are at least 48 high', (tester) async {
      await open(tester);
      for (final l in ['Done', 'View receipt']) {
        final r = tester.getRect(find.ancestor(
          of: find.text(l),
          matching: find.byType(TcButton),
        ));
        expect(r.height, greaterThanOrEqualTo(TcSizes.touchMin), reason: l);
      }
    });

    testWidgets('does not overflow at 200% text', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await open(tester);
      expect(tester.takeException(), isNull);
    });

    testWidgets('content does not stretch on a tablet', (tester) async {
      await open(tester, size: const Size(1024, 1366));
      expect(
        tester.getSize(find.text('Amount').first).width,
        lessThan(TcSizes.contentMaxWidth),
      );
      final card = tester.getRect(find.text('Amount')).left;
      final other = tester.getRect(find.text('Reference')).left;
      expect(card, other);
      expect(tester.takeException(), isNull);
    });
  });
}
