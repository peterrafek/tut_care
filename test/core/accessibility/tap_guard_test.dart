import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/core/accessibility/tap_guard.dart';
import 'package:tut_care/core/constans/const_key.dart';
import 'package:tut_care/core/di/di.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/presention/payment/payment_data/payment_service.dart';
import 'package:tut_care/presention/payment/payment_method/views/payment_view.dart';
import 'package:tut_care/presention/payment/payment_method/views_model/payment_cubit.dart';
import 'package:tut_care/presention/permissions/location_permission/views/location_permission_view.dart';
import 'package:tut_care/presention/request/your_request/views/your_request_view.dart';

import '../../helpers/pump_app.dart';

const _ms = Duration(milliseconds: 1);

/// A second tap in the same place, [gap] ms after the first.
Future<void> _doubleTap(WidgetTester tester, Offset at, int gap) async {
  await tester.tapAt(at);
  await tester.pump(_ms);
  await tester.pump(_ms * gap);
  await tester.tapAt(at);
  await settle(tester);
}

Future<Offset> _requestReady(WidgetTester tester, {required bool first}) async {
  await setUpServices(tester);
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool(ConstKeys.firstRequestSent, !first);
  setScreenSize(tester, const Size(390, 844));
  await pumpApp(
    tester,
    initialRoute: RouteNames.requestPerson,
    tapGuard: true,
  );
  await tester.enterText(find.byType(TextField).first, 'Read my mail');
  await tester.pump();
  FocusManager.instance.primaryFocus?.unfocus();
  await settle(tester);
  return tester.getCenter(find.textContaining('Send request'));
}

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await loadAppFonts();
  });

  group('A double tap presses only the button that was there', () {
    for (final gap in [60, 200, 400]) {
      testWidgets('Send request, $gap ms: the request is not cancelled', (
        tester,
      ) async {
        final send = await _requestReady(tester, first: false);
        await _doubleTap(tester, send, gap);
        expect(find.byType(YourRequestView), findsOneWidget);
      });

      testWidgets('Send request, $gap ms: the location question stays', (
        tester,
      ) async {
        final send = await _requestReady(tester, first: true);
        await _doubleTap(tester, send, gap);
        expect(find.byType(LocationPermissionView), findsOneWidget);
      });
    }

    testWidgets('Continue to payment does not also pay', (tester) async {
      getIt.registerFactory<PaymentCubit>(
        () => PaymentCubit(getIt<PaymentService>()),
      );
      addTearDown(() => getIt.unregister<PaymentCubit>());
      setScreenSize(tester, const Size(390, 844));
      await pumpApp(
        tester,
        initialRoute: RouteNames.serviceComplete,
        tapGuard: true,
      );
      await _doubleTap(
        tester,
        tester.getCenter(find.textContaining('Continue to payment')),
        200,
      );
      expect(find.byType(PaymentView), findsOneWidget);
      expect(find.text('All done'), findsNothing);
    });
  });

  group('The guard', () {
    Future<List<String>> pump(WidgetTester tester) async {
      final taps = <String>[];
      final observer = TapGuardObserver();
      await tester.pumpWidget(
        MaterialApp(
          navigatorObservers: [observer],
          builder: (_, child) => TapGuard(observer: observer, child: child!),
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () {
                    taps.add('first');
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => Scaffold(
                          body: Center(
                            child: TextButton(
                              onPressed: () => taps.add('second'),
                              child: const Text('Next'),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        ),
      );
      return taps;
    }

    testWidgets('the first screen can be tapped at once', (tester) async {
      final taps = await pump(tester);
      await tester.tap(find.text('Open'));
      expect(taps, ['first']);
      await tester.pumpAndSettle();
    });

    testWidgets('touches work again after half a second', (tester) async {
      final taps = await pump(tester);
      await tester.tap(find.text('Open'));
      await tester.pump(_ms);
      await tester.pump(_ms * 400);
      await tester.tap(find.text('Next'), warnIfMissed: false);
      expect(taps, ['first']);
      await tester.pump(_ms * 150);
      await tester.tap(find.text('Next'));
      expect(taps, ['first', 'second']);
      await tester.pumpAndSettle();
    });

    testWidgets('a screen reader is never held up', (tester) async {
      final semantics = tester.ensureSemantics();
      final taps = await pump(tester);
      await tester.tap(find.text('Open'));
      await tester.pump(_ms);
      await tester.pump(_ms * 100);
      tester.semantics.tap(find.semantics.byLabel('Next'));
      await tester.pump();
      expect(taps, ['first', 'second']);
      await tester.pumpAndSettle();
      semantics.dispose();
    });
  });
}
