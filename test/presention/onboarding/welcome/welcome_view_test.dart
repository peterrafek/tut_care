import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/api/config/config_repository.dart';
import 'package:tut_care/core/cache/shared_preferences_helper.dart';
import 'package:tut_care/core/constans/const_key.dart';
import 'package:tut_care/core/di/di.dart';
import 'package:tut_care/core/global_cubit/global_cubit.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/core/theme/theme.dart';
import 'package:tut_care/core/widgets/widgets.dart';
import 'package:tut_care/presention/onboarding/role/views/role_view.dart';
import 'package:tut_care/presention/onboarding/welcome/views/welcome_view.dart';
import 'package:tut_care/presention/profile/language/views/language_view.dart';

import '../../../helpers/global_fixture.dart';
import '../../../helpers/pump_app.dart';

const _en = [
  'Welcome to Tut Care',
  'Get help from trusted people or use your camera with AI — whenever you need it.',
  'Choose your language',
  'English',
  'العربية',
  'Arabic · right-to-left',
  'More languages',
  'Deutsch, Français, Italiano, Español',
  'Continue',
];

const _ar = [
  'أهلًا بك في توت كير',
  'احصل على مساعدة من أشخاص موثوقين أو استخدم الكاميرا مع الذكاء الاصطناعي — في أي وقت.',
  'اختر لغتك',
  'English',
  'العربية',
  'العربية · من اليمين لليسار',
  'لغات أخرى',
  'Deutsch، Français، Italiano، Español',
  'متابعة',
];

late SharedPreferences _prefs;

Future<void> _open(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  ThemeMode themeMode = ThemeMode.light,
  Size size = const Size(390, 844),
}) async {
  SharedPreferences.setMockInitialValues({});
  _prefs = (await tester.runAsync(SharedPreferences.getInstance))!;
  final cubit = GlobalFixture(SharedPreferencesHelper(_prefs)).cubit
    ..isArLanguage = locale.languageCode == 'ar'
    ..languageSelectedIndex = locale.languageCode == 'ar' ? 1 : 0;
  addTearDown(cubit.close);

  setScreenSize(tester, size);
  await pumpApp(
    tester,
    locale: locale,
    themeMode: themeMode,
    initialRoute: RouteNames.welcome,
    wrap: (child) =>
        BlocProvider<GlobalCubit>.value(value: cubit, child: child),
  );
}

Finder _card(String title) => find.ancestor(
      of: find.text(title),
      matching: find.byType(TcSelectableCard),
    );

bool _selected(WidgetTester tester, String title) =>
    tester.widget<TcSelectableCard>(_card(title)).selected;

