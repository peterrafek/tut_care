import 'dart:async';
import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart' show FlutterMap;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/core/constans/const_key.dart';
import 'package:tut_care/core/location/location_service.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/core/speech/speech_service.dart';
import 'package:tut_care/core/theme/theme.dart';
import 'package:tut_care/core/widgets/widgets.dart';
import 'package:tut_care/presention/bookings/views/bookings_view.dart';
import 'package:tut_care/presention/home/views/home_view.dart';
import 'package:tut_care/presention/permissions/location_permission/views/location_permission_view.dart';
import 'package:tut_care/presention/request/request_person/views/request_person_cards.dart';
import 'package:tut_care/presention/request/request_person/views/request_person_view.dart';
import 'package:tut_care/presention/request/your_request/views/your_request_view.dart';

import '../../../helpers/pump_app.dart';

const Size _phone = Size(390, 1200);

/// What the client asks for in these tests.
const String _request = 'Walk me to the bank';

Finder get _descriptionField => find.descendant(
      of: find.byType(RequestDescriptionCard),
      matching: find.byType(TextField),
    );

Finder get _addressField => find.descendant(
      of: find.byType(TcTextField),
      matching: find.byType(TextField),
    );

String _text(WidgetTester tester, Finder field) =>
    tester.widget<TextField>(field).controller!.text;

