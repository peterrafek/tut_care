import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/core/speech/speech_service.dart';
import 'package:tut_care/core/theme/theme.dart';
import 'package:tut_care/core/widgets/widgets.dart';
import 'package:tut_care/presention/auth/phone/views/phone_view.dart';

import '../../../helpers/pump_app.dart';

const _en = [
  'Sign in or create account',
  'Enter your mobile number',
  'We’ll text you a 6-digit code.',
  'Mobile number',
  'Send code',
  'Use email instead',
];

const _ar = [
  'تسجيل الدخول أو إنشاء حساب',
  'أدخل رقم الموبايل',
  'سنرسل إليك رمزًا من ٦ أرقام.',
  'رقم الموبايل',
  'إرسال الرمز',
  'استخدم البريد الإلكتروني',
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
    initialRoute: RouteNames.phone,
  );
}

Rect _button(WidgetTester tester, String label) => tester.getRect(
      find.ancestor(of: find.text(label), matching: find.byType(TcButton)),
    );

Finder get _field => find.byType(TextField);

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await loadAppFonts();
  });

  // The same checks in all four variants of the design.
  for (final locale in const [Locale('en'), Locale('ar')]) {
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      final arabic = locale.languageCode == 'ar';
      final copy = arabic ? _ar : _en;
      final colors = mode == ThemeMode.light ? TcColors.light : TcColors.dark;

      group('Phone (${locale.languageCode} ${mode.name})', () {
        testWidgets('shows the copy and nothing else', (tester) async {
          await _open(tester, locale: locale, themeMode: mode);
          for (final t in copy) {
            expect(find.text(t), findsOneWidget, reason: t);
          }
        });

        testWidgets('has the right direction and canvas colour', (
          tester,
        ) async {
          await _open(tester, locale: locale, themeMode: mode);
          expect(
            Directionality.of(tester.element(find.byType(PhoneView))),
            arabic ? ui.TextDirection.rtl : ui.TextDirection.ltr,
          );
          expect(
            tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
            colors.bgCanvas,
          );
        });

        testWidgets('title and text use the theme colours', (tester) async {
          await _open(tester, locale: locale, themeMode: mode);
          expect(
            tester.widget<Text>(find.text(copy[1])).style!.color,
            colors.textPrimary,
          );
          expect(
            tester.widget<Text>(find.text(copy[2])).style!.color,
            colors.textSecondary,
          );
          expect(
            tester.widget<Text>(find.text(copy[3])).style!.color,
            colors.textPrimary,
          );
        });

        testWidgets('field is 82 high, edge to edge, with the mic at the end', (
          tester,
        ) async {
          await _open(tester, locale: locale, themeMode: mode);
          final f = tester.getRect(_field);
          expect(f.left, 24);
          expect(f.right, 366);
          expect(f.height, 82);
          final mic = tester.getRect(
            find
                .bySemanticsLabel(
                  arabic ? 'ابدأ الإدخال الصوتي' : 'Start voice input',
                )
                .first,
          );
          if (arabic) {
            expect(mic.center.dx, lessThan(195));
          } else {
            expect(mic.center.dx, greaterThan(195));
          }
          expect(mic.shortestSide, greaterThanOrEqualTo(44));
        });

        testWidgets('the label is above the field and the title 16 above it', (
          tester,
        ) async {
          await _open(tester, locale: locale, themeMode: mode);
          final title = tester.getRect(find.text(copy[1]));
          final description = tester.getRect(find.text(copy[2]));
          final label = tester.getRect(find.text(copy[3]));
          final f = tester.getRect(_field);
          expect(description.top - title.bottom, closeTo(16, 0.01));
          expect(label.top - description.bottom, closeTo(16, 0.01));
          expect(label.bottom, lessThan(f.top));
        });

        testWidgets('two buttons pinned 12 apart, 56 high', (tester) async {
          await _open(tester, locale: locale, themeMode: mode);
          final a = _button(tester, copy[4]);
          final b = _button(tester, copy[5]);
          for (final r in [a, b]) {
            expect(r.left, 24);
            expect(r.right, 366);
            expect(r.height, 56);
          }
          expect(b.top - a.bottom, 12);
          expect(b.bottom, 824);
        });

        testWidgets('the second button is a text button, the first filled', (
          tester,
        ) async {
          await _open(tester, locale: locale, themeMode: mode);
          TcButton button(String l) => tester.widget<TcButton>(
                find.ancestor(
                    of: find.text(l), matching: find.byType(TcButton)),
              );
          expect(button(copy[4]).variant, TcButtonVariant.primary);
          expect(button(copy[5]).variant, TcButtonVariant.tertiary);
        });
      });
    }
  }

  group('Behaviour', () {
    testWidgets('typing fills the field and uses the phone keyboard', (
      tester,
    ) async {
      await _open(tester);
      await tester.enterText(_field, '01012345678');
      await tester.pump();
      expect(find.text('01012345678'), findsOneWidget);
      expect(
        tester.widget<TextField>(_field).keyboardType,
        TextInputType.phone,
      );
      expect(
        tester.widget<TextField>(_field).autofillHints,
        contains(AutofillHints.telephoneNumber),
      );
    });

    testWidgets('the field keeps the digits in Arabic too', (tester) async {
      await _open(tester, locale: const Locale('ar'));
      await tester.enterText(_field, '01012345678');
      await tester.pump();
      expect(find.text('01012345678'), findsOneWidget);
    });

    testWidgets('Back leaves the screen', (tester) async {
      setScreenSize(tester, const Size(390, 844));
      await pumpApp(tester, initialRoute: RouteNames.notifications);
      tester
          .state<NavigatorState>(find.byType(Navigator).first)
          .pushNamed(RouteNames.phone);
      await settle(tester);
      expect(find.byType(PhoneView), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Back').hitTestable().first);
      await settle(tester);
      expect(find.byType(PhoneView), findsNothing);
    });

    testWidgets('Use email says it is not available yet', (tester) async {
      await _open(tester);
      await tester.tap(find.text(_en[5]));
      await settle(tester);
      expect(find.byType(PhoneView), findsOneWidget);
      expect(find.text('Not available in this app yet'), findsOneWidget);
    });

    testWidgets('the mic types what is said', (tester) async {
      final services = await setUpServices(tester);
      await _open(tester);
      final mic = find.bySemanticsLabel('Start voice input');
      await tester.tap(mic.first);
      await tester.pump();
      expect(services.speech.lastLanguageCode, 'en');
      expect(find.bySemanticsLabel('Stop voice input'), findsWidgets);
      services.speech.hear('my number is 010 1234');
      await tester.pump();
      expect(tester.widget<TextField>(_field).controller!.text, '0101234');
      services.speech.finish();
      await tester.pump();
      expect(mic, findsWidgets);
    });

    testWidgets('words without a number are not typed', (tester) async {
      final services = await setUpServices(tester);
      await _open(tester);
      await tester.tap(find.bySemanticsLabel('Start voice input').first);
      await tester.pump();
      services.speech.hear('hello');
      services.speech.finish();
      await settle(tester);
      expect(tester.widget<TextField>(_field).controller!.text, isEmpty);
      expect(find.byType(SnackBar), findsOneWidget);
    });

    testWidgets('a refused microphone is explained, with Settings', (
      tester,
    ) async {
      final services = await setUpServices(tester);
      services.speech.prepareResult = SpeechFailure.permissionDenied;
      await _open(tester);
      await tester.tap(find.bySemanticsLabel('Start voice input').first);
      await settle(tester);
      expect(services.speech.startCalls, 0);
      await tester.tap(find.byType(SnackBarAction));
      expect(services.speech.openSettingsCalls, 1);
    });

    testWidgets('closing the screen stops listening', (tester) async {
      final services = await setUpServices(tester);
      await _open(tester);
      await tester.tap(find.bySemanticsLabel('Start voice input').first);
      await tester.pump();
      await tester.pumpWidget(const SizedBox.shrink());
      expect(services.speech.cancelCalls, 1);
      services.speech.hear('late');
      expect(tester.takeException(), isNull);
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
      expect(
        tester.getRect(_field).width,
        lessThanOrEqualTo(TcSizes.contentMaxWidth),
      );
      expect(
        _button(tester, _en[4]).width,
        lessThanOrEqualTo(TcSizes.contentMaxWidth),
      );
    });

    testWidgets('keeps the buttons while the keyboard is up', (tester) async {
      setScreenSize(tester, const Size(390, 844));
      tester.view.viewInsets = const FakeViewPadding(bottom: 300 * 3);
      addTearDown(tester.view.resetViewInsets);
      await pumpApp(tester, initialRoute: RouteNames.phone);
      expect(tester.takeException(), isNull);
      expect(find.text(_en[4]), findsOneWidget);
    });

    testWidgets('large text does not overflow', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _open(tester);
      expect(tester.takeException(), isNull);
      await _open(tester, locale: const Locale('ar'));
      expect(tester.takeException(), isNull);
    });
  });

  group('Accessibility', () {
    testWidgets('the app bar title is a header', (tester) async {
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
      handle.dispose();
    });

    testWidgets('the heading is a header and the field carries the label', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _open(tester);
      expect(
        tester.getSemantics(find.text(_en[1])),
        matchesSemantics(
          label: _en[1],
          isHeader: true,
          textDirection: ui.TextDirection.ltr,
        ),
      );
      expect(find.bySemanticsLabel(_en[3]), findsWidgets);
      handle.dispose();
    });

    testWidgets('tap targets are 48 or more', (tester) async {
      await _open(tester);
      expect(tester.getRect(_field).height, greaterThanOrEqualTo(48));
      for (final l in [_en[4], _en[5]]) {
        expect(_button(tester, l).height, greaterThanOrEqualTo(48));
      }
    });
  });
}
