import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/core/l10n/app_language.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/core/theme/theme.dart';
import 'package:tut_care/core/trips/trip_ending_service.dart';
import 'package:tut_care/presention/home/views/home_view.dart';
import 'package:tut_care/presention/in_trip/views/in_trip_view.dart';
import 'package:tut_care/presention/to_pickup/views/pickup_colors.dart';
import 'package:tut_care/presention/trip_map/views/trip_route_map.dart';

import '../../helpers/pump_app.dart';

/// Time, distance, "Destination", the hospital, the person, the status, the
/// avatar letter, "End trip". The Arabic frames keep the map's labels in
/// English.
const _copy = {
  'en': [
    '26 min',
    '11.0 km left',
    'Destination',
    'Dar Al Fouad Hospital',
    'Mona Ahmed',
    'Ride in progress',
    'M',
    'End trip',
  ],
  'ar': [
    '٢٦ دقيقة',
    '١١٫٠ كم متبقية',
    'الوجهة',
    'مستشفى دار الفؤاد',
    'منى أحمد',
    'الرحلة جارية',
    'م',
    'إنهاء الرحلة',
  ],
};

const _mapLabels = {
  'en': ['9 min', 'Heavy traffic', '40 min'],
  'ar': ['٩ دقائق', 'زحمة شديدة', '٤٠ دقيقة'],
};

