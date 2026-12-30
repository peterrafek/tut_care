import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/core/accessibility/app_preferences.dart';
import 'package:tut_care/core/accessibility/app_preferences_cubit.dart';
import 'package:tut_care/core/cache/shared_preferences_helper.dart';
import 'package:tut_care/core/constans/app_icons.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/core/theme/theme.dart';
import 'package:tut_care/core/widgets/widgets.dart';
import 'package:tut_care/presention/profile/appearance/views/appearance_view.dart';
import 'package:tut_care/presention/profile/views/profile_view.dart';

import '../../helpers/pump_app.dart';

const _en = [
  'Appearance',
  'Same as phone',
  'Switches with your system setting',
  'Light',
  'Dark',
  'Easier on the eyes in low light',
];

const _ar = [
  'المظهر',
  'مثل الهاتف',
  'يتغير مع إعدادات النظام',
  'فاتح',
  'داكن',
  'أريح للعين في الإضاءة الضعيفة',
];

/// Card titles in order: Same as phone, Light, Dark.
const _cards = [1, 3, 4];

class _App {
  _App(this.cubit, this.prefs);
  final AppPreferencesCubit cubit;
  final SharedPreferences prefs;
}

/// Opens [route] the way the app does: the theme follows the saved
/// Appearance choice (MaterialApp.themeMode), on a device in [platform].
Future<_App> _open(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  Brightness platform = Brightness.light,
  Size size = const Size(390, 844),
  Map<String, Object> stored = const {},
  String route = RouteNames.appearance,
}) async {
  setScreenSize(tester, size);
  tester.platformDispatcher.platformBrightnessTestValue = platform;
  addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
  SharedPreferences.setMockInitialValues(stored);
  addTearDown(() => SharedPreferences.setMockInitialValues({}));
  final prefs = (await tester.runAsync(SharedPreferences.getInstance))!;
  final cubit = AppPreferencesCubit(SharedPreferencesHelper(prefs));
  addTearDown(cubit.close);

  await pumpApp(
    tester,
    locale: locale,
    initialRoute: route,
    preferences: cubit,
  );
  return _App(cubit, prefs);
}

Finder _card(String title) => find.ancestor(
      of: find.text(title),
      matching: find.byType(TcSelectableCard),
    );

bool _selected(WidgetTester tester, String title) =>
    tester.widget<TcSelectableCard>(_card(title)).selected;

