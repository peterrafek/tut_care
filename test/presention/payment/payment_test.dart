import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/core/di/di.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/core/theme/theme.dart';
import 'package:tut_care/core/widgets/widgets.dart';
import 'package:tut_care/presention/payment/payment_data/mock_payment_service.dart';
import 'package:tut_care/presention/payment/payment_data/payment_models.dart';
import 'package:tut_care/presention/payment/payment_data/payment_service.dart';
import 'package:tut_care/presention/payment/payment_method/views/payment_view.dart';
import 'package:tut_care/presention/payment/payment_method/views_model/payment_cubit.dart';
import 'package:tut_care/presention/payment/payment_method/views_model/payment_intent.dart';
import 'package:tut_care/presention/payment/payment_method/views_model/payment_method.dart';
import 'package:tut_care/presention/payment/payment_method/views_model/payment_state.dart';

import '../../helpers/pump_app.dart';

/// Counts payments and holds each one open until it is released.
class _GatedService extends MockPaymentService {
  _GatedService() : super(latency: Duration.zero);

  int payments = 0;

  @override
  Future<PaymentResult> pay(PaymentRequest request) async {
    payments++;
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return super.pay(request);
  }
}

PaymentCubit _cubit([PaymentService? service]) => PaymentCubit(
      service ?? MockPaymentService(latency: Duration.zero),
    );

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await loadAppFonts();
  });

  group('PaymentCubit: selection', () {
    test('starts with the saved card selected and the fare from the service',
        () {
      final state = _cubit().state;
      expect(state.selected, PaymentMethod.visa);
      expect(state.selectedCard?.last4, '4421');
      expect(state.amount, const PaymentAmount(80));
      expect(state.cards.length, 1);
    });

    test('an amount passed on is used instead of the service fare', () async {
      final cubit = _cubit();
      await cubit.doIntent(
        intent: StartPaymentIntent(amount: const PaymentAmount(120)),
      );
      expect(cubit.state.amount, const PaymentAmount(120));
    });

    test('selecting a method replaces the selection', () async {
      final cubit = _cubit();
      await cubit.doIntent(
        intent: SelectPaymentMethodIntent(method: PaymentMethod.cash),
      );
      expect(cubit.state.selected, PaymentMethod.cash);
      expect(cubit.state.selectedCardId, isNull);
      await cubit.doIntent(
        intent: SelectPaymentMethodIntent(method: PaymentMethod.visa),
      );
      expect(cubit.state.selected, PaymentMethod.visa);
      expect(cubit.state.selectedCard?.last4, '4421');
    });

    test('failure entry shows the banner and selects InstaPay', () async {
      final cubit = _cubit();
      await cubit.doIntent(intent: PaymentFailedEntryIntent());
      expect(cubit.state.failureShown, isTrue);
      expect(cubit.state.selected, PaymentMethod.instaPay);
    });

    test('the banner stays when another method is chosen', () async {
      final cubit = _cubit();
      await cubit.doIntent(
        intent: StartPaymentIntent(afterFailure: true),
      );
      await cubit.doIntent(
        intent: SelectPaymentMethodIntent(method: PaymentMethod.cash),
      );
      expect(cubit.state.failureShown, isTrue);
      expect(cubit.state.selected, PaymentMethod.cash);
    });
  });

  group('PaymentCubit: paying', () {
    test('Pay with Fawry first opens the code, then pays', () async {
      final cubit = _cubit();
      await cubit.doIntent(
        intent: SelectPaymentMethodIntent(method: PaymentMethod.fawry),
      );
      await cubit.doIntent(intent: PayIntent());
      expect(cubit.state.fawryCodeShown, isTrue);
      expect(cubit.state.outcome, isNull);
      await cubit.doIntent(intent: PayIntent());
      expect(cubit.state.outcome, PaymentOutcome.success);
    });

    test('choosing another method closes the Fawry code', () async {
      final cubit = _cubit();
      await cubit.doIntent(
        intent: SelectPaymentMethodIntent(method: PaymentMethod.fawry),
      );
      await cubit.doIntent(intent: PayIntent());
      await cubit.doIntent(
        intent: SelectPaymentMethodIntent(method: PaymentMethod.cash),
      );
      expect(cubit.state.fawryCodeShown, isFalse);
    });

    test('every other method pays straight away', () async {
      for (final method in [
        PaymentMethod.visa,
        PaymentMethod.instaPay,
        PaymentMethod.cash,
      ]) {
        final cubit = _cubit();
        await cubit.doIntent(
          intent: SelectPaymentMethodIntent(method: method),
        );
        await cubit.doIntent(intent: PayIntent());
        expect(cubit.state.outcome, PaymentOutcome.success, reason: '$method');
        expect(cubit.state.processing, isFalse);
      }
    });

    test('a second tap while paying does not pay twice', () async {
      final service = _GatedService();
      final cubit = _cubit(service);
      final first = cubit.doIntent(intent: PayIntent());
      expect(cubit.state.processing, isTrue);
      await cubit.doIntent(intent: PayIntent());
      await cubit.doIntent(intent: PayIntent());
      await first;
      expect(service.payments, 1);
      expect(cubit.state.processing, isFalse);
    });

    test('the debug switch makes the next payment fail, once', () async {
      final service = MockPaymentService(latency: Duration.zero);
      final cubit = _cubit(service);
      service.failNext.value = true;
      await cubit.doIntent(intent: PayIntent());
      expect(cubit.state.outcome, PaymentOutcome.failure);
      expect(service.failNext.value, isFalse);
      await cubit.doIntent(intent: OutcomeHandledIntent());
      expect(cubit.state.outcome, isNull);
      await cubit.doIntent(intent: PayIntent());
      expect(cubit.state.outcome, PaymentOutcome.success);
    });

    test('the selection is kept after a failed payment', () async {
      final service = MockPaymentService(latency: Duration.zero);
      final cubit = _cubit(service);
      await cubit.doIntent(
        intent: SelectPaymentMethodIntent(method: PaymentMethod.cash),
      );
      service.failNext.value = true;
      await cubit.doIntent(intent: PayIntent());
      expect(cubit.state.selected, PaymentMethod.cash);
    });
  });

  group('PaymentCubit: cards', () {
    test(
        'an added card is a second row and selected; only its last four '
        'digits are kept', () async {
      final service = MockPaymentService(latency: Duration.zero);
      final cubit = _cubit(service);
      await cubit.doIntent(intent: AddCardIntent(last4: '1234'));
      expect(cubit.state.cards.map((c) => c.last4), ['4421', '1234']);
      expect(cubit.state.selected, PaymentMethod.visa);
      expect(cubit.state.selectedCard?.last4, '1234');
      expect(service.savedCards.last.last4, '1234');
    });

    test('removing the selected card selects the first one left', () async {
      final cubit = _cubit();
      await cubit.doIntent(intent: AddCardIntent(last4: '1234'));
      await cubit.doIntent(
        intent: RemoveCardIntent(cardId: cubit.state.selectedCardId!),
      );
      expect(cubit.state.cards.map((c) => c.last4), ['4421']);
      expect(cubit.state.selectedCard?.last4, '4421');
    });

    test('removing a card that is not selected keeps the selection', () async {
      final cubit = _cubit();
      await cubit.doIntent(intent: AddCardIntent(last4: '1234'));
      final first = cubit.state.cards.first.id;
      await cubit.doIntent(intent: RemoveCardIntent(cardId: first));
      expect(cubit.state.selectedCard?.last4, '1234');
    });

    test('with no cards left the first other method is selected', () async {
      final cubit = _cubit();
      await cubit.doIntent(
        intent: RemoveCardIntent(cardId: cubit.state.cards.first.id),
      );
      expect(cubit.state.cards, isEmpty);
      expect(cubit.state.selected, PaymentMethod.instaPay);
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
  }

  group('PaymentView', () {
    testWidgets('shows the English copy', (tester) async {
      await open(tester);
      for (final t in [
        'Payment',
        'Total to pay',
        'Trip fare',
        'Online payment',
        'Visa •••• 4421',
        'Debit or credit card',
        'Add new Visa',
        'InstaPay',
        'Pay from your bank account',
        'Fawry',
        'Pay with a Fawry code',
        'Cash',
        'Pay the driver directly',
        'Pay 80 EGP',
        'Secured by Paymob',
      ]) {
        expect(find.textContaining(t), findsWidgets, reason: t);
      }
    });

    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      testWidgets('shows the Arabic copy in RTL ($mode)', (tester) async {
        await open(tester, locale: const Locale('ar'), themeMode: mode);
        expect(find.text('فيزا •••• ٤٤٢١'), findsOneWidget);
        expect(find.text('الدفع أونلاين'), findsOneWidget);
        expect(find.text('ادفع ٨٠ ج.م'), findsOneWidget);
        expect(
          Directionality.of(tester.element(find.byType(PaymentView))),
          ui.TextDirection.rtl,
        );
      });
    }

    testWidgets('tapping a method selects it', (tester) async {
      await open(tester);
      await tester.tap(find.text('Cash').last);
      await tester.pump();
      final cash = tester
          .getSemantics(
            find.bySemanticsLabel(RegExp('Cash, Pay the driver directly')),
          )
          .getSemanticsData();
      expect(cash.flagsCollection.isChecked, ui.CheckedState.isTrue);
      final visa = tester
          .getSemantics(find.bySemanticsLabel(RegExp('^Visa')))
          .getSemanticsData();
      expect(visa.flagsCollection.isChecked, ui.CheckedState.isFalse);
    });

    testWidgets('every tappable is at least 48 high', (tester) async {
      await open(tester);
      for (final label in [
        RegExp('Visa'),
        RegExp('InstaPay'),
        RegExp('Fawry'),
        RegExp('Cash, Pay'),
        RegExp('^Delete Visa'),
        'Add new Visa',
      ]) {
        final r = tester.getRect(find.bySemanticsLabel(label).first);
        expect(r.height, greaterThanOrEqualTo(TcSizes.touchMin),
            reason: '$label');
      }
    });

    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      testWidgets('on a tablet the content keeps its width ($mode)',
          (tester) async {
        await open(tester, themeMode: mode, size: const Size(1024, 1366));
        expect(tester.getSize(find.byType(PaymentView)).width,
            greaterThan(TcSizes.contentMaxWidth));
        expect(tester.getSize(find.text('Total to pay').first).width,
            lessThan(TcSizes.contentMaxWidth));
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('does not overflow at 200% text', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await open(tester);
      expect(tester.takeException(), isNull);
    });
  });

  group('Fawry and InstaPay panels', () {
    Future<void> payWithFawry(WidgetTester tester) async {
      await open(tester);
      await tester.tap(find.text('Fawry').first);
      await tester.pump();
      await tester.tap(find.byType(TcButton));
      await tester.pumpAndSettle();
    }

    testWidgets('Pay with Fawry shows the code and Done', (tester) async {
      await payWithFawry(tester);
      for (final t in [
        'Payment code',
        '[FAWRY CODE]',
        'Amount',
        '80 EGP',
        'Done',
      ]) {
        expect(find.text(t), findsOneWidget, reason: t);
      }
      expect(find.text('Pay 80 EGP'), findsNothing);
    });

    testWidgets('copy buttons copy the value and are 48 square',
        (tester) async {
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map)['text'] as String;
          }
          return null;
        },
      );
      addTearDown(() => tester.binding.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null));
      await payWithFawry(tester);
      final button = find.bySemanticsLabel('Amount, 80 EGP');
      final r = tester.getRect(button);
      expect(r.width, greaterThanOrEqualTo(TcSizes.touchMin));
      expect(r.height, greaterThanOrEqualTo(TcSizes.touchMin));
      await tester.tap(button);
      expect(copied, '80 EGP');
    });

    testWidgets('selecting InstaPay opens its details and "I sent"',
        (tester) async {
      await open(tester);
      expect(find.text('Bank'), findsNothing);
      await tester.tap(find.text('InstaPay'));
      await tester.pumpAndSettle();
      for (final t in [
        'Bank',
        '[BANK NAME]',
        'Account name',
        'Account number',
        'InstaPay address',
        '[NAME]@instapay',
        'I sent 80 EGP',
      ]) {
        expect(find.text(t), findsWidgets, reason: t);
      }
      await tester.ensureVisible(find.text('Cash').last);
      await tester.tap(find.text('Cash').last);
      await tester.pumpAndSettle();
      expect(find.text('Bank'), findsNothing);
      expect(find.text('Pay 80 EGP'), findsOneWidget);
    });

    testWidgets('panels do not overflow at 200% text', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await open(tester);
      await tester.tap(find.text('InstaPay'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets(
      'the debug switch is there in debug builds and turns the next '
      'payment into a failure', (tester) async {
    await open(tester);
    await tester.ensureVisible(find.byType(TcSwitch));
    await tester.tap(find.byType(TcSwitch));
    await tester.pump();
    expect(
      (getIt<PaymentService>() as MockPaymentService).failNext.value,
      isTrue,
    );
  });
}
