import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/core/accessibility/app_preferences.dart';
import 'package:tut_care/core/accessibility/app_preferences_cubit.dart';
import 'package:tut_care/core/accessibility/tc_accessibility_scope.dart';
import 'package:tut_care/core/cache/profile_store.dart';
import 'package:tut_care/core/cache/shared_preferences_helper.dart';
import 'package:tut_care/core/di/di.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/core/theme/theme.dart' show TcSizes;
import 'package:tut_care/core/widgets/widgets.dart';
import 'package:tut_care/presention/home/views/home_cards.dart';
import 'package:tut_care/presention/home/views/home_view.dart';
import 'package:tut_care/presention/live_assist/views/live_assist_view.dart';
import 'package:tut_care/presention/profile/views/profile_view.dart';
import 'package:tut_care/presention/request/request_person/views/request_person_view.dart';

import '../../helpers/pump_app.dart';

const _en = [
  'Hi Ahmed',
  'How can we help today?',
  'Request a Person',
  'Ask AI Live',
  'Share Screen',
];

const _ar = [
  'أهلًا أحمد',
  'كيف نساعدك اليوم؟',
  'اطلب شخصًا',
  'اسأل الذكاء الاصطناعي',
  'مشاركة الشاشة',
];

const _enNav = ['Live', 'Bookings', 'Home', 'Smart Scan', 'Profile'];
const _arNav = ['مباشر', 'الحجوزات', 'الرئيسية', 'المسح الذكي', 'حسابي'];

Future<void> _open(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  ThemeMode themeMode = ThemeMode.light,
  Size size = const Size(390, 844),
  double uiScale = 1.0,
  String route = RouteNames.home,
  Map<String, Object> person = const {},
}) async {
  setScreenSize(tester, size);
  SharedPreferences.setMockInitialValues({
    ...signedInPerson(locale),
    ...person,
    'uiScale': uiScale,
  });
  final prefs = (await tester.runAsync(SharedPreferences.getInstance))!;
  final cubit = AppPreferencesCubit(SharedPreferencesHelper(prefs));
  addTearDown(cubit.close);
  await pumpApp(
    tester,
    locale: locale,
    themeMode: themeMode,
    initialRoute: route,
    wrap: (child) => BlocProvider<AppPreferencesCubit>.value(
      value: cubit,
      child: BlocBuilder<AppPreferencesCubit, AppPreferences>(
        builder: (context, preferences) =>
            TcAccessibilityScope(preferences: preferences, child: child),
      ),
    ),
  );
}

Rect _card(WidgetTester tester, String title) => tester.getRect(
      find.ancestor(
          of: find.text(title), matching: find.byType(HomeActionCard)),
    );

Rect _tile(WidgetTester tester, String title, {double scale = 1}) =>
    tester.getRect(
      find
          .descendant(
            of: find.ancestor(
              of: find.text(title),
              matching: find.byType(HomeActionCard),
            ),
            matching: find.byWidgetPredicate(
              (w) =>
                  w is Container &&
                  w.decoration is BoxDecoration &&
                  (w.decoration! as BoxDecoration).borderRadius != null &&
                  w.constraints?.maxWidth == TcSizes.iconTile * scale,
            ),
          )
          .first,
    );

BoxDecoration _cardDecoration(WidgetTester tester, String title) {
  final ink = find.descendant(
    of: find.ancestor(
      of: find.text(title),
      matching: find.byType(HomeActionCard),
    ),
    matching: find.byType(Ink),
  );
  return tester.widget<Ink>(ink.first).decoration! as BoxDecoration;
}

Color _tileColor(WidgetTester tester, String title) {
  final tile = find
      .descendant(
        of: find.ancestor(
          of: find.text(title),
          matching: find.byType(HomeActionCard),
        ),
        matching: find.byWidgetPredicate(
          (w) => w is Container && w.constraints?.maxWidth == TcSizes.iconTile,
        ),
      )
      .first;
  return (tester.widget<Container>(tile).decoration! as BoxDecoration).color!;
}

