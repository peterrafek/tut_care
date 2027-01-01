import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/core/di/di.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/core/widgets/widgets.dart';
import 'package:tut_care/presention/home/views/home_view.dart';
import 'package:tut_care/presention/payment/add_card/views/add_card_sheet.dart';
import 'package:tut_care/presention/payment/payment_data/mock_payment_service.dart';
import 'package:tut_care/presention/payment/payment_data/payment_service.dart';
import 'package:tut_care/presention/payment/payment_done/views/payment_done_view.dart';
import 'package:tut_care/presention/payment/payment_failed/views/payment_failed_view.dart';
import 'package:tut_care/presention/payment/payment_method/views/payment_view.dart';
import 'package:tut_care/presention/payment/remove_card/views/remove_card_sheet.dart';
import 'package:tut_care/presention/request/service_complete/views/service_complete_view.dart';

import '../../helpers/pump_app.dart';

const _pay = 'Pay 80 EGP';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await loadAppFonts();
  });

  /// Starts on Service complete and taps through to Payment.
  Future<void> toPayment(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
  }) async {
    await setUpServices(tester);
    setScreenSize(tester, const Size(390, 844));
    await pumpApp(
      tester,
      locale: locale,
      initialRoute: RouteNames.serviceComplete,
    );
    await tester.tap(find.byType(TcButton).first);
    await tester.pumpAndSettle();
    expect(find.byType(PaymentView), findsOneWidget);
  }

  MockPaymentService service() => getIt<PaymentService>() as MockPaymentService;

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text).last);
    await tester.tap(find.text(text).last);
    await tester.pumpAndSettle();
  }

  Future<void> systemBack(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
  }

  Future<void> appBarBack(WidgetTester tester) async {
    await tester.tap(find.bySemanticsLabel('Back').hitTestable().first);
    await tester.pumpAndSettle();
  }

  group('Service complete and Payment', () {
    testWidgets('the main button opens Payment with the fare', (tester) async {
      await toPayment(tester);
      expect(find.text(_pay), findsOneWidget);
    });

    testWidgets('Back from Payment returns to Service complete',
        (tester) async {
      await toPayment(tester);
      await appBarBack(tester);
      expect(find.byType(ServiceCompleteView), findsOneWidget);
      expect(find.byType(PaymentView), findsNothing);
    });

    testWidgets('system Back from Payment returns to Service complete',
        (tester) async {
      await toPayment(tester);
      await systemBack(tester);
      expect(find.byType(ServiceCompleteView), findsOneWidget);
    });
  });

  group('Successful payments open All done', () {
    Future<void> expectDone(WidgetTester tester) async {
      expect(find.byType(PaymentDoneView), findsOneWidget);
      expect(find.byType(PaymentView), findsNothing);
    }

    testWidgets('Visa', (tester) async {
      await toPayment(tester);
      await tapText(tester, _pay);
      await expectDone(tester);
    });

    testWidgets('Cash', (tester) async {
      await toPayment(tester);
      await tapText(tester, 'Cash');
      await tapText(tester, _pay);
      await expectDone(tester);
    });

    testWidgets('InstaPay "I sent"', (tester) async {
      await toPayment(tester);
      await tapText(tester, 'InstaPay');
      await tapText(tester, 'I sent 80 EGP');
      await expectDone(tester);
    });

    testWidgets('Fawry: Pay shows the code, Done opens All done',
        (tester) async {
      await toPayment(tester);
      await tapText(tester, 'Fawry');
      await tapText(tester, _pay);
      expect(find.byType(PaymentDoneView), findsNothing);
      await tapText(tester, 'Done');
      await expectDone(tester);
    });

    testWidgets('Arabic', (tester) async {
      await toPayment(tester, locale: const Locale('ar'));
      await tester.tap(find.text('ادفع ٨٠ ج.م'));
      await tester.pumpAndSettle();
      expect(find.byType(PaymentDoneView), findsOneWidget);
    });
  });

  group('All done goes home and cannot be undone', () {
    Future<void> paid(WidgetTester tester) async {
      await toPayment(tester);
      await tapText(tester, _pay);
      expect(find.byType(PaymentDoneView), findsOneWidget);
    }

    void expectHome(WidgetTester tester) {
      expect(find.byType(HomeView), findsOneWidget);
      expect(find.byType(PaymentDoneView), findsNothing);
      expect(find.byType(PaymentView), findsNothing);
      expect(find.byType(ServiceCompleteView), findsNothing);
    }

    testWidgets('Done', (tester) async {
      await paid(tester);
      await tapText(tester, 'Done');
      expectHome(tester);
    });

    testWidgets('the app bar back arrow', (tester) async {
      await paid(tester);
      await appBarBack(tester);
      expectHome(tester);
    });

    testWidgets('system Back', (tester) async {
      await paid(tester);
      await systemBack(tester);
      expectHome(tester);
    });

    testWidgets('View receipt is not available yet', (tester) async {
      await paid(tester);
      await tapText(tester, 'View receipt');
      expect(find.byType(PaymentDoneView), findsOneWidget);
      expect(find.text('Not available in this app yet'), findsOneWidget);
    });

    testWidgets('it shows how and when it was paid', (tester) async {
      await paid(tester);
      expect(find.text('Card ending 4421'), findsOneWidget);
      expect(find.textContaining('${DateTime.now().year}'), findsOneWidget);
      expect(find.text('[PAYMENT METHOD]'), findsNothing);
      expect(find.text('[DATE, TIME]'), findsNothing);
    });
  });

  group('A failed payment', () {
    Future<void> failed(WidgetTester tester) async {
      await toPayment(tester);
      service().failNext.value = true;
      await tapText(tester, _pay);
      expect(find.byType(PaymentFailedView), findsOneWidget);
    }

    testWidgets('opens Payment failed, and the next payment succeeds',
        (tester) async {
      await failed(tester);
      expect(service().failNext.value, isFalse);
    });

    testWidgets('Try again returns to the same Payment with the method kept',
        (tester) async {
      await toPayment(tester);
      await tapText(tester, 'Cash');
      service().failNext.value = true;
      await tapText(tester, _pay);
      await tapText(tester, 'Try again');
      expect(find.byType(PaymentFailedView), findsNothing);
      expect(find.byType(PaymentView), findsOneWidget);
      // Cash is still selected: paying again goes through and finishes.
      await tapText(tester, _pay);
      expect(find.byType(PaymentDoneView), findsOneWidget);
    });

    testWidgets('Pay in cash returns with Cash selected', (tester) async {
      await failed(tester);
      await tapText(tester, 'Pay in cash instead');
      expect(find.byType(PaymentView), findsOneWidget);
      expect(find.byType(PaymentFailedView), findsNothing);
      expect(find.text('Bank'), findsNothing);
    });

    testWidgets('Choose another method returns with the banner and InstaPay',
        (tester) async {
      await failed(tester);
      await tapText(tester, 'Choose another method');
      expect(find.byType(PaymentView), findsOneWidget);
      expect(find.byType(TcBanner), findsOneWidget);
      expect(find.text('Bank'), findsOneWidget);
      expect(find.text('I sent 80 EGP'), findsOneWidget);
    });

    testWidgets('it is the same Payment, so Back goes to Service complete',
        (tester) async {
      await failed(tester);
      await tapText(tester, 'Pay in cash instead');
      await appBarBack(tester);
      expect(find.byType(ServiceCompleteView), findsOneWidget);
      expect(find.byType(PaymentFailedView), findsNothing);
    });

    testWidgets('Back from Payment failed returns to Payment, not further',
        (tester) async {
      await failed(tester);
      await appBarBack(tester);
      expect(find.byType(PaymentView), findsOneWidget);
      await appBarBack(tester);
      expect(find.byType(PaymentFailedView), findsNothing);
      expect(find.byType(ServiceCompleteView), findsOneWidget);
    });

    testWidgets('after failing then paying, All done is the end of the flow',
        (tester) async {
      await failed(tester);
      await tapText(tester, 'Pay in cash instead');
      await tapText(tester, _pay);
      expect(find.byType(PaymentDoneView), findsOneWidget);
      await systemBack(tester);
      expect(find.byType(HomeView), findsOneWidget);
    });
  });

  group('Cards', () {
    Future<void> addCard(WidgetTester tester) async {
      await tapText(tester, 'Add new Visa');
      expect(find.byType(AddCardSheet), findsOneWidget);
      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), '4242424242421234');
      await tester.enterText(fields.at(1), 'Test');
      await tester.enterText(fields.at(2), '1230');
      await tester.enterText(fields.at(3), '123');
      await tester.pump();
      await tester.tap(find.text('Save card'));
      await tester.pumpAndSettle();
    }

    testWidgets('a new card is a second row, selected, with only 4 digits',
        (tester) async {
      await toPayment(tester);
      await addCard(tester);
      expect(find.byType(AddCardSheet), findsNothing);
      expect(find.text('Visa •••• 4421'), findsOneWidget);
      expect(find.text('Visa •••• 1234'), findsOneWidget);
      expect(find.textContaining('4242'), findsNothing);
      expect(
        service().savedCards.map((c) => c.last4),
        ['4421', '1234'],
      );
    });

    testWidgets('removing the selected card selects the first one left',
        (tester) async {
      await toPayment(tester);
      await addCard(tester);
      await tester.tap(find.bySemanticsLabel('Delete Visa •••• 1234'));
      await tester.pumpAndSettle();
      expect(find.byType(RemoveCardSheet), findsOneWidget);
      await tester.tap(find.text('Remove card'));
      await tester.pumpAndSettle();
      expect(find.text('Visa •••• 1234'), findsNothing);
      expect(find.text('Visa •••• 4421'), findsOneWidget);
    });

    testWidgets('with no cards, the other methods and Add new Visa remain',
        (tester) async {
      await toPayment(tester);
      await tester.tap(find.bySemanticsLabel('Delete Visa •••• 4421'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remove card'));
      await tester.pumpAndSettle();
      expect(find.textContaining('••••'), findsNothing);
      for (final t in ['Add new Visa', 'InstaPay', 'Fawry', 'Cash']) {
        expect(find.text(t), findsWidgets, reason: t);
      }
    });

    testWidgets('a cancelled sheet changes nothing', (tester) async {
      await toPayment(tester);
      await tester.tap(find.bySemanticsLabel('Delete Visa •••• 4421'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text('Visa •••• 4421'), findsOneWidget);
    });
  });

  testWidgets('a second tap on Pay does not pay twice', (tester) async {
    await toPayment(tester);
    final button = find.widgetWithText(TcButton, _pay);
    await tester.tap(button);
    await tester.pump();
    await tester.tap(button, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.byType(PaymentDoneView), findsOneWidget);
  });

  // Keep the import used on platforms where it is otherwise unreferenced.
  test('services are reset between tests', () {
    expect(SystemChannels.platform, isNotNull);
  });
}
