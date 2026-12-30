import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/core/constans/app_icons.dart';
import 'package:tut_care/core/l10n/app_language.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/core/theme/theme.dart';
import 'package:tut_care/core/widgets/widgets.dart';
import 'package:tut_care/presention/profile/language/views/language_view.dart';
import 'package:tut_care/presention/profile/views/profile_view.dart';

import '../../helpers/pump_app.dart';

const _names = [
  'العربية',
  'English',
  'Deutsch',
  'Français',
  'Italiano',
  'Español',
];

/// Title, Arabic subtitle and Save in each language.
const _copy = {
  'en': ['Language', 'Arabic · right-to-left', 'Save'],
  'ar': ['اللغة', 'العربية · من اليمين لليسار', 'حفظ'],
  'de': ['Sprache', 'Arabisch · von rechts nach links', 'Speichern'],
  'fr': ['Langue', 'Arabe · de droite à gauche', 'Enregistrer'],
  'it': ['Lingua', 'Arabo · da destra a sinistra', 'Salva'],
  'es': ['Idioma', 'Árabe · de derecha a izquierda', 'Guardar'],
};

Future<void> _open(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  ThemeMode themeMode = ThemeMode.light,
  Size size = const Size(390, 844),
  String route = RouteNames.language,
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

/// The card of the language named [name] (the Arabic name also appears in
/// the Arabic subtitle, so the card is found by its title text).
Finder _card(String name) => find.ancestor(
      of: find.text(name).first,
      matching: find.byType(TcSelectableCard),
    );

bool _selected(WidgetTester tester, String name) =>
    tester.widget<TcSelectableCard>(_card(name)).selected;

Locale _appLocale(WidgetTester tester) =>
    tester.element(find.byType(Scaffold).last).locale;

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await loadAppFonts();
  });

  testWidgets('lists only the languages it is given (EN and AR for now)', (
    tester,
  ) async {
    await setUpServices(tester);
    setScreenSize(tester, const Size(390, 844));
    // Built the way the app builds it from the live /config answer, which
    // lists six languages.
    await pumpApp(
      tester,
      home: LanguageView(
        languages: AppLanguage.offered(
          const ['en', 'ar', 'es', 'fr', 'it', 'de'],
        ),
      ),
    );
    expect(find.byType(TcSelectableCard), findsNWidgets(2));
    expect(find.text('English'), findsOneWidget);
    expect(find.text('العربية'), findsWidgets);
    expect(find.text('Deutsch'), findsNothing);
    expect(find.text('Español'), findsNothing);
  });

  // The design's four variants.
  for (final locale in const [Locale('en'), Locale('ar')]) {
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      final arabic = locale.languageCode == 'ar';
      final dark = mode == ThemeMode.dark;
      final copy = _copy[locale.languageCode]!;
      final variant = '${arabic ? 'AR' : 'EN'} ${dark ? 'dark' : 'light'}';

      group(variant, () {
        testWidgets('shows the design copy and six cards', (tester) async {
          await _open(tester, locale: locale, themeMode: mode);
          expect(find.text(copy[0]), findsOneWidget);
          expect(find.text(copy[1]), findsOneWidget);
          expect(find.text(copy[2]), findsOneWidget);
          expect(find.byType(TcSelectableCard), findsNWidgets(6));
          for (final name in _names) {
            expect(_card(name), findsOneWidget, reason: name);
          }
          expect(tester.takeException(), isNull);
        });

        testWidgets('direction and canvas', (tester) async {
          await _open(tester, locale: locale, themeMode: mode);
          final ctx = tester.element(find.byType(TcAppBar));
          expect(
            Directionality.of(ctx),
            arabic ? ui.TextDirection.rtl : ui.TextDirection.ltr,
          );
          expect(
            tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
            ctx.tcColors.bgCanvas,
          );
        });

        testWidgets('the current language is selected', (tester) async {
          await _open(tester, locale: locale, themeMode: mode);
          for (final name in _names) {
            expect(
              _selected(tester, name),
              name == (arabic ? 'العربية' : 'English'),
              reason: name,
            );
          }
        });

        testWidgets('globe tiles at the start, radios at the end', (
          tester,
        ) async {
          await _open(tester, locale: locale, themeMode: mode);
          for (final name in _names) {
            expect(
              tester.widget<TcSelectableCard>(_card(name)).icon,
              AppIcons.globe,
            );
          }
          final card = tester.getRect(_card('Deutsch'));
          final title = tester.getRect(find.text('Deutsch'));
          expect(
            arabic
                ? card.right - title.right > card.width / 4
                : title.left - card.left > card.width / 4,
            isTrue,
          );
        });
      });
    }
  }

  group('Geometry (English, 390 × 844)', () {
    testWidgets('cards 99 / 102 high, 16 apart; Save pinned', (tester) async {
      await _open(tester);
      final bar = tester.getRect(find.byType(TcAppBar));
      expect(bar.top, 3);
      final arabic = tester.getRect(_card('العربية'));
      final english = tester.getRect(_card('English'));
      final german = tester.getRect(_card('Deutsch'));
      expect(arabic.top - bar.bottom, 16);
      expect(arabic.height, 99);
      expect(english.height, 102);
      expect(german.height, 99);
      expect(english.top - arabic.bottom, 16);
      expect(german.top - english.bottom, 16);
      final save = tester.getRect(
        find.ancestor(of: find.text('Save'), matching: find.byType(TextButton)),
      );
      expect(save.height, 56);
      expect(save.bottom, 844 - 20);
    });
  });

  group('Behaviour', () {
    for (final language in AppLanguage.values) {
      testWidgets('choosing ${language.code} switches the whole app', (
        tester,
      ) async {
        final start = language == AppLanguage.english
            ? const Locale('ar')
            : const Locale('en');
        await _open(tester, locale: start);
        final name = _names[AppLanguage.values.indexOf(language)];
        await tester.ensureVisible(_card(name));
        await tester.pump();
        await tester.tap(_card(name));
        await settle(tester);
        expect(_appLocale(tester), language.locale);
        expect(_selected(tester, name), isTrue);
        final copy = _copy[language.code]!;
        expect(find.text(copy[0]), findsOneWidget); // title
        expect(find.text(copy[2]), findsOneWidget); // Save
        expect(
          Directionality.of(tester.element(find.byType(TcAppBar))),
          language.isRtl ? ui.TextDirection.rtl : ui.TextDirection.ltr,
        );
      });
    }

    testWidgets('Profile → Language shows the current language', (
      tester,
    ) async {
      await _open(tester, route: RouteNames.profile);
      expect(find.text('English'), findsOneWidget); // Language row value
      await tester.tap(find.text('Language'));
      await settle(tester);
      expect(find.byType(LanguageView), findsOneWidget);
    });

    testWidgets('choosing Deutsch, then Save, shows Profile in German', (
      tester,
    ) async {
      await _open(tester, route: RouteNames.profile);
      await tester.tap(find.text('Language'));
      await settle(tester);
      await tester.tap(_card('Deutsch'));
      await settle(tester);
      await tester.tap(find.text('Speichern'));
      await settle(tester);
      expect(find.byType(LanguageView), findsNothing);
      expect(find.byType(ProfileView), findsOneWidget);
      // Profile is now German, and names German as the language.
      expect(find.text('Sprache'), findsOneWidget);
      expect(find.text('Deutsch'), findsOneWidget);
      expect(find.text('Profil bearbeiten'), findsOneWidget);
    });

    testWidgets('Back returns to Profile, keeping the choice', (tester) async {
      await _open(tester, route: RouteNames.profile);
      await tester.tap(find.text('Language'));
      await settle(tester);
      await tester.tap(_card('العربية'));
      await settle(tester);
      await tester.tap(find.byType(IconButton).first);
      await settle(tester);
      expect(find.byType(ProfileView), findsOneWidget);
      expect(_appLocale(tester), const Locale('ar'));
      expect(
        Directionality.of(tester.element(find.byType(ProfileView))),
        ui.TextDirection.rtl,
      );
    });

    testWidgets('tapping the current language changes nothing', (tester) async {
      await _open(tester);
      await tester.tap(_card('English'));
      await settle(tester);
      expect(_appLocale(tester), const Locale('en'));
      expect(find.byType(LanguageView), findsOneWidget);
    });
  });

  group('Layout', () {
    for (final w in [320.0, 390.0, 834.0]) {
      testWidgets('no overflow at $w wide in every language', (tester) async {
        for (final language in AppLanguage.values) {
          await _open(tester, locale: language.locale, size: Size(w, 844));
          expect(tester.takeException(), isNull, reason: language.code);
        }
      });
    }

    testWidgets('scrolls to Español above the pinned Save', (tester) async {
      await _open(tester, size: const Size(320, 568));
      await tester.ensureVisible(_card('Español'));
      await tester.pump();
      final save = tester.getRect(find.byType(TcStickyActions));
      expect(
        tester.getRect(_card('Español')).bottom,
        lessThanOrEqualTo(save.top),
      );
    });

    testWidgets('does not stretch on a tablet', (tester) async {
      await _open(tester, size: const Size(834, 1194));
      expect(
        tester.getSize(_card('English')).width,
        lessThanOrEqualTo(TcSizes.contentMaxWidth),
      );
    });

    for (final scale in [1.5, 2.0]) {
      testWidgets('text at $scale× fits', (tester) async {
        await setUpServices(tester);
        setScreenSize(tester, const Size(390, 844));
        for (final language in AppLanguage.values) {
          await pumpApp(
            tester,
            locale: language.locale,
            initialRoute: RouteNames.language,
            wrap: (child) => Builder(
              builder: (context) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: TextScaler.linear(scale)),
                child: child,
              ),
            ),
          );
          expect(tester.takeException(), isNull, reason: language.code);
        }
      });
    }
  });

  group('Accessibility', () {
    testWidgets('tap targets are at least 48 × 48 and labelled', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _open(tester);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('cards are radio buttons with state and position', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _open(tester);
      for (final (i, name) in _names.indexed) {
        final data = tester.getSemantics(_card(name)).getSemanticsData();
        expect(data.label, contains(name), reason: name);
        expect(
          data.flagsCollection.isChecked,
          name == 'English' ? ui.CheckedState.isTrue : ui.CheckedState.isFalse,
          reason: name,
        );
        expect(data.flagsCollection.isInMutuallyExclusiveGroup, isTrue);
        expect(data.hint, '${i + 1} of 6');
      }
      handle.dispose();
    });

    testWidgets('each name is tagged with its own language', (tester) async {
      final handle = tester.ensureSemantics();
      await _open(tester);
      for (final (i, name) in _names.indexed) {
        final data = tester.getSemantics(_card(name)).getSemanticsData();
        final locales = [
          for (final a in data.attributedLabel.attributes)
            if (a is LocaleStringAttribute) a.locale,
        ];
        expect(locales, contains(AppLanguage.values[i].locale), reason: name);
      }
      handle.dispose();
    });

    testWidgets('the title is a header', (tester) async {
      final handle = tester.ensureSemantics();
      await _open(tester);
      expect(
        tester.getSemantics(find.text('Language')),
        matchesSemantics(isHeader: true, label: 'Language'),
      );
      handle.dispose();
    });
  });
}