Rect _continue(WidgetTester tester, String label) => tester.getRect(
      find.ancestor(of: find.text(label), matching: find.byType(TcButton)),
    );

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

      group('Welcome (${locale.languageCode} ${mode.name})', () {
        testWidgets('shows the copy and nothing else', (tester) async {
          await _open(tester, locale: locale, themeMode: mode);
          for (final t in copy) {
            // "English" and "العربية" appear once each in both languages.
            expect(find.text(t), findsOneWidget, reason: t);
          }
        });

        testWidgets('has the right direction and canvas colour', (
          tester,
        ) async {
          await _open(tester, locale: locale, themeMode: mode);
          expect(
            Directionality.of(tester.element(find.byType(WelcomeView))),
            arabic ? ui.TextDirection.rtl : ui.TextDirection.ltr,
          );
          expect(
            tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
            colors.bgCanvas,
          );
        });

        testWidgets('logo tile is white and 72 square at the start', (
          tester,
        ) async {
          await _open(tester, locale: locale, themeMode: mode);
          final tile = find.byWidgetPredicate(
            (w) =>
                w is Container &&
                w.decoration is BoxDecoration &&
                (w.decoration! as BoxDecoration).color == Colors.white &&
                w.constraints?.maxWidth == 72,
          );
          final r = tester.getRect(tile);
          expect(r.size, const Size(72, 72));
          expect(r.top, 16);
          if (arabic) {
            expect(r.right, 366);
          } else {
            expect(r.left, 24);
          }
        });

        testWidgets('title, text and heading use the theme colours', (
          tester,
        ) async {
          await _open(tester, locale: locale, themeMode: mode);
          expect(
            tester.widget<Text>(find.text(copy[0])).style!.color,
            colors.textPrimary,
          );
          expect(
            tester.widget<Text>(find.text(copy[1])).style!.color,
            colors.textSecondary,
          );
          expect(
            tester.widget<Text>(find.text(copy[2])).style!.color,
            colors.textPrimary,
          );
        });

        testWidgets('the current language is the selected card', (
          tester,
        ) async {
          await _open(tester, locale: locale, themeMode: mode);
          expect(_selected(tester, 'English'), !arabic);
          expect(_selected(tester, 'العربية'), arabic);
        });

        testWidgets('Continue is pinned at the bottom, 56 high', (
          tester,
        ) async {
          await _open(tester, locale: locale, themeMode: mode);
          final r = _continue(tester, copy[8]);
          expect(r.height, 56);
          expect(r.left, 24);
          expect(r.right, 366);
          expect(r.bottom, 824);
        });
      });
    }
  }

  group('UI', () {
    testWidgets('stacks the parts 16 apart', (tester) async {
      await _open(tester);
      final english = tester.getRect(_card('English'));
      final arabic = tester.getRect(_card('العربية'));
      final more = tester.getRect(
        find.ancestor(of: find.text(_en[6]), matching: find.byType(TcListRow)),
      );
      expect(english.left, 24);
      expect(english.right, 366);
      expect(arabic.top - english.bottom, 16);
      expect(more.top - arabic.bottom, 16);
      final title = tester.getRect(find.text(_en[0]));
      expect(title.left, 24);
      expect(
        tester.getRect(find.text(_en[1])).top - title.bottom,
        closeTo(16, 0.01),
      );
    });
  });

  group('Behaviour', () {
    testWidgets('choosing Arabic switches the whole screen to RTL', (
      tester,
    ) async {
      await _open(tester);
      await tester.tap(find.text('العربية'));
      await settle(tester);
      expect(
        Directionality.of(tester.element(find.byType(WelcomeView))),
        ui.TextDirection.rtl,
      );
      expect(find.text(_ar[0]), findsOneWidget);
      expect(_selected(tester, 'العربية'), isTrue);
      expect(_selected(tester, 'English'), isFalse);
      expect(_prefs.getBool(ConstKeys.isArLanguage), isTrue);
    });

    testWidgets('choosing English again switches back', (tester) async {
      await _open(tester, locale: const Locale('ar'));
      await tester.tap(find.text('English'));
      await settle(tester);
      expect(
        Directionality.of(tester.element(find.byType(WelcomeView))),
        ui.TextDirection.ltr,
      );
      expect(find.text(_en[0]), findsOneWidget);
      expect(_selected(tester, 'English'), isTrue);
      expect(_prefs.getBool(ConstKeys.isArLanguage), isFalse);
    });

    testWidgets('tapping the language already selected changes nothing', (
      tester,
    ) async {
      await _open(tester);
      await tester.tap(find.text('English'));
      await settle(tester);
      expect(find.text(_en[0]), findsOneWidget);
      expect(_prefs.getBool(ConstKeys.isArLanguage), isNot(true));
    });

    testWidgets('Continue opens the role screen', (tester) async {
      await _open(tester);
      await tester.tap(find.text(_en[8]));
      await settle(tester);
      expect(find.byType(RoleView), findsOneWidget);
    });

    for (final close in ['Save', 'Back']) {
      testWidgets('More languages opens Language, and $close returns', (
        tester,
      ) async {
        await _open(tester);
        await tester.tap(find.text(_en[6]));
        await settle(tester);
        expect(find.byType(LanguageView), findsOneWidget);
        await tester.tap(
          close == 'Save'
              ? find.textContaining('Save')
              : find.bySemanticsLabel('Back').hitTestable().first,
        );
        await settle(tester);
        expect(find.byType(WelcomeView), findsOneWidget);
        expect(find.byType(LanguageView), findsNothing);
      });
    }

    testWidgets('with only Arabic and English, More languages says so', (
      tester,
    ) async {
      await _open(tester);
      // The real list, before a config has been loaded.
      getIt
        ..unregister<ConfigRepository>()
        ..registerSingleton<ConfigRepository>(
          GlobalFixture(SharedPreferencesHelper(_prefs)).config,
        );
      await tester.tap(find.text(_en[6]));
      await settle(tester);
      expect(find.byType(LanguageView), findsNothing);
      expect(find.text('Not available in this app yet'), findsOneWidget);
    });

    testWidgets('another language selects neither card', (tester) async {
      await _open(tester, locale: const Locale('de'));
      expect(_selected(tester, 'English'), isFalse);
      expect(_selected(tester, 'العربية'), isFalse);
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
      final w = _continue(tester, _en[8]).width;
      expect(w, lessThan(834));
      expect(w, lessThanOrEqualTo(TcSizes.contentMaxWidth));
      expect(tester.getRect(_card('English')).width, lessThanOrEqualTo(600));
    });

    testWidgets('scrolls on a short screen and keeps Continue', (tester) async {
      await _open(tester, size: const Size(390, 520));
      expect(tester.takeException(), isNull);
      final before = _continue(tester, _en[8]);
      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -300),
      );
      await tester.pump();
      expect(_continue(tester, _en[8]), before);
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
    testWidgets('the title and the choose heading are headers', (tester) async {
      final handle = tester.ensureSemantics();
      await _open(tester);
      for (final t in [_en[0], _en[2]]) {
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

    testWidgets('language cards read as radio buttons with a position', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _open(tester);
      final english = tester.getSemantics(_card('English')).getSemanticsData();
      expect(english.label, contains('English'));
      expect(english.hint, contains('1 of 2'));
      expect(english.flagsCollection.isChecked, ui.CheckedState.isTrue);
      final arabic = tester.getSemantics(_card('العربية')).getSemanticsData();
      expect(arabic.hint, contains('2 of 2'));
      expect(arabic.flagsCollection.isChecked, ui.CheckedState.isFalse);
      handle.dispose();
    });

    testWidgets('tap targets are 48 or more', (tester) async {
      await _open(tester);
      expect(_continue(tester, _en[8]).height, greaterThanOrEqualTo(48));
      for (final t in ['English', 'العربية']) {
        expect(tester.getRect(_card(t)).height, greaterThanOrEqualTo(48));
      }
      final more = tester.getRect(
        find.ancestor(of: find.text(_en[6]), matching: find.byType(TcListRow)),
      );
      expect(more.height, greaterThanOrEqualTo(48));
    });
  });
}