Future<void> _open(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  ThemeMode themeMode = ThemeMode.light,
  Size size = const Size(390, 844),
  String route = RouteNames.inTrip,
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

Rect _of(WidgetTester tester, Finder finder) => tester.getRect(finder);

Finder _text(String text) => find.text(text);

Finder get _endTrip => find.widgetWithText(TextButton, 'End trip');

Color? _colorOf(WidgetTester tester, String text) =>
    tester.widget<Text>(find.text(text)).style?.color;

Iterable<BoxDecoration> _decorations(WidgetTester tester) => tester
    .widgetList<DecoratedBox>(find.byType(DecoratedBox))
    .map((d) => d.decoration)
    .whereType<BoxDecoration>();

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await loadAppFonts();
  });

  for (final locale in const [Locale('en'), Locale('ar')]) {
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      final arabic = locale.languageCode == 'ar';
      final dark = mode == ThemeMode.dark;
      final copy = _copy[locale.languageCode]!;
      final colors = dark ? PickupColors.dark : PickupColors.light;
      final button = find.widgetWithText(TextButton, copy.last);

      group('${locale.languageCode} ${mode.name}', () {
        testWidgets('shows the design copy', (tester) async {
          await _open(tester, locale: locale, themeMode: mode);
          for (final text in copy) {
            expect(_text(text), findsOneWidget, reason: text);
          }
          expect(tester.takeException(), isNull);
        });

        testWidgets('has no text the design does not show', (tester) async {
          await _open(tester, locale: locale, themeMode: mode);
          final shown = {...copy, ..._mapLabels[locale.languageCode]!};
          final texts = tester
              .widgetList<Text>(find.byType(Text))
              .map((t) => t.data)
              .whereType<String>()
              .where((s) => s.isNotEmpty)
              // The map's own attribution isn't screen copy.
              .where((s) => !s.startsWith('flutter_map'));
          for (final text in texts) {
            expect(shown, contains(text));
          }
        });

        testWidgets('direction, card and ink colours', (tester) async {
          await _open(tester, locale: locale, themeMode: mode);
          expect(
            Directionality.of(tester.element(button)),
            arabic ? ui.TextDirection.rtl : ui.TextDirection.ltr,
          );
          expect(
            tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
            colors.panel,
          );
          for (final text in [copy[0], copy[1], copy[3], copy[4]]) {
            expect(_colorOf(tester, text), colors.ink, reason: text);
          }
          for (final text in [copy[2], copy[5]]) {
            expect(_colorOf(tester, text), colors.muted, reason: text);
          }
          expect(_colorOf(tester, copy[6]), colors.onAvatar);
          final style = tester.widget<TextButton>(button).style!;
          expect(style.backgroundColor!.resolve({}), colors.primary);
          expect(style.foregroundColor!.resolve({}), colors.onPrimary);
        });

        testWidgets('the card has rounded top corners', (tester) async {
          await _open(tester, locale: locale, themeMode: mode);
          final card = _decorations(tester).firstWhere(
            (d) => d.color == colors.panel && d.borderRadius != null,
          );
          expect(
            card.borderRadius,
            const BorderRadius.vertical(top: Radius.circular(TcRadius.xl)),
          );
        });

        testWidgets('time and person at the start, call and bar mirrored', (
          tester,
        ) async {
          await _open(tester, locale: locale, themeMode: mode);
          final time = _of(tester, _text(copy[0]));
          final destination = _of(tester, _text(copy[3]));
          final avatar = _of(tester, _text(copy[6]));
          final name = _of(tester, _text(copy[4]));
          final call = _of(
            tester,
            find
                .byWidgetPredicate(
                  (w) => w is Semantics && w.properties.button == true,
                  description: 'call',
                )
                .last,
          );
          if (arabic) {
            // Time and avatar at the right; destination and call at the left.
            expect(time.right, greaterThan(300));
            expect(destination.left, lessThan(60));
            expect(avatar.center.dx, greaterThan(name.center.dx));
            expect(call.left, lessThan(30));
          } else {
            expect(time.left, lessThan(30));
            expect(destination.right, greaterThan(340));
            expect(avatar.center.dx, lessThan(name.center.dx));
            expect(call.right, greaterThan(360));
          }
        });
      });
    }
  }

  group('The card', () {
    testWidgets('matches the English frame', (tester) async {
      await _open(tester, themeMode: ThemeMode.dark);
      final end = _of(tester, _endTrip);
      // Frame: x 20–370, 58 tall, 19 above the screen's bottom.
      expect(end.left, 20);
      expect(end.width, 350);
      expect(end.height, 58);
      expect(844 - end.bottom, closeTo(19, 0.5));

      // The avatar is 48 across and 20 from the start; the button is 14 below.
      final avatar = tester.getRect(
        find.ancestor(of: _text('M'), matching: find.byType(SizedBox)).first,
      );
      expect(avatar.size, const Size(48, 48));
      expect(avatar.left, 20);
      expect(end.top - avatar.bottom, closeTo(14, 0.5));
      // The name starts 12 after the avatar.
      expect(_of(tester, _text('Mona Ahmed')).left, closeTo(80, 1.5));
    });

    testWidgets('the bar is 8 tall, 350 wide, 14 above the person', (
      tester,
    ) async {
      await _open(tester);
      final track = tester.getRect(
        find.byWidgetPredicate(
          (w) => w is ColoredBox && w.color == PickupColors.light.cancelBorder,
        ),
      );
      expect(track.height, 8);
      expect(track.width, 350);
      expect(track.left, 20);
      final avatar = tester.getRect(
        find.ancestor(of: _text('M'), matching: find.byType(SizedBox)).first,
      );
      expect(avatar.top - track.bottom, closeTo(14, 0.5));
    });

    for (final locale in const [Locale('en'), Locale('ar')]) {
      testWidgets(
        'the bar is 18% full from the start (${locale.languageCode})',
        (tester) async {
          await _open(tester, locale: locale);
          final track = tester.getRect(
            find.byWidgetPredicate(
              (w) =>
                  w is ColoredBox && w.color == PickupColors.light.cancelBorder,
            ),
          );
          final fill = tester.getRect(
            find.byWidgetPredicate(
              (w) =>
                  w is DecoratedBox &&
                  w.decoration is BoxDecoration &&
                  (w.decoration as BoxDecoration).color ==
                      PickupColors.light.primary &&
                  (w.decoration as BoxDecoration).borderRadius != null &&
                  (w.decoration as BoxDecoration).shape == BoxShape.rectangle,
            ),
          );
          expect(fill.width, closeTo(track.width * 0.18, 0.5));
          expect(fill.height, track.height);
          if (locale.languageCode == 'ar') {
            expect(fill.right, track.right);
          } else {
            expect(fill.left, track.left);
          }
        },
      );
    }

    testWidgets('the call button is a 46 circle in a 48 tap area at the end', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _open(tester);
      final tap = _of(tester, find.bySemanticsLabel('Call'));
      expect(tap.size, const Size(48, 48));
      expect(390 - tap.right, 20);
      final circle = _of(
        tester,
        find.byWidgetPredicate(
          (w) =>
              w is DecoratedBox &&
              w.decoration is BoxDecoration &&
              (w.decoration as BoxDecoration).color ==
                  PickupColors.light.circle,
        ),
      );
      expect(circle.size, const Size(46, 46));
      handle.dispose();
    });

    testWidgets('the dark call button has a ring, the light one none', (
      tester,
    ) async {
      await _open(tester, themeMode: ThemeMode.dark);
      final dark = _decorations(
        tester,
      ).where((d) => d.color == PickupColors.dark.circle);
      expect(dark, hasLength(1));
      expect(dark.single.border!.top.color, PickupColors.dark.circleRing);
      await _open(tester);
      final light = _decorations(
        tester,
      ).where((d) => d.color == PickupColors.light.circle);
      expect(light.single.border, isNull);
    });

    testWidgets('does not stretch on a tablet', (tester) async {
      await _open(tester, size: const Size(834, 1194));
      expect(
        _of(tester, _endTrip).width,
        lessThanOrEqualTo(TcSizes.contentMaxWidth),
      );
    });
  });

  group('The Back button', () {
    testWidgets('is 48 across, 14 from the start', (tester) async {
      final handle = tester.ensureSemantics();
      for (final locale in const [Locale('en'), Locale('ar')]) {
        await _open(tester, locale: locale, themeMode: ThemeMode.dark);
        final back = _of(
          tester,
          find.bySemanticsLabel(locale.languageCode == 'ar' ? 'رجوع' : 'Back'),
        );
        expect(back.size, const Size(48, 48));
        if (locale.languageCode == 'ar') {
          expect(390 - back.right, 14);
        } else {
          expect(back.left, 14);
        }
      }
      handle.dispose();
    });

    testWidgets('returns to the screen before', (tester) async {
      await _open(tester, route: RouteNames.home);
      tester
          .state<NavigatorState>(find.byType(Navigator).first)
          .pushNamed(RouteNames.inTrip);
      await settle(tester);
      expect(find.byType(InTripView), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Back').hitTestable().first);
      await settle(tester);
      expect(find.byType(InTripView), findsNothing);
      expect(find.byType(HomeView), findsOneWidget);
    });
  });

  group('The map', () {
    testWidgets('is the real map, light in light mode and dark in dark', (
      tester,
    ) async {
      await _open(tester);
      expect(find.byType(FlutterMap), findsOneWidget);
      expect(find.byType(ColorFiltered), findsNothing);
      await _open(tester, themeMode: ThemeMode.dark);
      expect(find.byType(ColorFiltered), findsOneWidget);
      final colors = tester
          .widget<PolylineLayer>(find.byType(PolylineLayer))
          .polylines
          .map((l) => l.color)
          .toSet();
      expect(colors, contains(TripMapPalette.pickupDark.heavy));
    });
  });

  group('Debug failure switch', () {
    testWidgets('long-pressing the time switches the fake failure on and off', (
      tester,
    ) async {
      FakeTripEndingService.failing = false;
      addTearDown(() => FakeTripEndingService.failing = false);
      await _open(tester);
      expect(kDebugMode, isTrue);
      await tester.longPress(_text('26 min'));
      await settle(tester);
      expect(FakeTripEndingService.failing, isTrue);
      await tester.longPress(_text('26 min'));
      await settle(tester);
      expect(FakeTripEndingService.failing, isFalse);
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

    for (final scale in [1.5, 2.0]) {
      testWidgets('text at $scale× fits', (tester) async {
        await setUpServices(tester);
        setScreenSize(tester, const Size(320, 640));
        for (final locale in const [Locale('en'), Locale('ar')]) {
          await pumpApp(
            tester,
            locale: locale,
            initialRoute: RouteNames.inTrip,
            wrap: (child) => Builder(
              builder: (context) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: TextScaler.linear(scale)),
                child: child,
              ),
            ),
          );
          expect(tester.takeException(), isNull, reason: '$locale');
        }
      });
    }
  });

  group('Accessibility', () {
    testWidgets('tap targets are at least 48 × 48 and labelled', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      for (final mode in [ThemeMode.light, ThemeMode.dark]) {
        await _open(tester, themeMode: mode);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      }
      handle.dispose();
    });

    testWidgets('text has enough contrast on its background', (tester) async {
      final handle = tester.ensureSemantics();
      for (final mode in [ThemeMode.light, ThemeMode.dark]) {
        await _open(tester, themeMode: mode);
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      }
      handle.dispose();
    });

    testWidgets('the trip, the destination and the person are read as one '
        'thing each, and the bar says how far', (tester) async {
      final handle = tester.ensureSemantics();
      await _open(tester);
      expect(find.bySemanticsLabel('26 min, 11.0 km left'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Destination, Dar Al Fouad Hospital'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('Mona Ahmed, Ride in progress'),
        findsOneWidget,
      );
      expect(find.semantics.byValue('18%'), findsOneWidget);
      handle.dispose();
    });
  });
}