/// The bar itself, without the SafeArea margin around it.
Rect _nav(WidgetTester tester) => tester.getRect(
      find
          .descendant(
            of: find.byType(TcBottomNav),
            matching: find.byType(Container),
          )
          .first,
    );

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await loadAppFonts();
  });

  group('Greeting', () {
    for (final (name, en, ar) in const [
      ('Mona Zaki', 'Hi Mona', 'أهلًا Mona'),
      ('  منى زكي', 'Hi منى', 'أهلًا منى'),
      ('عبد الرحمن علي', 'Hi عبد الرحمن', 'أهلًا عبد الرحمن'),
      // No name: it was skipped.
      ('', 'Hi', 'أهلًا'),
    ]) {
      testWidgets('"$name"', (tester) async {
        for (final (locale, greeting) in [
          (const Locale('en'), en),
          (const Locale('ar'), ar),
        ]) {
          await _open(tester, locale: locale, person: {'profileName': name});
          expect(find.text(greeting), findsOneWidget);
        }
      });
    }

    testWidgets('follows a name saved while Home is open', (tester) async {
      await _open(tester);
      await getIt<ProfileStore>().saveAccount(name: 'Salma Ali');
      await settle(tester);
      expect(find.text('Hi Salma'), findsOneWidget);
      await getIt<ProfileStore>().clear();
      await settle(tester);
      expect(find.text('Hi'), findsOneWidget);
    });
  });

  group('Copy', () {
    testWidgets('shows the English screen', (tester) async {
      await _open(tester);
      for (final t in [..._en, ..._enNav]) {
        expect(find.text(t), findsOneWidget, reason: t);
      }
      expect(find.text('Text & button size'), findsOneWidget);
      expect(find.text('100%'), findsOneWidget);
    });

    testWidgets('shows the Arabic screen', (tester) async {
      await _open(tester, locale: const Locale('ar'));
      for (final t in [..._ar, ..._arNav]) {
        expect(find.text(t), findsOneWidget, reason: t);
      }
      expect(find.text('حجم النص والأزرار'), findsOneWidget);
    });
  });

  group('UI', () {
    testWidgets('header: greeting at the left, bell at the right', (
      tester,
    ) async {
      await _open(tester);
      expect(tester.getRect(find.text(_en[0])).left, 24);
      final bell = tester.getRect(
        find.bySemanticsLabel('Notifications').hitTestable().first,
      );
      expect(bell.size, const Size(56, 56));
      expect(bell.right, 366);
      // The row is 60 high: 32 + 28 of text; the bell is centred in it.
      expect(tester.getRect(find.text(_en[0])).top, closeTo(bell.top - 2, 8));
    });

    testWidgets('the size control follows the header by 16 and is 68 high', (
      tester,
    ) async {
      await _open(tester);
      final control = tester.getRect(find.byType(TcSizeControlView));
      expect(control.height, 68);
      expect(control.left, 24);
      expect(control.right, 366);
      final subtitle = tester.getRect(find.text(_en[1]));
      // Header row = 60 high, 16 below it.
      expect(control.top - subtitle.bottom, closeTo(16, 2));
    });

    testWidgets('the three cards are full width, 32 apart and equal', (
      tester,
    ) async {
      await _open(tester);
      final a = _card(tester, _en[2]);
      final b = _card(tester, _en[3]);
      final c = _card(tester, _en[4]);
      for (final r in [a, b, c]) {
        expect(r.left, 24);
        expect(r.right, 366);
      }
      expect(b.top - a.bottom, 32);
      expect(c.top - b.bottom, 32);
      expect(b.height, closeTo(a.height, 0.01));
      expect(c.height, closeTo(a.height, 0.01));
      final control = tester.getRect(find.byType(TcSizeControlView));
      expect(a.top - control.bottom, 16);
    });

    testWidgets('the cards fill down to 24 above the bottom bar', (
      tester,
    ) async {
      await _open(tester);
      final c = _card(tester, _en[4]);
      expect(_nav(tester).top - c.bottom, closeTo(24, 0.01));
    });

    testWidgets('each card has a 56px tile 18 from the start', (tester) async {
      await _open(tester);
      final a = _card(tester, _en[2]);
      final tileA = _tile(tester, _en[2]);
      expect(tileA.size, const Size(56, 56));
      // Outlined card: 2.5 border + 18.
      expect(tileA.left - a.left, closeTo(20.5, 0.01));
      expect(tileA.center.dy, closeTo(a.center.dy, 0.01));
      final b = _card(tester, _en[3]);
      final tileB = _tile(tester, _en[3]);
      expect(tileB.left - b.left, 18);
      // The title starts 16 after the tile.
      expect(
        tester.getRect(find.text(_en[3])).left - tileB.right,
        closeTo(16, 0.01),
      );
    });

    testWidgets('the chevron is 24px, 18 from the end', (tester) async {
      await _open(tester);
      final b = _card(tester, _en[3]);
      final chevron = tester.getRect(
        find
            .descendant(
              of: find.ancestor(
                of: find.text(_en[3]),
                matching: find.byType(HomeActionCard),
              ),
              matching: find.byType(TcIcon),
            )
            .last,
      );
      expect(chevron.size, const Size(24, 24));
      expect(b.right - chevron.right, 18);
    });

    testWidgets('the bottom bar has Home selected', (tester) async {
      final handle = tester.ensureSemantics();
      await _open(tester);
      final nav = _nav(tester);
      expect(nav.height, 88);
      expect(nav.left, 0);
      expect(nav.right, 390);
      final home = tester.getSemantics(find.text('Home')).getSemanticsData();
      expect(home.label, 'Home');
      expect(home.flagsCollection.isSelected, ui.Tristate.isTrue);
      final live = tester.getSemantics(find.text('Live')).getSemanticsData();
      expect(live.flagsCollection.isSelected, ui.Tristate.isFalse);
      final labels = [for (final l in _enNav) tester.getRect(find.text(l))];
      for (var i = 1; i < labels.length; i++) {
        expect(labels[i].left, greaterThan(labels[i - 1].left));
      }
      handle.dispose();
    });
  });

  group('Colours', () {
    testWidgets('light: outlined card is white with a navy border', (
      tester,
    ) async {
      await _open(tester);
      final a = _cardDecoration(tester, _en[2]);
      expect(a.color, const Color(0xFFFFFFFF));
      final border = a.border! as Border;
      expect(border.top.color, const Color(0xFF083B66));
      expect(border.top.width, 2.5);
      expect(_tileColor(tester, _en[2]), const Color(0xFFEEF6FB));
    });

    testWidgets('light: the other two are navy with a white tile', (
      tester,
    ) async {
      await _open(tester);
      for (final t in [_en[3], _en[4]]) {
        final d = _cardDecoration(tester, t);
        expect(d.color, const Color(0xFF083B66));
        expect(d.border, isNull);
        expect(_tileColor(tester, t), const Color(0xFFFFFFFF));
        expect(
          tester.widget<Text>(find.text(t)).style!.color,
          const Color(0xFFFFFFFF),
        );
      }
    });

    testWidgets('dark: outlined is raised with a light-blue border', (
      tester,
    ) async {
      await _open(tester, themeMode: ThemeMode.dark);
      final a = _cardDecoration(tester, _en[2]);
      expect(a.color, const Color(0xFF1D3448));
      expect((a.border! as Border).top.color, const Color(0xFF58C3EB));
      expect(_tileColor(tester, _en[2]), const Color(0xFF1C3D54));
    });

    testWidgets('dark: the other two are light blue with a dark tile', (
      tester,
    ) async {
      await _open(tester, themeMode: ThemeMode.dark);
      for (final t in [_en[3], _en[4]]) {
        expect(_cardDecoration(tester, t).color, const Color(0xFF7DD3F5));
        expect(_tileColor(tester, t), const Color(0xFF0E1F2C));
        expect(
          tester.widget<Text>(find.text(t)).style!.color,
          const Color(0xFF0E1F2C),
        );
      }
    });
  });

  group('RTL', () {
    testWidgets('Arabic mirrors the header, tiles and chevrons', (
      tester,
    ) async {
      await _open(tester, locale: const Locale('ar'));
      final context = tester.element(find.byType(HomeView));
      expect(Directionality.of(context), ui.TextDirection.rtl);
      expect(tester.getRect(find.text(_ar[0])).right, 366);
      final bell = tester.getRect(
        find.bySemanticsLabel('الإشعارات').hitTestable().first,
      );
      expect(bell.left, 24);
      final b = _card(tester, _ar[3]);
      final tile = _tile(tester, _ar[3]);
      expect(b.right - tile.right, 18);
      final chevron = tester.getRect(
        find
            .descendant(
              of: find.ancestor(
                of: find.text(_ar[3]),
                matching: find.byType(HomeActionCard),
              ),
              matching: find.byType(TcIcon),
            )
            .last,
      );
      expect(chevron.left - b.left, 18);
    });

    testWidgets('the longest Arabic title stays on one line', (tester) async {
      await _open(tester, locale: const Locale('ar'));
      // One line of the 32-high Arabic Title Medium.
      expect(tester.getRect(find.text(_ar[3])).height, lessThan(40));
    });

    testWidgets('the bottom bar reads right to left', (tester) async {
      await _open(tester, locale: const Locale('ar'));
      final labels = [for (final l in _arNav) tester.getRect(find.text(l))];
      for (var i = 1; i < labels.length; i++) {
        expect(labels[i].left, lessThan(labels[i - 1].left));
      }
    });
  });

  group('Text and button size', () {
    testWidgets('130% shows Reset and scales the cards\' tile', (tester) async {
      await _open(tester, uiScale: 1.3);
      expect(find.text('130%'), findsOneWidget);
      expect(find.text('Reset'), findsOneWidget);
      expect(_tile(tester, _en[3], scale: 1.3).width, closeTo(72.8, 0.01));
      // The control itself does not grow (Figma: 68 high at 130%).
      expect(tester.getRect(find.byType(TcSizeControlView)).height, 68);
      expect(tester.takeException(), isNull);
    });

    testWidgets('tapping + steps the size up', (tester) async {
      await _open(tester);
      expect(find.text('Reset'), findsNothing);
      // The round buttons are SVG icons; tap the + by position.
      final control = tester.getRect(find.byType(TcSizeControlView));
      await tester.tapAt(Offset(control.right - 34, control.center.dy));
      await settle(tester);
      expect(find.text('110%'), findsOneWidget);
      expect(find.text('Reset'), findsOneWidget);
    });

    testWidgets('scrolls instead of overflowing at 200%', (tester) async {
      await _open(tester, uiScale: 2.0);
      expect(tester.takeException(), isNull);
      expect(tester.getRect(find.byType(TcSizeControlView)).height, 68);
      expect(find.byType(SingleChildScrollView), findsOneWidget);
    });
  });

  group('Cards with large text', () {
    for (final (locale, titles) in [
      (const Locale('en'), _en.sublist(2)),
      (const Locale('ar'), _ar.sublist(2)),
    ]) {
      final arabic = locale.languageCode == 'ar';
      for (final (width, scale) in [
        (320.0, 2.0),
        (320.0, 1.5),
        (360.0, 2.0),
        (390.0, 2.0),
        (834.0, 2.0),
      ]) {
        testWidgets('$locale ${scale}x on $width: whole words, inside', (
          tester,
        ) async {
          await _open(
            tester,
            locale: locale,
            size: Size(width, 844),
            uiScale: scale,
          );
          expect(tester.takeException(), isNull);
          final stacked = <bool>{};
          for (final title in titles) {
            final card = _card(tester, title);
            final tile = _tile(tester, title, scale: scale);
            final text = tester.getRect(find.text(title));
            final chevron = tester.getRect(
              find
                  .descendant(
                    of: find.ancestor(
                      of: find.text(title),
                      matching: find.byType(HomeActionCard),
                    ),
                    matching: find.byType(TcIcon),
                  )
                  .last,
            );
            for (final r in [tile, text, chevron]) {
              expect(card.deflate(17).contains(r.topLeft), isTrue);
              expect(card.deflate(17).contains(r.bottomRight), isTrue);
            }
            expect(tile.overlaps(text), isFalse);
            expect(tile.overlaps(chevron), isFalse);
            expect(chevron.overlaps(text), isFalse);
            expect(tile.center.dx < chevron.center.dx, !arabic);
            stacked.add(text.top >= tile.bottom);
            // No word is broken up: the text is as wide as its longest word.
            final paragraph = tester.renderObject<RenderParagraph>(
              find.descendant(
                of: find.text(title),
                matching: find.byType(RichText),
              ),
            );
            expect(
              paragraph.getMinIntrinsicWidth(double.infinity),
              lessThanOrEqualTo(paragraph.constraints.maxWidth + .5),
              reason: title,
            );
          }
          // The three cards look the same.
          expect(stacked, {width < 834});
        });
      }

      testWidgets('$locale: the titles stay beside the icons at 100%', (
        tester,
      ) async {
        for (final width in [320.0, 390.0]) {
          await _open(tester, locale: locale, size: Size(width, 844));
          for (final title in titles) {
            expect(
              tester.getRect(find.text(title)).center.dy,
              closeTo(_tile(tester, title).center.dy, .5),
            );
          }
        }
      });
    }

    testWidgets('a stacked card still opens its screen', (tester) async {
      await setUpServices(tester);
      await _open(tester, size: const Size(320, 844), uiScale: 2);
      await tester.ensureVisible(find.text(_en[3]));
      await settle(tester);
      await tester.tap(find.text(_en[3]));
      await settle(tester);
      expect(find.byType(LiveAssistView), findsOneWidget);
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
      final w = _card(tester, _en[2]).width;
      expect(w, lessThan(834));
      expect(w, lessThanOrEqualTo(TcSizes.contentMaxWidth));
    });

    testWidgets('a short screen scrolls and keeps the bar', (tester) async {
      await _open(tester, size: const Size(390, 520));
      expect(tester.takeException(), isNull);
      expect(_nav(tester).bottom, lessThanOrEqualTo(520));
      // Cards keep at least their tile and padding.
      expect(_card(tester, _en[2]).height, greaterThanOrEqualTo(92));
    });

    testWidgets('1.5x system text does not overflow', (tester) async {
      setScreenSize(tester, const Size(390, 844));
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _open(tester);
      expect(tester.takeException(), isNull);
    });
  });

  group('Behaviour and accessibility', () {
    for (final (locale, card, back) in [
      (const Locale('en'), _en[2], 'Back'),
      (const Locale('ar'), _ar[2], 'رجوع'),
    ]) {
      testWidgets('$card opens C20 and Back returns Home', (tester) async {
        // C20 reads its services from get_it.
        await setUpServices(tester);
        await _open(tester, locale: locale);
        await tester.tap(find.text(card));
        await settle(tester);
        expect(find.byType(RequestPersonView), findsOneWidget);
        await tester.tap(find.bySemanticsLabel(back).hitTestable().first);
        await settle(tester);
        expect(find.byType(RequestPersonView), findsNothing);
        expect(find.byType(HomeView), findsOneWidget);
      });
    }

    testWidgets('the Profile tab opens the profile screen', (tester) async {
      await _open(tester);
      await tester.tap(find.text('Profile'));
      await settle(tester);
      expect(find.byType(ProfileView), findsOneWidget);
    });

    testWidgets('Profile opens in Arabic too', (tester) async {
      await _open(tester, locale: const Locale('ar'));
      await tester.tap(find.text('حسابي'));
      await settle(tester);
      expect(find.byType(ProfileView), findsOneWidget);
    });

    testWidgets('the greeting is a header and each card is a button', (
      tester,
    ) async {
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
      for (final t in _en.sublist(2)) {
        final node = tester.getSemantics(
          find.ancestor(
            of: find.text(t),
            matching: find.byType(HomeActionCard),
          ),
        );
        expect(node.label, t);
        expect(node.getSemanticsData().hasAction(ui.SemanticsAction.tap), true);
        expect(node.rect.height, greaterThanOrEqualTo(48));
      }
      handle.dispose();
    });

    testWidgets('the size control is one adjustable element', (tester) async {
      final handle = tester.ensureSemantics();
      await _open(tester);
      final node = tester.getSemantics(find.byType(TcSizeControlView));
      expect(node.label, 'Text & button size');
      expect(node.value, '100 percent');
      handle.dispose();
    });

    testWidgets('tap targets are 48 or more', (tester) async {
      await _open(tester);
      final bell = tester.getRect(
        find.bySemanticsLabel('Notifications').hitTestable().first,
      );
      expect(bell.shortestSide, greaterThanOrEqualTo(48));
      for (final t in _en.sublist(2)) {
        expect(_card(tester, t).height, greaterThanOrEqualTo(48));
      }
    });
  });
}
