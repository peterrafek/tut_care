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
import 'package:tut_care/presention/auth/your_name/views/your_name_view.dart';

import '../../../helpers/pump_app.dart';

const _en = [
  'Last step',
  'What should we call you?',
  'Assistants see your first name when you book.',
  'Your name',
  'Enter your full name',
  'Go to Home',
  'Skip',
];

const _ar = [
  'الخطوة الأخيرة',
  'بماذا نناديك؟',
  'يرى المساعد اسمك الأول عند الحجز.',
  'اسمك',
  'أدخل اسمك الكامل',
  'إلى الرئيسية',
  'تخطي',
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
    initialRoute: RouteNames.yourName,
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

      group('Your name (${locale.languageCode} ${mode.name})', () {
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
            Directionality.of(tester.element(find.byType(YourNameView))),
            arabic ? ui.TextDirection.rtl : ui.TextDirection.ltr,
          );
          expect(
            tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
            colors.bgCanvas,
          );
        });

        testWidgets('title, text, label and hint use the theme colours', (
          tester,
        ) async {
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
          expect(
            tester.widget<Text>(find.text(copy[4])).style!.color,
            colors.textSecondary,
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
        });

        testWidgets('the parts are 16 apart and the label is above the field', (
          tester,
        ) async {
          await _open(tester, locale: locale, themeMode: mode);
          final title = tester.getRect(find.text(copy[1]));
          final description = tester.getRect(find.text(copy[2]));
          final label = tester.getRect(find.text(copy[3]));
          expect(description.top - title.bottom, closeTo(16, 0.01));
          expect(label.top - description.bottom, closeTo(16, 0.01));
          expect(label.bottom, lessThan(tester.getRect(_field).top));
        });

        testWidgets('two buttons pinned 12 apart, 56 high', (tester) async {
          await _open(tester, locale: locale, themeMode: mode);
          final a = _button(tester, copy[5]);
          final b = _button(tester, copy[6]);
          for (final r in [a, b]) {
            expect(r.left, 24);
            expect(r.right, 366);
            expect(r.height, 56);
          }
          expect(b.top - a.bottom, 12);
          expect(b.bottom, 824);
          TcButton button(String l) => tester.widget<TcButton>(
                find.ancestor(
                    of: find.text(l), matching: find.byType(TcButton)),
              );
          expect(button(copy[5]).variant, TcButtonVariant.primary);
          expect(button(copy[6]).variant, TcButtonVariant.tertiary);
        });
      });
    }
  }

  group('Field', () {
    testWidgets('typing fills the field and uses the name settings', (
      tester,
    ) async {
      await _open(tester);
      expect(find.text(_en[4]), findsOneWidget);
      await tester.enterText(_field, 'Ahmed Hassan');
      await tester.pump();
      expect(find.text('Ahmed Hassan'), findsOneWidget);
      final f = tester.widget<TextField>(_field);
      expect(f.keyboardType, TextInputType.name);
      expect(f.textCapitalization, TextCapitalization.words);
      expect(f.autofillHints, contains(AutofillHints.name));
    });

    testWidgets('accepts an Arabic name', (tester) async {
      await _open(tester, locale: const Locale('ar'));
      await tester.enterText(_field, 'أحمد حسن');
      await tester.pump();
      expect(find.text('أحمد حسن'), findsOneWidget);
    });
  });

  group('Behaviour', () {
    testWidgets('Back does nothing when there is no screen under it', (
      tester,
    ) async {
      // Signing in clears the screens before this one.
      await _open(tester);
      await tester.tap(find.bySemanticsLabel('Back').hitTestable().first);
      await settle(tester);
      expect(find.byType(YourNameView), findsOneWidget);
    });

    testWidgets('Back pops when there is a screen under it', (tester) async {
      setScreenSize(tester, const Size(390, 844));
      await pumpApp(tester, initialRoute: RouteNames.phone);
      tester
          .state<NavigatorState>(find.byType(Navigator).first)
          .pushNamed(RouteNames.yourName);
      await settle(tester);
      await tester.tap(find.bySemanticsLabel('Back').hitTestable().first);
      await settle(tester);
      expect(find.byType(YourNameView), findsNothing);
      expect(find.byType(PhoneView), findsOneWidget);
    });

    testWidgets('the mic types what is said', (tester) async {
      final services = await setUpServices(tester);
      await _open(tester);
      final mic = find.bySemanticsLabel('Start voice input');
      await tester.tap(mic.first);
      await tester.pump();
      expect(services.speech.lastLanguageCode, 'en');
      expect(find.bySemanticsLabel('Stop voice input'), findsWidgets);
      services.speech.hear('Mona Ali');
      await tester.pump();
      expect(tester.widget<TextField>(find.byType(TextField)).controller!.text,
          'Mona Ali');
      services.speech.finish();
      await tester.pump();
      expect(mic, findsWidgets);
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

  group('Keyboard', () {
    testWidgets('with the keyboard up the buttons scroll with the content', (
      tester,
    ) async {
      setScreenSize(tester, const Size(390, 844));
      tester.view.viewInsets = const FakeViewPadding(bottom: 300 * 3);
      addTearDown(tester.view.resetViewInsets);
      await pumpApp(tester, initialRoute: RouteNames.yourName);
      expect(tester.takeException(), isNull);
      // Inside the scroll view, not pinned to the bottom.
      expect(
        find.descendant(
          of: find.byType(SingleChildScrollView),
          matching: find.text(_en[5]),
        ),
        findsOneWidget,
      );
      expect(find.byType(TcStickyActions), findsNothing);
    });

    testWidgets('with the keyboard closed they are pinned', (tester) async {
      await _open(tester);
      expect(find.byType(TcStickyActions), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(SingleChildScrollView),
          matching: find.text(_en[5]),
        ),
        findsNothing,
      );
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
        _button(tester, _en[5]).width,
        lessThanOrEqualTo(TcSizes.contentMaxWidth),
      );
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
    testWidgets('the app bar title and the heading are headers', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _open(tester);
      for (final t in [_en[0], _en[1]]) {
        expect(
          tester.getSemantics(find.text(t)),
          matchesSemantics(
            label: t,
            isHeader: true,
            textDirection: ui.TextDirection.ltr,
          ),
        );
      }
      handle.dispose();
    });

    testWidgets('the field carries its label for screen readers', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _open(tester);
      // The label and the hint are read together.
      expect(find.bySemanticsLabel(RegExp(_en[3])), findsWidgets);
      handle.dispose();
    });

    testWidgets('tap targets are 48 or more', (tester) async {
      await _open(tester);
      expect(tester.getRect(_field).height, greaterThanOrEqualTo(48));
      for (final l in [_en[5], _en[6]]) {
        expect(_button(tester, l).height, greaterThanOrEqualTo(48));
      }
    });
  });
}
