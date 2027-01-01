import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/core/theme/theme.dart';
import 'package:tut_care/core/widgets/widgets.dart';
import 'package:tut_care/presention/payment/add_card/views/add_card_sheet.dart';
import 'package:tut_care/presention/payment/add_card/views_model/card_input_formatters.dart';

import '../../../helpers/pump_app.dart';

TextEditingValue _type(TextInputFormatter f, String old, String now) =>
    f.formatEditUpdate(
      TextEditingValue(text: old),
      TextEditingValue(text: now),
    );

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await loadAppFonts();
  });

  group('input formatters', () {
    test('card number groups digits in fours and stops at 16', () {
      expect(_type(cardNumberFormatter, '', '4242424242424242').text,
          '4242 4242 4242 4242');
      expect(_type(cardNumberFormatter, '', '42424242424242429999').text,
          '4242 4242 4242 4242');
      expect(_type(cardNumberFormatter, '', '42ab42').text, '4242');
    });

    test('expiry becomes MM/YY', () {
      expect(_type(expiryFormatter, '', '1228').text, '12/28');
      expect(_type(expiryFormatter, '', '122899').text, '12/28');
      expect(_type(expiryFormatter, '', '1').text, '1');
    });

    test('deleting the separator removes the digit before it', () {
      expect(_type(expiryFormatter, '12/', '12').text, '1');
    });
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
      initialRoute: RouteNames.payment,
    );
    await tester
        .tap(find.bySemanticsLabel(RegExp('Add new Visa|إضافة فيزا')).first);
    await tester.pumpAndSettle();
  }

  group('AddCardSheet', () {
    testWidgets('opens from Payment with the English copy', (tester) async {
      await open(tester);
      expect(find.byType(AddCardSheet), findsOneWidget);
      for (final t in [
        'Add new Visa',
        'Card number',
        '0000 0000 0000 0000',
        'Name on card',
        'Name as on card',
        'Expiry',
        'MM/YY',
        'CVV',
        '123',
        'Save card',
        'Cancel',
      ]) {
        expect(find.text(t), findsWidgets, reason: t);
      }
    });

    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      testWidgets('Arabic $mode: copy and RTL order', (tester) async {
        await open(tester, locale: const Locale('ar'), themeMode: mode);
        for (final t in [
          'رقم الكارت',
          'الاسم على الكارت',
          'زي ما هو على الكارت',
          'تاريخ الانتهاء',
          'حفظ الكارت',
          'إلغاء',
        ]) {
          expect(find.text(t), findsOneWidget, reason: t);
        }
        // Expiry is at the start (right) and CVV after it (left).
        expect(
          tester.getTopLeft(find.text('تاريخ الانتهاء')).dx,
          greaterThan(tester.getTopLeft(find.text('CVV')).dx),
        );
      });
    }

    testWidgets('typing formats the card number and expiry', (tester) async {
      await open(tester);
      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), '4242424242424242');
      await tester.enterText(fields.at(2), '1228');
      expect(find.text('4242 4242 4242 4242'), findsOneWidget);
      expect(find.text('12/28'), findsOneWidget);
    });

    testWidgets('Cancel closes the sheet', (tester) async {
      await open(tester);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.byType(AddCardSheet), findsNothing);
    });

    testWidgets('fields have labels and buttons are 48+ high', (tester) async {
      await open(tester);
      for (final l in ['Card number', 'Name on card', 'Expiry', 'CVV']) {
        expect(find.bySemanticsLabel(RegExp('^$l')), findsWidgets, reason: l);
      }
      for (final f in [find.text('Save card'), find.text('Cancel')]) {
        final r = tester.getRect(find.ancestor(
          of: f,
          matching: find.byType(TcButton),
        ));
        expect(r.height, greaterThanOrEqualTo(TcSizes.touchMin));
      }
    });

    testWidgets('does not overflow at 200% text', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await open(tester);
      expect(tester.takeException(), isNull);
    });

    testWidgets('is not wider than the content width on a tablet',
        (tester) async {
      await open(tester, size: const Size(1024, 1366));
      expect(
        tester.getSize(find.byType(AddCardSheet)).width,
        lessThanOrEqualTo(TcSizes.contentMaxWidth),
      );
    });
  });
}