Brightness _brightness(WidgetTester tester) =>
    Theme.of(tester.element(find.byType(Scaffold).last)).brightness;

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await loadAppFonts();
  });

  // The same checks in all four variants of the design.
  for (final locale in const [Locale('en'), Locale('ar')]) {
    for (final dark in [false, true]) {
      final arabic = locale.languageCode == 'ar';
      final copy = arabic ? _ar : _en;
      final variant = '${arabic ? 'AR' : 'EN'} ${dark ? 'dark' : 'light'}';

      group(variant, () {
        Future<_App> open(WidgetTester tester) => _open(
              tester,
              locale: locale,
              platform: dark ? Brightness.dark : Brightness.light,
            );

        testWidgets('shows only the design copy', (tester) async {
          await open(tester);
          for (final t in copy) {
            expect(find.text(t), findsOneWidget, reason: t);
          }
          expect(tester.takeException(), isNull);
        });

        testWidgets('direction, canvas and theme follow the phone', (
          tester,
        ) async {
          await open(tester);
          final ctx = tester.element(find.byType(TcAppBar));
          expect(
            Directionality.of(ctx),
            arabic ? ui.TextDirection.rtl : ui.TextDirection.ltr,
          );
          expect(
            _brightness(tester),
            dark ? Brightness.dark : Brightness.light,
          );
          expect(
            tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
            ctx.tcColors.bgCanvas,
          );
        });

        testWidgets('three cards; Same as phone selected', (tester) async {
          await open(tester);
          expect(find.byType(TcSelectableCard), findsNWidgets(3));
          expect(_selected(tester, copy[1]), isTrue);
          expect(_selected(tester, copy[3]), isFalse);
          expect(_selected(tester, copy[4]), isFalse);
          final icons = [
            for (final i in _cards)
              tester.widget<TcSelectableCard>(_card(copy[i])).icon,
          ];
          expect(icons, [AppIcons.themeSystem, AppIcons.sun, AppIcons.moon]);
        });

        testWidgets('icon tile at the start, radio at the end', (tester) async {
          await open(tester);
          final card = tester.getRect(_card(copy[3]));
          final title = tester.getRect(find.text(copy[3]));
          if (arabic) {
            expect(card.right - title.right, greaterThan(card.width / 4));
          } else {
            expect(title.left - card.left, greaterThan(card.width / 4));
          }
        });
      });
    }
  }

  group('Geometry (English, 390 × 844)', () {
    testWidgets('cards 126 / 99 / 123 high, 16 apart', (tester) async {
      await _open(tester);
      final bar = tester.getRect(find.byType(TcAppBar));
      expect(bar.top, 3);
      final cards = [for (final i in _cards) tester.getRect(_card(_en[i]))];
      expect(cards[0].top - bar.bottom, 16);
      expect(cards.map((r) => r.height), [126, 99, 123]);
      expect(cards[1].top - cards[0].bottom, 16);
      expect(cards[2].top - cards[1].bottom, 16);
      expect(cards[0].left, 24);
      expect(cards[0].right, 366);
    });
  });

  group('Behaviour', () {
    testWidgets('Dark turns the whole app dark and is saved', (tester) async {
      final app = await _open(tester);
      expect(_brightness(tester), Brightness.light);
      await tester.tap(_card('Dark'));
      await settle(tester);
      expect(app.cubit.state.themePreference, AppThemePreference.dark);
      expect(app.prefs.getString('themePreference'), 'dark');
      expect(_selected(tester, 'Dark'), isTrue);
      expect(_selected(tester, 'Same as phone'), isFalse);
      expect(_brightness(tester), Brightness.dark);
    });

    testWidgets('Light keeps the app light on a dark phone', (tester) async {
      await _open(tester, platform: Brightness.dark);
      expect(_brightness(tester), Brightness.dark);
      await tester.tap(_card('Light'));
      await settle(tester);
      expect(_brightness(tester), Brightness.light);
    });

    testWidgets('Same as phone follows the phone again', (tester) async {
      final app = await _open(
        tester,
        platform: Brightness.dark,
        stored: {'themePreference': 'light'},
      );
      expect(_selected(tester, 'Light'), isTrue);
      expect(_brightness(tester), Brightness.light);
      await tester.tap(_card('Same as phone'));
      await settle(tester);
      expect(app.cubit.state.themePreference, AppThemePreference.system);
      expect(_brightness(tester), Brightness.dark);
    });

    testWidgets('other screens change too (Profile behind it)', (tester) async {
      await _open(tester, route: RouteNames.profile);
      expect(find.text('System'), findsOneWidget);
      await tester.tap(find.text('Appearance'));
      await settle(tester);
      expect(find.byType(AppearanceView), findsOneWidget);
      await tester.tap(_card('Dark'));
      await settle(tester);
      await tester.tap(find.byType(IconButton).first);
      await settle(tester);
      expect(find.byType(ProfileView), findsOneWidget);
      expect(_brightness(tester), Brightness.dark);
      // Profile's Appearance row names the choice.
      expect(find.text('Dark'), findsOneWidget);
    });

    testWidgets('Profile shows the choice in Arabic too', (tester) async {
      await _open(
        tester,
        locale: const Locale('ar'),
        route: RouteNames.profile,
        stored: {'themePreference': 'light'},
      );
      expect(find.text('فاتح'), findsOneWidget);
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
      await _open(tester, size: const Size(834, 1194));
      expect(
        tester.getSize(_card('Light')).width,
        lessThanOrEqualTo(TcSizes.contentMaxWidth),
      );
    });

    for (final scale in [1.5, 2.0]) {
      testWidgets('at $scale× the cards fit and scroll', (tester) async {
        for (final locale in const [Locale('en'), Locale('ar')]) {
          await _open(tester, locale: locale, stored: {'uiScale': scale});
          expect(tester.takeException(), isNull);
          final last = locale.languageCode == 'ar' ? _ar[4] : _en[4];
          await tester.ensureVisible(_card(last));
          await tester.pump();
          expect(tester.getRect(_card(last)).bottom, lessThanOrEqualTo(844));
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

    testWidgets('cards are radio buttons with their state', (tester) async {
      final handle = tester.ensureSemantics();
      await _open(tester);
      for (final (i, selected) in [(1, true), (3, false), (4, false)]) {
        final data = tester.getSemantics(_card(_en[i])).getSemanticsData();
        expect(data.label, contains(_en[i]));
        expect(
          data.flagsCollection.isChecked,
          selected ? ui.CheckedState.isTrue : ui.CheckedState.isFalse,
          reason: _en[i],
        );
        expect(data.flagsCollection.isInMutuallyExclusiveGroup, isTrue);
      }
      handle.dispose();
    });

    testWidgets('the title is a header', (tester) async {
      final handle = tester.ensureSemantics();
      await _open(tester);
      expect(
        tester.getSemantics(find.text(_en[0])),
        matchesSemantics(isHeader: true, label: _en[0]),
      );
      handle.dispose();
    });
  });
}