Future<TestHarness> _open(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  ThemeMode themeMode = ThemeMode.light,
  Size size = _phone,
  Map<String, Object> storedValues = const {},
  String description = _request,
}) async {
  setScreenSize(tester, size);
  final harness = await setUpServices(tester, storedValues: storedValues);
  await pumpApp(tester, locale: locale, themeMode: themeMode);
  tester.widget<TextField>(_descriptionField).controller!.text = description;
  await tester.pump();
  return harness;
}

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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await loadAppFonts();
  });

  group('Back', () {
    for (final (language, back) in [('en', 'Back'), ('ar', 'رجوع')]) {
      for (final from in [null, RouteNames.home, RouteNames.bookings]) {
        testWidgets('$back goes Home, opened ${from ?? 'on its own'}', (
          tester,
        ) async {
          setScreenSize(tester, _phone);
          await setUpServices(tester);
          await pumpApp(
            tester,
            locale: Locale(language),
            initialRoute: from ?? RouteNames.requestPerson,
          );
          if (from != null) {
            tester
                .state<NavigatorState>(find.byType(Navigator).first)
                .pushNamed(RouteNames.requestPerson);
            await settle(tester);
          }
          await tester.tap(find.bySemanticsLabel(back).hitTestable().first);
          await settle(tester);
          expect(find.byType(HomeView), findsOneWidget);
          expect(find.byType(RequestPersonView), findsNothing);
          expect(find.byType(BookingsView), findsNothing);
        });
      }
    }
  });

  group('UI', () {
    testWidgets('renders every card and control', (tester) async {
      await _open(tester);

      expect(find.byType(RequestPersonView), findsOneWidget);
      expect(find.text('Request a person'), findsOneWidget);
      expect(find.text('What do you need help with?'), findsOneWidget);
      expect(find.byType(RequestDescriptionCard), findsOneWidget);
      expect(find.byType(RequestWhereCard), findsOneWidget);
      expect(find.byType(RequestPriceCard), findsOneWidget);
      expect(find.byType(FlutterMap), findsOneWidget);
      expect(find.byType(TcStickyActions), findsOneWidget);

      expect(find.text('Speak'), findsOneWidget);
      expect(find.text('Where'), findsOneWidget);
      expect(find.text('My location'), findsOneWidget);
      expect(find.text('Change location'), findsOneWidget);
      expect(find.text('Say or type an address'), findsOneWidget);
      expect(find.text('Use my current location'), findsOneWidget);
      expect(find.text('Your offer · pay cash after'), findsOneWidget);
      expect(find.text('Send request · 80 EGP'), findsOneWidget);
      // The map's overlay cards are widgets.
      expect(find.text('DROPOFF'), findsOneWidget);
      expect(find.text('PICKUP'), findsOneWidget);
      expect(find.text('Options'), findsNWidgets(2));
      expect(tester.takeException(), isNull);
    });

    testWidgets('starts at 80 EGP', (tester) async {
      await _open(tester);
      expect(find.text('80 EGP'), findsOneWidget);
    });

    testWidgets('starts empty, with the design\'s request as an example', (
      tester,
    ) async {
      final h = await _open(tester, description: '');
      expect(_text(tester, _descriptionField), isEmpty);
      expect(
        tester.widget<TextField>(_descriptionField).decoration!.hintText,
        'Help me buy medicine at the pharmacy and read the labels.',
      );
      TcButton send() => tester.widget<TcButton>(
            find.widgetWithText(TcButton, 'Send request · 80 EGP'),
          );
      // Nothing to send yet; spaces are nothing either.
      expect(send().onPressed, isNull);
      await tester.enterText(_descriptionField, '  ');
      await tester.pump();
      expect(send().onPressed, isNull);
      await tester.enterText(_descriptionField, _request);
      await tester.pump();
      expect(send().onPressed, isNotNull);
      expect(h.store.isFirstRequest, isTrue);
    });

    testWidgets('Arabic renders right-to-left with Arabic copy and digits', (
      tester,
    ) async {
      await _open(tester, locale: const Locale('ar'));

      final context = tester.element(find.byType(RequestPersonView));
      expect(Directionality.of(context), ui.TextDirection.rtl);
      expect(find.text('اطلب شخصًا'), findsOneWidget);
      expect(find.text('بماذا تحتاج المساعدة؟'), findsOneWidget);
      expect(find.text('تحدّث'), findsOneWidget);
      expect(find.text('أين'), findsOneWidget);
      expect(find.text('موقعي'), findsOneWidget);
      expect(find.text('تغيير الموقع'), findsOneWidget);
      expect(find.text('قل أو اكتب عنوانًا'), findsOneWidget);
      expect(find.text('استخدم موقعي الحالي'), findsOneWidget);
      expect(find.text('٨٠ ج.م'), findsOneWidget);
      expect(find.text('إرسال الطلب · ٨٠ ج.م'), findsOneWidget);
      expect(
        tester.widget<TextField>(_descriptionField).decoration!.hintText,
        'ساعدني أشتري دواء من الصيدلية وأقرأ العلب.',
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('English is left-to-right', (tester) async {
      await _open(tester);
      final context = tester.element(find.byType(RequestPersonView));
      expect(Directionality.of(context), ui.TextDirection.ltr);
    });

    testWidgets('Arabic mirrors the offer buttons', (tester) async {
      await _open(tester, locale: const Locale('ar'));
      final minus = tester.getCenter(find.bySemanticsLabel('تقليل العرض'));
      final plus = tester.getCenter(find.bySemanticsLabel('زيادة العرض'));
      // In RTL the first control (−) sits on the right.
      expect(minus.dx, greaterThan(plus.dx));
    });

    for (final theme in ThemeMode.values.where((m) => m != ThemeMode.system)) {
      for (final locale in const [Locale('en'), Locale('ar')]) {
        testWidgets('${locale.languageCode} / ${theme.name} uses its theme', (
          tester,
        ) async {
          await _open(tester, locale: locale, themeMode: theme);

          final colors =
              theme == ThemeMode.dark ? TcColors.dark : TcColors.light;
          final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
          expect(scaffold.backgroundColor, colors.bgCanvas);
          final context = tester.element(find.byType(RequestPersonView));
          expect(
            Theme.of(context).brightness,
            theme == ThemeMode.dark ? Brightness.dark : Brightness.light,
          );
          expect(tester.takeException(), isNull);
        });
      }
    }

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
          // Scrolling reveals the lower cards without errors too.
          await tester.drag(
            find.byType(SingleChildScrollView),
            const Offset(0, -600),
          );
          await settle(tester);
          expect(tester.takeException(), isNull);
        });
      }
    }

    testWidgets('no overflow with large text', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _open(tester, size: const Size(390, 844));
      expect(tester.takeException(), isNull);
    });
  });

  group('Price', () {
    Finder plus() => find.bySemanticsLabel('Increase offer');
    Finder minus() => find.bySemanticsLabel('Decrease offer');

    semanticsWidgets('(+) adds exactly 1 EGP per tap', (tester) async {
      await _open(tester);

      await tester.tap(plus());
      await settle(tester);
      expect(find.text('81 EGP'), findsOneWidget);
      expect(find.text('Send request · 81 EGP'), findsOneWidget);
    });

    semanticsWidgets('(−) subtracts exactly 1 EGP per tap', (tester) async {
      await _open(tester);

      await tester.tap(minus());
      await settle(tester);
      expect(find.text('79 EGP'), findsOneWidget);
      expect(find.text('Send request · 79 EGP'), findsOneWidget);
    });

    semanticsWidgets('several taps add up', (tester) async {
      await _open(tester);

      for (var i = 0; i < 5; i++) {
        await tester.tap(plus());
        await tester.pump();
      }
      expect(find.text('85 EGP'), findsOneWidget);
      for (var i = 0; i < 3; i++) {
        await tester.tap(minus());
        await tester.pump();
      }
      expect(find.text('82 EGP'), findsOneWidget);
    });

    semanticsWidgets('never goes below 0', (tester) async {
      await _open(tester);

      for (var i = 0; i < 80; i++) {
        await tester.tap(minus());
        await tester.pump();
      }
      expect(find.text('0 EGP'), findsOneWidget);

      // Further taps do nothing, and the button says it is disabled.
      await tester.tap(minus(), warnIfMissed: false);
      await tester.pump();
      expect(find.text('0 EGP'), findsOneWidget);
      expect(find.textContaining('-'), findsNothing);
      expect(
        tester.getSemantics(minus()),
        isSemantics(
          label: 'Decrease offer',
          isButton: true,
          hasEnabledState: true,
          isEnabled: false,
        ),
      );

      // (+) still works from 0.
      await tester.tap(plus());
      await tester.pump();
      expect(find.text('1 EGP'), findsOneWidget);
    });

    semanticsWidgets('Arabic shows Arabic digits and the Arabic currency', (
      tester,
    ) async {
      await _open(tester, locale: const Locale('ar'));

      await tester.tap(find.bySemanticsLabel('زيادة العرض'));
      await tester.pump();
      expect(find.text('٨١ ج.م'), findsOneWidget);
      expect(find.text('إرسال الطلب · ٨١ ج.م'), findsOneWidget);

      for (var i = 0; i < 2; i++) {
        await tester.tap(find.bySemanticsLabel('تقليل العرض'));
        await tester.pump();
      }
      expect(find.text('٧٩ ج.م'), findsOneWidget);
    });
  });

  group('Speech recognition', () {
    testWidgets('Speak starts listening in the app language', (tester) async {
      final h = await _open(tester);

      await tester.tap(find.text('Speak'));
      await settle(tester);

      expect(h.speech.prepareCalls, 1);
      expect(h.speech.startCalls, 1);
      expect(h.speech.lastLanguageCode, 'en');
      expect(find.text('Listening…'), findsOneWidget);
      expect(find.text('Speak'), findsNothing);
    });

    testWidgets('Arabic listens in Arabic', (tester) async {
      final h = await _open(tester, locale: const Locale('ar'));

      await tester.tap(find.text('تحدّث'));
      await settle(tester);

      expect(h.speech.lastLanguageCode, 'ar');
      expect(find.text('جارٍ الاستماع…'), findsOneWidget);
    });

    testWidgets('recognised words appear in the request and can be edited', (
      tester,
    ) async {
      final h = await _open(tester);
      await tester.enterText(_descriptionField, '');

      await tester.tap(find.text('Speak'));
      await settle(tester);
      h.speech.hear('buy');
      await tester.pump();
      expect(_text(tester, _descriptionField), 'buy');
      h.speech.hear('buy bread', isFinal: true);
      await tester.pump();
      expect(_text(tester, _descriptionField), 'buy bread');

      h.speech.finish();
      await settle(tester);
      expect(find.text('Speak'), findsOneWidget);

      // The text stays editable.
      await tester.enterText(_descriptionField, 'buy bread and milk');
      expect(_text(tester, _descriptionField), 'buy bread and milk');
    });

    testWidgets('speech is added after the existing text', (tester) async {
      final h = await _open(tester);
      await tester.enterText(_descriptionField, 'I need help');

      await tester.tap(find.text('Speak'));
      await settle(tester);
      h.speech.hear('crossing the street', isFinal: true);
      await tester.pump();

      expect(
        _text(tester, _descriptionField),
        'I need help crossing the street',
      );
    });

    testWidgets('Arabic speech fills the Arabic request', (tester) async {
      final h = await _open(tester, locale: const Locale('ar'));
      await tester.enterText(_descriptionField, '');

      await tester.tap(find.text('تحدّث'));
      await settle(tester);
      h.speech.hear('أحتاج مساعدة', isFinal: true);
      await tester.pump();

      expect(_text(tester, _descriptionField), 'أحتاج مساعدة');
    });

    testWidgets('tapping Speak again stops listening', (tester) async {
      final h = await _open(tester);

      await tester.tap(find.text('Speak'));
      await settle(tester);
      await tester.tap(find.text('Listening…'));
      await settle(tester);

      expect(h.speech.stopCalls, 1);
      expect(find.text('Speak'), findsOneWidget);
    });

    semanticsWidgets('the address mic fills the address field', (tester) async {
      final h = await _open(tester);

      await tester.tap(find.bySemanticsLabel('Start voice input'));
      await settle(tester);
      expect(h.speech.startCalls, 1);
      expect(find.text('Listening…'), findsOneWidget);
      // Only the address is being listened to.
      expect(find.text('Speak'), findsOneWidget);

      h.speech.hear('12 Tahrir Street', isFinal: true);
      await tester.pump();
      expect(_text(tester, _addressField), '12 Tahrir Street');
      // The request text is untouched.
      expect(_text(tester, _descriptionField), _request);

      await tester.enterText(_addressField, '12 Tahrir Street, Cairo');
      expect(_text(tester, _addressField), '12 Tahrir Street, Cairo');
    });

    semanticsWidgets('switching field stops the first and starts the second', (
      tester,
    ) async {
      final h = await _open(tester);

      await tester.tap(find.text('Speak'));
      await settle(tester);
      await tester.tap(find.bySemanticsLabel('Start voice input'));
      await settle(tester);

      expect(h.speech.stopCalls, 1);
      expect(h.speech.startCalls, 2);
      expect(find.text('Speak'), findsOneWidget);
      expect(find.text('Listening…'), findsOneWidget);
    });

    testWidgets('a refused microphone permission is explained', (tester) async {
      final h = await _open(tester);
      h.speech.prepareResult = SpeechFailure.permissionDenied;

      await tester.tap(find.text('Speak'));
      await settle(tester);

      expect(h.speech.startCalls, 0);
      expect(
        find.text('Allow microphone access to use voice input.'),
        findsOneWidget,
      );
      expect(find.text('Settings'), findsOneWidget);
      expect(find.text('Speak'), findsOneWidget);

      await tester.tap(find.text('Settings'));
      await tester.pump();
      expect(h.location.openAppSettingsCalls, 1);
    });

    testWidgets('unavailable speech is explained', (tester) async {
      final h = await _open(tester);
      h.speech.prepareResult = SpeechFailure.unavailable;

      await tester.tap(find.text('Speak'));
      await settle(tester);

      expect(
        find.text("Voice input isn't available on this device."),
        findsOneWidget,
      );
      expect(find.text('Speak'), findsOneWidget);
    });

    testWidgets('a language the device lacks is explained', (tester) async {
      final h = await _open(tester, locale: const Locale('ar'));
      h.speech.startResult = SpeechFailure.languageUnavailable;

      await tester.tap(find.text('تحدّث'));
      await settle(tester);

      expect(
        find.text('الإدخال الصوتي غير متاح بهذه اللغة على هذا الجهاز.'),
        findsOneWidget,
      );
      expect(find.text('تحدّث'), findsOneWidget);
    });

    testWidgets('a recognition error stops listening and says so', (
      tester,
    ) async {
      final h = await _open(tester);

      await tester.tap(find.text('Speak'));
      await settle(tester);
      h.speech.fail(SpeechFailure.error);
      await settle(tester);

      expect(
        find.text('Voice input stopped working. Please try again.'),
        findsOneWidget,
      );
      expect(find.text('Speak'), findsOneWidget);
    });

    testWidgets('silence with nothing heard says it did not catch that', (
      tester,
    ) async {
      final h = await _open(tester);

      await tester.tap(find.text('Speak'));
      await settle(tester);
      h.speech.fail(SpeechFailure.noMatch);
      await settle(tester);

      expect(
        find.text("I didn't catch that. Please try again."),
        findsOneWidget,
      );
    });

    testWidgets('silence after speech is not an error', (tester) async {
      final h = await _open(tester);

      await tester.tap(find.text('Speak'));
      await settle(tester);
      h.speech.hear('buy bread');
      h.speech.fail(SpeechFailure.noMatch);
      await settle(tester);

      expect(find.byType(SnackBar), findsNothing);
      expect(find.text('Speak'), findsOneWidget);
    });
  });

  group('Current location', () {
    testWidgets('looks up the location in the app language', (tester) async {
      final h = await _open(tester);

      await tester.tap(find.text('Use my current location'));
      await settle(tester);

      expect(h.location.currentLocationCalls, 1);
      expect(h.location.lastLanguageCode, 'en');
    });

    testWidgets('shows progress while it looks and ignores extra taps', (
      tester,
    ) async {
      final h = await _open(tester);
      h.location.pending = Completer<LocationResult>();

      await tester.tap(find.text('Use my current location'));
      await settle(tester);
      expect(find.text('Finding your location…'), findsOneWidget);

      await tester.tap(
        find.text('Finding your location…'),
        warnIfMissed: false,
      );
      await tester.pump();
      expect(h.location.currentLocationCalls, 1);

      h.location.pending!.complete(h.location.result);
      await settle(tester);
      expect(find.text('Use my current location'), findsOneWidget);
    });

    testWidgets('fills the address and the area', (tester) async {
      await _open(tester);

      await tester.tap(find.text('Use my current location'));
      await settle(tester);

      expect(_text(tester, _addressField), 'Tahrir Square, Downtown, Cairo');
      expect(find.text('My location · Downtown, Cairo'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the address stays editable', (tester) async {
      await _open(tester);
      await tester.tap(find.text('Use my current location'));
      await settle(tester);

      await tester.enterText(_addressField, 'Tahrir Square, entrance 2');
      expect(_text(tester, _addressField), 'Tahrir Square, entrance 2');
    });

    testWidgets('Arabic asks for the address in Arabic', (tester) async {
      final h = await _open(tester, locale: const Locale('ar'));
      h.location.result = const LocationSuccess(
        ResolvedLocation(
          latitude: 30.0444,
          longitude: 31.2357,
          address: 'ميدان التحرير، وسط البلد، القاهرة',
          area: 'وسط البلد، القاهرة',
        ),
      );

      await tester.tap(find.text('استخدم موقعي الحالي'));
      await settle(tester);

      expect(h.location.lastLanguageCode, 'ar');
      expect(_text(tester, _addressField), 'ميدان التحرير، وسط البلد، القاهرة');
      expect(find.text('موقعي · وسط البلد، القاهرة'), findsOneWidget);
    });

    final failures = <LocationFailure, String>{
      LocationFailure.permissionDenied:
          'Allow location access to use your current location.',
      LocationFailure.permissionDeniedForever:
          'Location access is turned off. Turn it on in Settings.',
      LocationFailure.serviceDisabled:
          'Turn on location services to use your current location.',
      LocationFailure.addressNotFound:
          "Couldn't find an address for your location. Please type it instead.",
      LocationFailure.error: "Couldn't get your location. Please try again.",
    };
    for (final entry in failures.entries) {
      testWidgets('${entry.key.name} is explained and leaves the address', (
        tester,
      ) async {
        final h = await _open(tester);
        h.location.result = LocationFailed(entry.key);

        await tester.tap(find.text('Use my current location'));
        await settle(tester);

        expect(find.text(entry.value), findsOneWidget);
        expect(_text(tester, _addressField), isEmpty);
        expect(find.text('Use my current location'), findsOneWidget);
        expect(find.text('My location'), findsOneWidget);
      });
    }

    testWidgets('a permanently refused permission offers the app settings', (
      tester,
    ) async {
      final h = await _open(tester);
      h.location.result = const LocationFailed(
        LocationFailure.permissionDeniedForever,
      );

      await tester.tap(find.text('Use my current location'));
      await settle(tester);
      await tester.tap(find.text('Settings'));
      await tester.pump();

      expect(h.location.openAppSettingsCalls, 1);
      expect(h.location.openLocationSettingsCalls, 0);
    });

    testWidgets('switched-off GPS offers the location settings', (
      tester,
    ) async {
      final h = await _open(tester);
      h.location.result = const LocationFailed(LocationFailure.serviceDisabled);

      await tester.tap(find.text('Use my current location'));
      await settle(tester);
      await tester.tap(find.text('Settings'));
      await tester.pump();

      expect(h.location.openLocationSettingsCalls, 1);
      expect(h.location.openAppSettingsCalls, 0);
    });
  });

  group('Navigation', () {
    testWidgets('the first request goes C20 → C08', (tester) async {
      final h = await _open(tester);
      expect(h.store.isFirstRequest, isTrue);

      await tester.tap(find.text('Send request · 80 EGP'));
      await settle(tester);

      expect(find.byType(LocationPermissionView), findsOneWidget);
      expect(find.byType(YourRequestView), findsNothing);
      expect(h.preferences.getBool(ConstKeys.firstRequestSent), isTrue);
    });

    testWidgets('later requests go straight C20 → C23', (tester) async {
      await _open(tester, storedValues: {ConstKeys.firstRequestSent: true});

      await tester.tap(find.text('Send request · 80 EGP'));
      await settle(tester);

      expect(find.byType(YourRequestView), findsOneWidget);
      expect(find.byType(LocationPermissionView), findsNothing);
    });

    testWidgets('the second request in a session skips C08', (tester) async {
      await _open(tester);

      await tester.tap(find.text('Send request · 80 EGP'));
      await settle(tester);
      expect(find.byType(LocationPermissionView), findsOneWidget);

      Navigator.of(tester.element(find.byType(LocationPermissionView))).pop();
      await settle(tester);
      await tester.tap(find.text('Send request · 80 EGP'));
      await settle(tester);

      expect(find.byType(YourRequestView), findsOneWidget);
      expect(find.byType(LocationPermissionView), findsNothing);
    });

    semanticsWidgets('the sent price is the one shown on the button', (
      tester,
    ) async {
      await _open(tester);

      await tester.tap(find.bySemanticsLabel('Increase offer'));
      await tester.pump();
      expect(find.text('Send request · 81 EGP'), findsOneWidget);
    });

    testWidgets('C08 asks for the real permission, then opens C23', (
      tester,
    ) async {
      final h = await _open(tester);

      await tester.tap(find.text('Send request · 80 EGP'));
      await settle(tester);
      await tester.tap(find.text('Allow while using the app'));
      await settle(tester);

      expect(h.location.requestPermissionCalls, 1);
      expect(find.byType(YourRequestView), findsOneWidget);
    });

    testWidgets('C08 continues to C23 even if the permission is refused', (
      tester,
    ) async {
      final h = await _open(tester);
      h.location.permissionResult = LocationPermissionResult.deniedForever;

      await tester.tap(find.text('Send request · 80 EGP'));
      await settle(tester);
      await tester.tap(find.text('Allow while using the app'));
      await settle(tester);

      expect(find.byType(YourRequestView), findsOneWidget);
    });

    testWidgets('first request is remembered after a restart', (tester) async {
      var h = await _open(tester);
      await tester.tap(find.text('Send request · 80 EGP'));
      await settle(tester);
      expect(h.preferences.getBool(ConstKeys.firstRequestSent), isTrue);

      // "Restart": a new process reads what was saved.
      SharedPreferences.setMockInitialValues({
        ConstKeys.firstRequestSent: true,
      });
      await tester.pumpWidget(const SizedBox());
      h = await _open(tester, storedValues: {ConstKeys.firstRequestSent: true});
      expect(h.store.isFirstRequest, isFalse);

      await tester.tap(find.text('Send request · 80 EGP'));
      await settle(tester);
      expect(find.byType(YourRequestView), findsOneWidget);
    });
  });

  group('Accessibility', () {
    semanticsWidgets('important controls have meaningful labels', (
      tester,
    ) async {
      await _open(tester);

      for (final label in const [
        'Speak',
        'Start voice input',
        'Use my current location',
        'Increase offer',
        'Decrease offer',
        'Send request · 80 EGP',
        'Back',
      ]) {
        expect(
          tester.getSemantics(find.bySemanticsLabel(label)),
          isSemantics(label: label, isButton: true),
          reason: label,
        );
      }
    });

    semanticsWidgets('the heading is a header and names the request box', (
      tester,
    ) async {
      await _open(tester);

      expect(
        tester.getSemantics(
          find.bySemanticsLabel('What do you need help with?').first,
        ),
        isSemantics(label: 'What do you need help with?', isHeader: true),
      );
    });

    semanticsWidgets('screen readers read the price with its caption', (
      tester,
    ) async {
      await _open(tester);

      expect(
        tester.getSemantics(
          find.bySemanticsLabel('Your offer · pay cash after'),
        ),
        isSemantics(
          label: 'Your offer · pay cash after',
          value: '80 EGP',
          isLiveRegion: true,
        ),
      );

      await tester.tap(find.bySemanticsLabel('Increase offer'));
      await tester.pump();
      expect(
        tester.getSemantics(
          find.bySemanticsLabel('Your offer · pay cash after'),
        ),
        isSemantics(value: '81 EGP'),
      );
    });

    semanticsWidgets('Arabic labels are Arabic', (tester) async {
      await _open(tester, locale: const Locale('ar'));

      for (final label in const [
        'تحدّث',
        'استخدم موقعي الحالي',
        'زيادة العرض',
        'تقليل العرض',
        'إرسال الطلب · ٨٠ ج.م',
      ]) {
        expect(
          tester.getSemantics(find.bySemanticsLabel(label)),
          isSemantics(label: label, isButton: true),
          reason: label,
        );
      }
      expect(
        tester.getSemantics(
          find.bySemanticsLabel('عرضك · الدفع نقدًا بعد الخدمة'),
        ),
        isSemantics(value: '٨٠ ج.م'),
      );
    });

    semanticsWidgets('listening is announced', (tester) async {
      await _open(tester);

      await tester.tap(find.bySemanticsLabel('Speak'));
      await settle(tester);

      expect(
        tester.getSemantics(find.bySemanticsLabel('Listening…')),
        isSemantics(label: 'Listening…', isLiveRegion: true),
      );
    });

    semanticsWidgets(
      'the address mic says "Stop voice input" while listening',
      (tester) async {
        await _open(tester);

        await tester.tap(find.bySemanticsLabel('Start voice input'));
        await settle(tester);

        expect(find.bySemanticsLabel('Stop voice input'), findsOneWidget);
      },
    );

    semanticsWidgets('tap targets are at least 48 × 48', (tester) async {
      await _open(tester);

      for (final label in const [
        'Speak',
        'Start voice input',
        'Use my current location',
        'Increase offer',
        'Decrease offer',
        'Send request · 80 EGP',
      ]) {
        final size = tester.getSize(find.bySemanticsLabel(label));
        expect(size.width, greaterThanOrEqualTo(48), reason: label);
        expect(size.height, greaterThanOrEqualTo(48), reason: label);
      }
    });
  });
}
